# 8. Protocol Design

**Protocol:** LatticeSend Peer Protocol (LSP)  
**ALPN:** `latticesend/1`  
**Status:** draft for implementation and independent cryptographic review  
**Principle:** transport-independent authenticated semantics; no downgrade may remove identity authentication, E2EE, limits, or integrity.

## 8.1 Protocol layers

```text
Discovery: mDNS / bounded UDP / manual endpoint / QR / optional rendezvous
    ↓ untrusted endpoint hint
Transport: QUIC + TLS 1.3 | TLS 1.3/TCP | WebRTC DataChannel
    ↓ reliable ordered control and reliable/unordered-capable data abstraction
Authentication: Ed25519 identity + ephemeral X25519 + signed transcript + optional QR PSK
    ↓ session root
Record protection: HKDF-SHA-256 subkeys + AES-256-GCM
    ↓ encrypted control records and data records
Application: capabilities, offer, manifest, resume, chunks, receipts, errors
```

TLS protects each transport hop and QUIC requires it. Application record protection provides consistent E2EE when WebRTC/TURN or another relay terminates transport. A relay can observe endpoints, timing, direction, packet sizes, and availability but not application types, names, metadata, clipboard, previews, or payload.

## 8.2 Identifiers and registries

- Protocol version: `(major:uint16, minor:uint16)`; major 1 for this document.
- Device identity key: Ed25519 public key (32 bytes).
- Canonical device ID: `SHA-256("latticesend-device-id-v1" || public_key)`.
- Transfer/item/session IDs: random 128-bit minimum; UUID rendering is presentation only.
- Hash ID 1: SHA-256 (required).
- AEAD ID 1: AES-256-GCM (required); ID 2 ChaCha20-Poly1305 optional.
- KEX ID 1: X25519; signature ID 1: Ed25519; KDF ID 1: HKDF-SHA-256.
- Compression ID 0: none; ID 1: Zstandard with an allowed parameter subset.
- Capability numbers are append-only and never reused.

No display name, IP, or filename is an identity.

## 8.3 Transport profile

### QUIC

- TLS 1.3 only and ALPN `latticesend/1`.
- One bidirectional control stream; unidirectional data streams; a new control stream may replace a failed one only through an authenticated epoch transition.
- Disable 0-RTT for pairing, trust changes, offers, acceptance, deletion, and all non-idempotent commands. Version 1 disables application 0-RTT entirely.
- Connection migration is allowed only after session authentication and platform qualification.
- Keepalive is adaptive and off while idle unless an active/background transfer needs it.

### TCP fallback

- TLS 1.3 with the same certificate/transcript binding.
- Multiplex logical streams with bounded scheduler frames. A slow data item cannot starve control frames.
- Never fall back to plaintext HTTP or unencrypted raw TCP.

### WebRTC

- DTLS/SCTP protects the WebRTC hop; LSP record encryption remains mandatory.
- Control DataChannel: ordered/reliable. Data channels: bounded number, reliable; unordered partial reliability is future-only and cannot weaken chunk verification.
- Signaling messages carry only invitation/routing data and public candidates; no plaintext offer/manifest.

### Certificate binding and pinning

Each connection uses a short-lived TLS certificate. Its SPKI fingerprint, validity window, roles, ALPN, and TLS exporter context are included in the signed LSP transcript. A known peer verifies the signature against the pinned Ed25519 identity and rejects key/certificate changes. An unknown self-signed certificate is accepted only into a restricted pre-authentication state; no transfer decision or trusted identity is derived from TLS alone.

## 8.4 Discovery Protocol

### mDNS/DNS-SD

Service type: `_latticesend._udp.local.` (QUIC). Optional TCP fallback is not separately advertised; capability negotiation provides it.

TXT keys (hard maximum aggregate 400 bytes):

| Key | Meaning |
|---|---|
| `v` | discovery schema major (`1`) |
| `a` | 96-bit rotating advertisement ID, Base32 |
| `p` | QUIC port |
| `c` | coarse capability bitset, no content state |
| `e` | short presence epoch |

Human display name, stable device ID, public key, filenames, file counts, trust status, and OS patch version MUST NOT be advertised. The advertisement ID rotates every 15 minutes and on network change. Browsers may be shown a generic “LatticeSend device” until authentication.

### UDP fallback

- Destination: administratively selected multicast group where supported; IPv4 broadcast only on private interfaces as last resort.
- IP TTL/hop limit: 1. Packet ≤512 bytes.
- Packet: magic `LSD1`, kind, random query nonce, advertisement ID, port, version/capability summary, CRC32C for accidental corruption (not authentication).
- Responses echo nonce, are no larger than request plus 64 bytes, use random 0–250 ms jitter, and are limited globally and per source.
- Reject non-local source ranges, malformed lengths, fragmentation, and amplification patterns.
- Presence is always untrusted; successful peer authentication is required.

### Manual endpoint

Accept DNS name, IPv4, bracketed IPv6, link-local scope, and optional port. Normalize only for parsing; present the resolved endpoint and identity fingerprint before trust. Do not persist raw endpoints unless user marks the device trusted/recent and policy allows it.

### QR invitation

Compact canonical CBOR (then QR binary/Base45 as platform requires):

```text
{
  1: version=1,
  2: invitation_id=random128,
  3: invitation_secret=random256,
  4: expires_at,
  5: inviter_device_id_sha256,
  6: endpoints[],
  7: optional rendezvous token,
  8: feature constraints
}
```

The QR is a bearer secret: never log, screenshot automatically, place on clipboard, include in analytics, or persist after consumption/expiry. TTL defaults to 3 minutes, maximum 5; one successful use; replay cache stores only invitation ID hash. URI wrappers must use an OS-declared custom scheme and avoid browser navigation/history.

## 8.5 Pre-authentication limits

Before identity authentication, a connection may exchange only handshake messages, each ≤64 KiB, within 10 seconds and three logical steps. CPU-expensive work, manifest scanning, preview decoding, filesystem writes, persistent trust, and user notification storms are prohibited. Per-interface/source/global token buckets limit concurrent handshakes and failures.

## 8.6 Authenticated handshake

The following is a construction proposal, not permission to invent primitives. Implement it through reviewed library APIs and publish vectors before interoperability testing.

### Inputs

- `I_A`, `I_B`: Ed25519 identity public keys.
- `e_A`, `e_B`: fresh X25519 ephemeral key pairs from OS CSPRNG.
- `n_A`, `n_B`: fresh 32-byte nonces.
- `tls_binding`: TLS exporter plus certificate SPKI hashes and transport role.
- `psk`: optional QR invitation secret; absent for SAS/manual pairing.
- Exact serialized hello messages and selected capabilities/limits.

### Transcript

```text
T0 = SHA-256(
  "LSP1 transcript" || role_labels ||
  canonical(ClientHello) || canonical(ServerHello_without_signature) ||
  tls_binding
)
server_sig = Ed25519.Sign(sk_B, "LSP1 server auth" || T0)

T1 = SHA-256(T0 || server_sig || canonical(ClientAuthentication_without_signature))
client_sig = Ed25519.Sign(sk_A, "LSP1 client auth" || T1)

T = SHA-256(T1 || client_sig || selected_version || capability_digest || limits_digest)
```

Serialization for transcript fields is canonical and independently test-vectored; unknown fields are included according to the canonicalization rule so intermediaries cannot alter capability meaning.

### Key schedule

```text
DH = X25519(e_A_private, e_B_public)
psk_input = psk if QR pairing else empty
extract_salt = SHA-256("LSP1 salt" || T || tls_binding)
handshake_secret = HKDF-Extract(extract_salt, DH || psk_input)
root = HKDF-Expand(handshake_secret, "LSP1 root" || T, 32)
finished_A/B = HKDF-Expand(root, "finished A/B" || T, 32)
control_A/B_key, control_A/B_nonce = HKDF-Expand-Label(root, role + " control", T)
transfer_seed = HKDF-Expand(root, "transfer seed" || T, 32)
sas_key = HKDF-Expand(root, "SAS" || T, 32)
```

QR invitation proof is a transcript MAC under a key derived from `psk`; the raw secret never crosses the connection. Absence/presence of PSK, selected algorithms, limits, roles, and fallback transport are bound into `T`. All-zero X25519 output and invalid keys are rejected.

### SAS/PIN

For untrusted non-QR peers, both UIs display a uniformly derived short authentication string (for example, 4 words from a fixed reviewed list plus optional 6 digits). Users must compare both devices. The six digits are never a password or entropy source and failed confirmations are rate-limited. Accessibility provides readable words and grouped digits, never color alone.

### Finished and trust

Both sides send `HandshakeFinished` MACs before any offer. A peer becomes trusted only after successful cryptographic verification **and** explicit local confirmation. Trust stores the full identity key/device ID. Device-key change is a hard, user-visible quarantine.

## 8.7 Application record protection

All messages after `HandshakeFinished` are encoded then protected with AES-256-GCM.

Outer record (visible to transport/relay):

```text
magic(2) | record_version(1) | flags(1) | key_epoch(varint) |
stream_number(varint) | record_sequence(varint) | ciphertext_length(varint) |
ciphertext_and_tag
```

Maximum outer header is bounded; varints with non-minimal or overflowing forms are rejected. The inner plaintext begins with message type, schema version, transfer scope, and protobuf body. These values are therefore hidden from a relay.

For each direction and logical stream:

```text
stream_key = HKDF-Expand(root_or_transfer_key,
  "record key" || direction || stream_number || key_epoch, 32)
base_nonce = HKDF-Expand(..., "record nonce" ..., 12)
nonce = base_nonce XOR left_pad_96(record_sequence)
AAD = outer_header_without_ciphertext || session_id || transcript_hash
```

A `(key, nonce)` pair MUST never repeat. Sequence numbers start at zero per new stream key and are monotonic; wrap is forbidden. Rekey occurs before `2^32` records or configured byte/time limits, whichever is first. New authenticated sessions always derive fresh roots. Replay/out-of-window sequences close the affected stream/session according to severity.

Implementation rule: use a library AEAD API, constant-time verification, and decrypt before parsing. Authentication failure is terminal for the session and is not automatically retried as a checksum error.

## 8.8 Capability negotiation

The initiator proposes versions, capability `(id, version, parameters)`, and limits. Responder selects an intersection. Both hash the exact selected set into the transcript. Required v1 capabilities:

- encrypted control records;
- file/folder manifest v1;
- SHA-256 final verification;
- range resume v1;
- pause/cancel/idempotent command sequence;
- staged atomic commit semantics.

Optional: Zstandard, chunk digests/Merkle, clipboard classes, preview hints, TCP fallback advertisement, WebRTC, sparse files, dedupe. Unknown capability IDs are ignored unless marked required. No silent fallback after transcript confirmation.

## 8.9 Offer and acceptance

An encrypted `Offer` contains opaque transfer ID, content class, count, total logical bytes, manifest digest, requested optional behaviors, and expiry. It does not include names before acceptance unless the user enables a policy allowing preview metadata. Receiver decision includes reason code safe for the sender, destination capacity estimate, collision policy, and receiver limits.

Auto-accept is evaluated locally against authenticated full peer ID, trust revision, content classes, total size, network class, destination, expiry, managed policy, and current capacity. A name match is never sufficient.

## 8.10 Manifest protocol

- Manifest entries are paged, chained by SHA-256, and finalized by a manifest digest.
- Paths are relative UTF-8 with `/` separator, no empty/`.`/`..` component, NUL, absolute prefix, drive/UNC prefix, or control ambiguity. Max path bytes/depth are negotiated within hard bounds.
- Protocol v1 requires valid UTF-8. Non-UTF-8 source names are skipped with an explicit item error or renamed by explicit user policy; they are never lossy-converted silently.
- The receiver performs platform-specific reserved-name, case-folding, and Unicode normalization collision checks before writes.
- Directory entries preserve empty directories. v1 preserves basic modified time and portable mode hints where allowed; ACLs, ADS, ownership, device files, sockets, and FIFOs are excluded.
- Symlinks are skipped by default. A negotiated metadata-only feature may recreate safe relative links under explicit policy; links are never followed during scan or write.
- Sender captures source identity and rechecks size/identity/time around reading; changes invalidate affected content and resume plan.

The manifest digest covers version, entry order, IDs, canonical paths, kinds, sizes, portable metadata, and expected SHA-256 values. For streaming-hash mode where full file hash is not known initially, the capability defines commitments and final receipt; MVP SHOULD precompute or pipeline with a clear “preparing” phase.

## 8.11 Transfer key hierarchy

```text
transfer_key = HKDF-Expand(transfer_seed,
  "LSP1 transfer" || transfer_id || peer_ids || manifest_digest, 32)
item_key_seed = HKDF-Expand(transfer_key,
  "item" || item_id || expected_size || expected_sha256, 32)
stream record keys = derive as section 8.7 using unique stream_number/epoch/direction
```

Control and payload use distinct keys. Sender/receiver role labels prevent reflection. Transfer keys are removed after terminal completion/retention window; resume across a new connection derives a new session transfer key only after peer-bound resume authorization.

## 8.12 Chunking, streaming, and flow control

- Initial plaintext chunk: 256 KiB; adaptive range 64 KiB–4 MiB.
- Sender never has more than receiver credit plus bounded transport buffers in flight.
- Each decrypted chunk identifies transfer, item, offset, length, compression, key epoch, and optional chunk SHA-256.
- Check `offset + length` with overflow-safe arithmetic and ensure it lies inside declared item size before allocation/write.
- Different item/range chunks may travel on parallel streams; one item range is not concurrently written by two tasks unless the writer guarantees disjoint offsets.
- Receiver acknowledges only ranges that passed AEAD, decompression limits, bounds, write, and configured durability checkpoint.
- Progress distinguishes network received, cryptographically verified, and committed.

### Compression

Compression happens before record encryption. Receiver decrypts to a bounded compressed buffer, then decompresses to exactly the authenticated declared plaintext length, never exceeding chunk/file limits. Dictionary IDs must be negotiated and fixed; untrusted custom dictionaries are prohibited in v1. Skip known compressed/encrypted formats and abort compression for low gain. Secret clipboard/control data is never co-compressed with attacker-controlled file content.

### Copy minimization

Use pooled aligned buffers, vectored I/O, and bounded memory-map windows. Application AEAD and hashing require touching bytes; the protocol makes no literal zero-copy promise.

## 8.13 Resume protocol

1. Sender reconnects and fully authenticates the same peer identity.
2. `ResumeRequest` names an unguessable transfer ID and exact manifest digest.
3. Receiver verifies direction, peer ID, non-terminal/correct state, staging metadata, policy, and expiry.
4. Receiver returns authenticated compressed missing ranges plus checkpoint sequence.
5. Sender revalidates each source identity/hash commitment and sends only missing ranges under new session keys.
6. Duplicate chunk/range delivery is idempotent. Receiver may re-verify existing range hashes before trusting a recovered ledger.

Ranges are sorted, non-overlapping, bounded, and encoded compactly. A malicious range list cannot cause integer overflow, excessive allocation, source reads outside the file, or quadratic merging. For very large manifests, resume plans are paged. If the source changed, only the affected item is invalidated when the manifest capability safely supports it; otherwise create a new transfer.

## 8.14 Pause, cancel, retry

Commands carry monotonic `command_seq` and are idempotent. Pause stops new scheduling, drains/discards bounded in-flight records safely, persists a checkpoint, then acknowledges. Cancel transitions once, revokes outstanding stream capability, and applies the local staging-retention policy; it does not imply deletion of committed destination files. Automatic retry applies only to recoverable network/resource errors with exponential backoff, full jitter, max attempts, and max elapsed time. Authentication, protocol violation, or repeated integrity failure never loops automatically.

## 8.15 Integrity and commit

- AES-GCM authenticates each record in transit.
- Optional chunk SHA-256/Merkle validates range correctness and efficient resume.
- Mandatory final SHA-256 validates logical file bytes against manifest/commitment.
- Destination remains a randomized, owner-only staging file.
- After full digest match: flush file, apply safe metadata, fsync according to policy, and atomically rename on same filesystem.
- Cross-volume or non-atomic filesystems use a documented copy-verify-finalize path and UI indicates weaker atomicity.
- Existing files follow explicit `ask`, `rename`, `skip`, or `replace`; replace uses atomic swap/backup when platform supports it.
- `TransferReceipt` is session-authenticated and includes manifest digest, committed count/bytes, and result. Sender UI reports complete only after receipt, not merely socket send completion.

## 8.16 Folder/path safety

Receiver joins protocol components through a capability-safe filesystem API rooted at an already-open destination directory. It does not concatenate an unchecked string. Each traversal step rejects links/reparse points when policy forbids them. Final resolved parent must remain beneath root. Windows reserved names (`CON`, `NUL`, etc.), trailing dots/spaces, ADS colons, UNC/device prefixes, case collisions, and long-path behavior are handled before writes. macOS normalization and Linux case sensitivity are included in collision simulation.

## 8.17 Deduplication (post-MVP)

Dedup is disabled in v1 MVP. A future capability may let an authenticated receiver claim possession of chunks within the **same trust relationship and local destination policy**. It must use challenge/proof or receiver-local indexing, rate limits, and salted/scoped identifiers to avoid a global “does this user have file X?” oracle. Sender still requires a completion proof; receiver verifies final SHA-256. No LAN hash inventory is broadcast.

## 8.18 NAT traversal and relays

WAN mode is opt-in:

1. Invitation/rendezvous exchanges short-lived signed endpoint tokens.
2. ICE/STUN discovers candidates; direct authenticated connection is preferred.
3. TURN or libp2p relay is a fallback. Relay authorization is time/byte scoped.
4. LSP handshake and app E2EE are unchanged; a relay cannot assert peer identity.
5. Relay-only privacy mode withholds host candidates where supported, trading speed/cost for IP privacy from the peer.

TURN cannot be truthfully described as “no server”; product copy says “no cloud storage” and “LAN needs no server.”

## 8.19 Error handling

`ProtocolError` carries a stable safe code and correlation ID, not parser details. Classes:

- `protocol.unsupported_version`
- `protocol.capability_required`
- `auth.identity_mismatch`, `auth.invite_expired`, `auth.transcript_invalid`
- `offer.rejected`, `policy.denied`
- `manifest.invalid_path`, `manifest.limit_exceeded`, `manifest.digest_mismatch`
- `storage.disk_full`, `storage.permission_denied`, `storage.file_locked`
- `source.changed`
- `integrity.chunk_mismatch`, `integrity.file_mismatch`
- `network.timeout`, `network.unavailable`
- `resource.rate_limited`, `resource.busy`

Malformed length, AEAD failure, replay, transcript failure, impossible state, and repeated integrity mismatch close the session. Disk full and temporary network loss preserve safe resumable state.

## 8.20 Compatibility

- Peers exchange supported min/max; select the highest common version within same major.
- Selected version, all algorithms, capability set, limits, roles, and fallback are transcript-bound.
- Unknown protobuf fields are preserved/ignored according to implementation policy but included in canonical transcript where relevant.
- Required capability unknown → fail safely. Optional unknown → omit explicitly.
- Current stable interoperates with previous minor. Golden vectors cover every frame and handshake; differential decoder tests compare implementations.

## 8.21 Protocol test vectors and conformance

Before alpha, publish non-secret deterministic vectors for:

1. device ID/fingerprint;
2. transcript canonicalization;
3. Ed25519 signatures and X25519 shared secret;
4. key schedule with and without invitation PSK;
5. SAS derivation;
6. control and data record AEAD, sequence/rekey;
7. manifest page/digest;
8. range codec edge cases;
9. compressed and uncompressed chunk;
10. final receipt;
11. invalid vectors for every parser limit and authentication failure.

Conformance suite runs sender/receiver current ↔ previous release over QUIC/TCP/WebRTC adapters with loss, duplication, reordering at abstraction boundaries, interface change, clock skew, and malicious corpus.

## 8.22 Open review items

- Select and freeze canonical transcript encoding (deterministic protobuf subset vs dedicated canonical structure).
- Validate app-layer AEAD key schedule and TLS exporter binding with an independent cryptographer.
- Decide whether full-file SHA-256 is precomputed or securely committed while streaming for huge files.
- Finalize short-lived certificate format/custom verification without weakening rustls guarantees.
- Benchmark AES-GCM vs ChaCha20-Poly1305 across ARM/x86; AES-256-GCM remains required.
- Define sparse-file and metadata capabilities after cross-platform corpus testing.
