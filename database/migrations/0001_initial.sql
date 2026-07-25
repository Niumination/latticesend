-- LatticeSend initial local schema
-- SQLite / SQLx. Sensitive *_enc values are AEAD envelopes produced by the application.

PRAGMA foreign_keys = ON;

CREATE TABLE schema_metadata (
    key TEXT PRIMARY KEY NOT NULL,
    value TEXT NOT NULL
) STRICT;

INSERT INTO schema_metadata(key, value) VALUES
    ('schema_version', '1'),
    ('created_by', 'latticesend'),
    ('encryption_envelope_version', '1');

CREATE TABLE devices (
    device_id BLOB PRIMARY KEY NOT NULL,
    identity_public_key BLOB NOT NULL,
    display_name_enc BLOB,
    platform_family TEXT CHECK (platform_family IN ('windows','macos','linux','android','ios','web','unknown')),
    first_seen_at INTEGER NOT NULL CHECK (first_seen_at >= 0),
    last_seen_at INTEGER NOT NULL CHECK (last_seen_at >= first_seen_at),
    favorite INTEGER NOT NULL DEFAULT 0 CHECK (favorite IN (0,1)),
    key_revision INTEGER NOT NULL DEFAULT 1 CHECK (key_revision > 0),
    created_at INTEGER NOT NULL CHECK (created_at >= 0),
    updated_at INTEGER NOT NULL CHECK (updated_at >= created_at)
) STRICT;

CREATE TABLE trust_records (
    device_id BLOB PRIMARY KEY NOT NULL REFERENCES devices(device_id) ON DELETE CASCADE,
    trust_state TEXT NOT NULL CHECK (trust_state IN ('trusted','revoked','quarantined')),
    granted_at INTEGER CHECK (granted_at IS NULL OR granted_at >= 0),
    revoked_at INTEGER CHECK (revoked_at IS NULL OR revoked_at >= 0),
    policy_enc BLOB,
    fingerprint_suffix TEXT NOT NULL,
    approved_key_revision INTEGER NOT NULL CHECK (approved_key_revision > 0),
    created_at INTEGER NOT NULL CHECK (created_at >= 0),
    updated_at INTEGER NOT NULL CHECK (updated_at >= created_at),
    CHECK (trust_state <> 'trusted' OR granted_at IS NOT NULL)
) STRICT;

CREATE TABLE transfers (
    transfer_id TEXT PRIMARY KEY NOT NULL,
    peer_device_id BLOB NOT NULL REFERENCES devices(device_id) ON DELETE RESTRICT,
    direction TEXT NOT NULL CHECK (direction IN ('send','receive')),
    content_class TEXT NOT NULL CHECK (content_class IN ('files','folder','clipboard_text','clipboard_image','url','mixed')),
    state TEXT NOT NULL CHECK (state IN ('idle','searching','connecting','authenticating','preparing','transferring','paused','retrying','completed','failed','cancelled')),
    total_items INTEGER NOT NULL DEFAULT 0 CHECK (total_items >= 0),
    completed_items INTEGER NOT NULL DEFAULT 0 CHECK (completed_items >= 0 AND completed_items <= total_items),
    failed_items INTEGER NOT NULL DEFAULT 0 CHECK (failed_items >= 0 AND failed_items <= total_items),
    total_bytes INTEGER NOT NULL DEFAULT 0 CHECK (total_bytes >= 0),
    bytes_received INTEGER NOT NULL DEFAULT 0 CHECK (bytes_received >= 0 AND bytes_received <= total_bytes),
    bytes_verified INTEGER NOT NULL DEFAULT 0 CHECK (bytes_verified >= 0 AND bytes_verified <= bytes_received),
    bytes_committed INTEGER NOT NULL DEFAULT 0 CHECK (bytes_committed >= 0 AND bytes_committed <= bytes_verified),
    manifest_digest BLOB,
    destination_enc BLOB,
    negotiated_protocol_major INTEGER CHECK (negotiated_protocol_major IS NULL OR negotiated_protocol_major > 0),
    negotiated_protocol_minor INTEGER CHECK (negotiated_protocol_minor IS NULL OR negotiated_protocol_minor >= 0),
    transport TEXT CHECK (transport IS NULL OR transport IN ('quic','tcp_tls','webrtc','relay')),
    error_code TEXT,
    retry_count INTEGER NOT NULL DEFAULT 0 CHECK (retry_count >= 0),
    history_visible INTEGER NOT NULL DEFAULT 1 CHECK (history_visible IN (0,1)),
    created_at INTEGER NOT NULL CHECK (created_at >= 0),
    updated_at INTEGER NOT NULL CHECK (updated_at >= created_at),
    completed_at INTEGER CHECK (completed_at IS NULL OR completed_at >= created_at)
) STRICT;

CREATE TABLE transfer_items (
    item_id TEXT PRIMARY KEY NOT NULL,
    transfer_id TEXT NOT NULL REFERENCES transfers(transfer_id) ON DELETE CASCADE,
    ordinal INTEGER NOT NULL CHECK (ordinal >= 0),
    relative_path_enc BLOB NOT NULL,
    item_kind TEXT NOT NULL CHECK (item_kind IN ('file','directory','symlink_metadata','clipboard_text','clipboard_image','url')),
    logical_size INTEGER NOT NULL DEFAULT 0 CHECK (logical_size >= 0),
    source_mtime_ms INTEGER CHECK (source_mtime_ms IS NULL OR source_mtime_ms >= 0),
    mode_bits INTEGER,
    expected_sha256 BLOB,
    actual_sha256 BLOB,
    source_fingerprint_enc BLOB,
    state TEXT NOT NULL CHECK (state IN ('pending','preparing','transferring','paused','verifying','committed','skipped','failed','cancelled')),
    bytes_received INTEGER NOT NULL DEFAULT 0 CHECK (bytes_received >= 0 AND bytes_received <= logical_size),
    bytes_verified INTEGER NOT NULL DEFAULT 0 CHECK (bytes_verified >= 0 AND bytes_verified <= bytes_received),
    error_code TEXT,
    created_at INTEGER NOT NULL CHECK (created_at >= 0),
    updated_at INTEGER NOT NULL CHECK (updated_at >= created_at),
    UNIQUE (transfer_id, ordinal)
) STRICT;

CREATE TABLE resume_ledgers (
    item_id TEXT PRIMARY KEY NOT NULL REFERENCES transfer_items(item_id) ON DELETE CASCADE,
    codec_version INTEGER NOT NULL DEFAULT 1 CHECK (codec_version > 0),
    chunk_size INTEGER NOT NULL CHECK (chunk_size BETWEEN 65536 AND 4194304),
    verified_ranges BLOB NOT NULL,
    staging_path_enc BLOB NOT NULL,
    checkpoint_seq INTEGER NOT NULL DEFAULT 0 CHECK (checkpoint_seq >= 0),
    durable_bytes INTEGER NOT NULL DEFAULT 0 CHECK (durable_bytes >= 0),
    updated_at INTEGER NOT NULL CHECK (updated_at >= 0)
) STRICT;

CREATE TABLE transfer_events (
    event_id INTEGER PRIMARY KEY AUTOINCREMENT,
    transfer_id TEXT NOT NULL REFERENCES transfers(transfer_id) ON DELETE CASCADE,
    event_type TEXT NOT NULL,
    safe_payload BLOB,
    occurred_at INTEGER NOT NULL CHECK (occurred_at >= 0),
    monotonic_order INTEGER NOT NULL CHECK (monotonic_order >= 0),
    UNIQUE (transfer_id, monotonic_order)
) STRICT;

CREATE TABLE settings (
    setting_key TEXT PRIMARY KEY NOT NULL,
    value_enc BLOB NOT NULL,
    value_type TEXT NOT NULL CHECK (value_type IN ('bool','int','string','json','bytes')),
    revision INTEGER NOT NULL DEFAULT 1 CHECK (revision > 0),
    updated_at INTEGER NOT NULL CHECK (updated_at >= 0)
) STRICT;

CREATE TABLE settings_audit (
    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
    setting_key TEXT NOT NULL REFERENCES settings(setting_key) ON DELETE CASCADE,
    revision INTEGER NOT NULL CHECK (revision > 0),
    source TEXT NOT NULL CHECK (source IN ('default','user','managed_policy','migration')),
    changed_at INTEGER NOT NULL CHECK (changed_at >= 0)
) STRICT;

CREATE TABLE tags (
    tag_id INTEGER PRIMARY KEY AUTOINCREMENT,
    normalized_name TEXT NOT NULL UNIQUE,
    display_name_enc BLOB NOT NULL,
    created_at INTEGER NOT NULL CHECK (created_at >= 0)
) STRICT;

CREATE TABLE history_tags (
    transfer_id TEXT NOT NULL REFERENCES transfers(transfer_id) ON DELETE CASCADE,
    tag_id INTEGER NOT NULL REFERENCES tags(tag_id) ON DELETE CASCADE,
    PRIMARY KEY (transfer_id, tag_id)
) WITHOUT ROWID;

CREATE TABLE pairing_replay_cache (
    invitation_id_hash BLOB PRIMARY KEY NOT NULL,
    consumed_at INTEGER NOT NULL CHECK (consumed_at >= 0),
    expires_at INTEGER NOT NULL CHECK (expires_at > consumed_at)
) STRICT;

CREATE INDEX idx_devices_last_seen ON devices(last_seen_at DESC);
CREATE INDEX idx_devices_favorite ON devices(favorite, last_seen_at DESC) WHERE favorite = 1;
CREATE INDEX idx_transfers_updated ON transfers(updated_at DESC);
CREATE INDEX idx_transfers_peer_updated ON transfers(peer_device_id, updated_at DESC);
CREATE INDEX idx_transfers_active ON transfers(state, updated_at)
    WHERE state IN ('connecting','authenticating','preparing','transferring','paused','retrying');
CREATE INDEX idx_items_transfer_state ON transfer_items(transfer_id, state);
CREATE INDEX idx_events_transfer_id ON transfer_events(transfer_id, event_id);
CREATE INDEX idx_replay_expiry ON pairing_replay_cache(expires_at);

-- PRAGMAs that are connection/runtime policy (WAL, synchronous, busy_timeout,
-- trusted_schema, defensive mode) are set and verified by the persistence adapter,
-- not assumed to persist from a migration connection.
