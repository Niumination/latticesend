# 6. Database Design

## 6.1 Purpose and boundaries

SQLite is a local durability layer for settings, trusted identities, transfer checkpoints, privacy-scoped history, and low-frequency domain events. It never stores transfer payloads or live session keys. Whole filenames, destination paths, aliases, policy JSON, and source identity details are encrypted as application-layer envelopes where noted; the wrapping key lives in the OS key store.

High-frequency progress remains in memory and is coalesced into checkpoints. One row per chunk is explicitly forbidden because a multi-terabyte transfer would cause unbounded database growth.

## 6.2 Storage choices

- SQLite in WAL mode, foreign keys on, busy timeout, normal sync by default; full sync around final durable receipt when configured.
- SQLx compile-time checked queries and append-only forward migrations.
- One writer task serializes transfer mutations; readers use short transactions.
- `BLOB` identifiers are fixed-length and checked in application code; timestamps are UTC Unix milliseconds.
- Encrypted column envelope: `version || key_id || 96-bit nonce || ciphertext || 128-bit tag`; AAD includes table, primary key, and column name.
- Database file permissions are owner-only. If OS key storage is unavailable, setup presents a blocking security choice rather than silently storing plaintext keys.
- Optional SQLCipher build may encrypt pages, but application-level encryption remains the cross-platform contract for sensitive values.

## 6.3 ERD

```mermaid
erDiagram
  DEVICES ||--o| TRUST_RECORDS : has
  DEVICES ||--o{ TRANSFERS : peer
  TRANSFERS ||--|{ TRANSFER_ITEMS : contains
  TRANSFER_ITEMS ||--o| RESUME_LEDGERS : checkpoints
  TRANSFERS ||--o{ TRANSFER_EVENTS : records
  TRANSFERS ||--o{ HISTORY_TAGS : tagged
  TAGS ||--o{ HISTORY_TAGS : classifies
  SETTINGS ||--o{ SETTINGS_AUDIT : changes

  DEVICES {
    blob device_id PK
    blob identity_public_key
    blob display_name_enc
    int first_seen_at
    int last_seen_at
    int favorite
    int key_revision
  }
  TRUST_RECORDS {
    blob device_id PK,FK
    text trust_state
    int granted_at
    int revoked_at
    blob policy_enc
    text fingerprint_suffix
  }
  TRANSFERS {
    text transfer_id PK
    blob peer_device_id FK
    text direction
    text state
    int total_items
    int total_bytes
    int bytes_verified
    blob manifest_digest
    blob destination_enc
    int created_at
  }
  TRANSFER_ITEMS {
    text item_id PK
    text transfer_id FK
    blob relative_path_enc
    text kind
    int logical_size
    blob sha256
    text state
  }
  RESUME_LEDGERS {
    text item_id PK,FK
    blob verified_ranges
    blob staging_path_enc
    int checkpoint_seq
  }
  TRANSFER_EVENTS {
    int event_id PK
    text transfer_id FK
    text event_type
    blob safe_payload
    int occurred_at
  }
  SETTINGS {
    text setting_key PK
    blob value_enc
    int revision
  }
  SETTINGS_AUDIT {
    int audit_id PK
    text setting_key FK
    text source
    int changed_at
  }
  TAGS {
    int tag_id PK
    text normalized_name
    blob display_name_enc
  }
  HISTORY_TAGS {
    text transfer_id FK
    int tag_id FK
  }
```

## 6.4 Tables

### `devices`

Canonical peer identity and non-secret relationship flags. `device_id` is the full SHA-256 identity fingerprint; `identity_public_key` must match it. Names are untrusted encrypted user text. Identity-key change creates a new device ID; suspected alias continuity is UI-only and never transfers trust.

### `trust_records`

One-to-one trust status: `trusted`, `revoked`, or `quarantined`. Policy is encrypted and includes allowed content kinds, max bytes, destinations, network classes, and expiry. Auto-accept is impossible without an active trusted record.

### `transfers`

Authoritative durable state and summary. The state column contains only stable aggregate states; fast transient connection details are events/UI state. `bytes_*` use signed SQLite INTEGER but application values must remain ≤`i64::MAX`; this is the practical DB record limit even though the wire size is `u64`. Extremely larger theoretical values require a future decimal/blob representation.

### `transfer_items`

One row per file/directory/clipboard item. Very large folders are paged into transactions. Source fingerprint is an encrypted tuple (platform file ID/inode where safe, size, timestamps, sampled digest) used to detect mutation before resume.

### `resume_ledgers`

Verified ranges encoded as a versioned sorted run list or Roaring bitmap selected by density. The blob begins with codec version and item/chunk parameters. Every update increments `checkpoint_seq` and includes CRC/checksum inside the authenticated envelope to detect local corruption. Staging path is encrypted.

### `transfer_events`

Only audit-relevant, low-frequency transitions. Byte progress is sampled/coalesced. `safe_payload` must conform to an allowlisted schema and is encrypted when it may reveal metadata.

### `settings` / `settings_audit`

Settings values are typed, versioned envelopes. Managed policy is not copied as mutable user state; effective settings are resolved at runtime. Audit stores source and revision, not secret values.

### `pairing_replay_cache`

Stores SHA-256 hashes of consumed invitation IDs until expiry. No raw QR secret is persisted.

## 6.5 Indexes

- `transfers(updated_at DESC)` for recent history.
- `transfers(peer_device_id, updated_at DESC)` for per-device history.
- `transfers(state, updated_at)` partial index for active/recoverable states.
- `transfer_items(transfer_id, state)` for aggregate reconstruction.
- `transfer_events(transfer_id, event_id)` for diagnostics.
- `devices(last_seen_at DESC)` and favorite partial index.
- `pairing_replay_cache(expires_at)` for cleanup.

Encrypted fields are not indexed. Search decrypts a bounded, paginated candidate set locally; optional blind indexes require a separate threat assessment because equality leakage may be unacceptable.

## 6.6 State transactions

### Incoming offer accepted

1. Begin immediate transaction.
2. Insert/update peer observation without granting trust.
3. Insert transfer and paged item rows.
4. Insert `OfferAccepted` event.
5. Commit.
6. Create staging files; if this fails, transition with a second transaction.

### Checkpoint

1. Coalesce ranges in memory.
2. Begin short transaction.
3. Compare expected `checkpoint_seq` (optimistic concurrency).
4. Update encrypted range blob and aggregate verified bytes.
5. Insert transition event only when state changes.
6. Commit; acknowledge durable checkpoint according to negotiated policy.

### Final commit

1. Verify full SHA-256 outside transaction.
2. Flush staging file and parent directory where platform supports it.
3. Atomically rename or use documented same-volume replace policy.
4. Begin transaction; mark item committed and update aggregate.
5. When all items terminal, mark transfer completed and event.
6. Commit, then emit completion receipt. If the DB update fails after rename, startup reconciliation detects the verified final file and repairs state idempotently.

## 6.7 Migration strategy

- Migrations are monotonic and checksum-verified; app refuses a newer unsupported schema.
- Before destructive transforms, create a bounded backup with free-space check.
- Long backfills run resumably in batches after startup, not in a blocking transaction.
- Every migration is tested from the oldest supported schema with realistic large databases, corrupted rows, no-space simulation, and downgrade behavior.
- Downgrade does not mutate a newer database; the old app exits with a clear compatibility message.

## 6.8 Retention and cleanup

A scheduled local janitor:

- removes expired replay-cache rows;
- prunes events/logs by age/size;
- removes history beyond configured retention, cascading item metadata;
- finds orphan staging files and offers recovery/deletion after a grace period;
- never deletes a final destination file;
- pauses under low battery or active transfer.

## 6.9 Backup and export

History export is generated from a consistent read transaction and presents a redaction preview. Database backup does not include OS identity keys and is not a supported device-cloning mechanism. Restoring onto another device retains history only; trust records are quarantined unless their identity key is securely migrated through a dedicated future flow.
