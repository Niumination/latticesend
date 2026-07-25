# 3. Technical Specification

## 3.1 Scope and terminology

This document turns the PRD into implementable boundaries. “Core” is the Rust library shared by native clients. “Peer protocol” is the network protocol between devices. “Local API” is the private UI/daemon boundary and is not exposed on a LAN. “Coordination service” means optional rendezvous/STUN/TURN; it never receives plaintext transfer content.

Normative words **MUST**, **SHOULD**, and **MAY** follow RFC 2119 meaning.

## 3.2 Technology baseline (22 July 2026)

| Layer | Selected | Notes |
|---|---|---|
| UI runtime | Latest qualified Flutter stable (3.44.x baseline), bundled Dart | Upgrade quarterly after compatibility lane; do not claim Flutter 4 before official stable |
| UI architecture | Feature-first MVVM, Riverpod, GoRouter, Freezed/immutable DTOs | Widgets do not call FFI directly; application controllers do |
| Native bridge | flutter_rust_bridge with generated typed bindings | Stable facade, cancellable async streams, no raw pointers in Dart API |
| Core runtime | Rust 1.97.1 stable, Tokio | Workspace MSRV is explicit; lockfile committed |
| Local HTTP | Axum, opt-in diagnostics only | Loopback or OS socket; random token; disabled in normal client |
| Local RPC | Tonic/protobuf | UDS on Unix, named pipe Windows; Android in-process FFI |
| P2P QUIC | Quinn + rustls, ALPN `latticesend/1` | Adapter allows later QUIC implementation swap |
| Web/browser | WebRTC DataChannel; WebTransport evaluation | Browser cannot use raw UDP/mDNS or native FFI |
| Optional P2P support | rust-libp2p behind feature flag | Rendezvous/NAT research; not in the critical LAN data path initially |
| Discovery | `mdns-sd`/platform Bonjour adapter + custom UDP fallback | Interface-aware aggregator deduplicates observations |
| Serialization | Protobuf for peer/local control; canonical CBOR only for QR envelope if smaller | Bounded decoding and unknown-field compatibility |
| Persistence | SQLite WAL via SQLx | Application-encrypted sensitive columns; schema migrations |
| Cryptography | rustls/ring or audited RustCrypto crates, Ed25519, X25519, HKDF-SHA-256, AES-256-GCM | No primitive implementation; one selected provider per build to limit complexity |
| Compression | zstd | Before encryption, eligible content only, bounded resource use |
| Hashing | SHA-256 | File integrity and fingerprints; BLAKE3 may be optional local optimization only after protocol agreement |
| Observability | `tracing`, structured JSON/text sink | Local-only by default, redacted, rotating |

### Rust versus Go core

| Dimension | Rust | Go |
|---|---|---|
| Memory/control | Deterministic ownership, low overhead, good buffer control | GC simplifies development but can introduce active-transfer pauses/peak memory |
| FFI/mobile | Static libraries and C ABI fit native embedding, but build tooling is more complex | `gomobile` works but generated bindings and runtime embedding can be restrictive |
| Safety | Compile-time memory/thread safety; unsafe can be denied | Memory-safe runtime; data races still need discipline |
| Networking | Strong Tokio/Quinn/rustls ecosystem | Excellent standard networking and mature Pion WebRTC |
| Binary/runtime | Small tunable static core; no GC | Simple cross-compile, bundled runtime, often larger resident memory |
| Team velocity | Higher learning/compile cost | Often faster onboarding |
| Decision | **Rust selected** for shared high-throughput native engine, memory bounds, and FFI control | Go remains viable for optional coordination services where operational simplicity matters |

## 3.3 System modes

1. **LAN private mode (default):** mDNS/UDP/manual/QR; QUIC then TCP/TLS; no Internet dependencies.
2. **Hotspot/direct mode:** same protocol over peer-created hotspot or Android Wi-Fi Direct adapter.
3. **WAN direct mode (later, opt-in):** rendezvous + STUN, direct QUIC/WebRTC where possible.
4. **WAN relayed mode (later, opt-in):** TURN/libp2p relay; relay handles only E2EE bytes and transient routing state.
5. **Browser mode (future):** WebRTC signaling via QR/manual link or rendezvous; constrained file access and background behavior.

## 3.4 Bounded contexts

- **Identity & Trust:** identity key, fingerprints, pairing invitation, trust policies.
- **Discovery:** observations, presence, endpoint ranking, interface lifecycle.
- **Transfer:** offer, manifest, scheduler, chunk ledger, verification, commit.
- **Transport:** connections, streams, congestion/backpressure, migration/fallback.
- **Content:** file/folder scanning, path policy, preview, clipboard.
- **History:** privacy-scoped records, statistics, export.
- **Platform:** secure storage, file picker, notifications, background tasks, power/network state.
- **Settings & Policy:** user settings, managed overrides, validation.

## 3.5 Layering

```text
Flutter presentation
  → application use cases / view models
    → generated FFI facade
      → Rust application services
        → domain entities, policies, state machines, ports
          → adapters: QUIC/WebRTC/TCP, discovery, SQLite, filesystem, keystore, OS
```

Dependency direction always points inward. Adapters translate OS/library errors to typed domain errors. Domain code has deterministic clocks/random providers injected in tests.

## 3.6 Rust core module contracts

| Port | Key operations |
|---|---|
| `IdentityStore` | load/create identity, sign transcript, fingerprint, rotate with migration |
| `TrustRepository` | lookup, approve, revoke, key-change quarantine, policy evaluation |
| `DiscoveryProvider` | start/stop, observations stream, advertise minimal presence |
| `ConnectionPlanner` | rank endpoints/transports, race safely, fallback, cancel losers |
| `SecureChannel` | authenticate, capability negotiate, control stream, data streams, exporter keys |
| `ManifestSource` | scan roots, stable file identity, canonical relative path, digest plan |
| `ChunkReader/Writer` | bounded read/write, sparse ranges, flush/checkpoint, atomic commit |
| `TransferRepository` | create, event append, state checkpoint, resume lookup, terminalize |
| `PowerNetworkAdvisor` | metered/battery/thermal/network hints |
| `Notifier` | incoming/progress/terminal OS notifications |
| `Clock/Entropy` | testable monotonic/wall clocks and CSPRNG boundary |

## 3.7 Core entities and invariants

### Device identity

`DeviceId = SHA-256("latticesend-device-id-v1" || Ed25519PublicKey)`. The full digest is canonical; UI may show grouped prefixes but security decisions compare all bytes. Display name is mutable and untrusted.

### Transfer

A transfer owns a UUIDv7-like sortable identifier generated with CSPRNG/time, direction, immutable peer identity, manifest digest, negotiated policy, state, progress counters, and terminal result. Bytes verified MUST NOT exceed bytes received; bytes committed MUST NOT exceed bytes verified.

### Transfer item

An item has stable item ID, canonical relative path, kind, size, optional metadata, source identity tuple, SHA-256, and status. No protocol path is absolute. Item IDs are random or manifest-local; never derived solely from a sensitive filename.

### Chunk ledger

Verified ranges are non-overlapping, sorted, and bounded to item size. Persistence uses range/run encoding, not one SQL row per chunk. A chunk is acknowledged only after authenticated decryption, bounds checks, write success, and digest check when a chunk hash is available.

## 3.8 Transfer algorithm

1. Scan selected roots under strict path policy; bound entry count/depth and stream manifest pages.
2. Connect, authenticate peer, negotiate protocol/capabilities/limits.
3. Send encrypted offer summary; recipient evaluates trust/auto-accept and prompts.
4. Exchange manifest digest and paged encrypted entries after acceptance.
5. Receiver validates names, collisions, destination, permissions, and free-space estimate; creates staging plan.
6. Receiver returns missing ranges, supported compression, and stream/backpressure limits.
7. Scheduler chooses 256 KiB initial chunks (adaptive 64 KiB–4 MiB), max four data streams and two active items by default.
8. Sender optionally compresses an eligible chunk/frame, encrypts with item/transfer key, and writes framed bytes.
9. Receiver authenticates/decrypts, decompresses within declared bounds, validates and writes at offset, then coalesces checkpoint ranges.
10. On item completion, receiver computes SHA-256 over logical bytes, compares expected, fsyncs per policy, resolves destination collision policy, and atomically renames when possible.
11. Receiver sends verified completion receipt; sender marks success. “Delete source” (future) is permitted only after this signed/session-authenticated receipt and fresh confirmation.

## 3.9 Connection planning

Rank candidates by: previously working endpoint → same-subnet private address → IPv6 global/private → IPv4 → manual/QR endpoint → optional WAN. Happy-eyeballs races are staggered (not unconstrained). QUIC gets a bounded attempt; TCP/TLS starts when UDP appears blocked. All losing sockets are canceled. No fallback may skip peer authentication or app E2EE.

## 3.10 Flow control and performance

- Transport flow control plus application credit prevents sender memory growth.
- Fixed-size pooled buffers are zeroized only for secret material; payload buffers are reused after authentication boundary.
- Memory mapping is reserved for stable regular files and bounded windows; removable/network filesystems use async buffered reads.
- Hashing/compression use a bounded CPU pool, never Tokio I/O workers.
- Adaptive controller uses EWMA throughput/RTT, receiver write latency, loss, CPU, thermal and power hints.
- Compression samples up to 256 KiB; skip known compressed MIME/extensions or gain <5%.
- GPU compression is a post-1.0 feature flag and must not receive secrets from unrelated origins in a shared context.

## 3.11 FFI and application API

Dart receives immutable DTOs and event streams. Every long operation returns an operation ID and is cancel-safe. FFI methods never block the UI isolate, leak Rust panics, or return secret key bytes. Error payload: stable code, localization parameters, retry class, optional redacted diagnostic ID.

Example facade:

```text
initialize(config) -> AppSnapshot
watchEvents(cursor?) -> Stream<AppEvent>
startDiscovery() / stopDiscovery()
createOffer(selection, peerId, options) -> TransferId
respondToOffer(transferId, decision, destination?)
pause/resume/cancel/retry(transferId)
createPairingInvite() -> PairingInviteDto
verifyPairing(inviteId, sasDecision)
getHistory(query) -> Page<HistoryRecord>
updateSettings(patch, expectedRevision) -> Settings
exportDiagnostics(options) -> SavedArtifact
```

## 3.12 Settings precedence

`compiled safety floor > managed policy > user setting > negotiated session value > adaptive runtime value`. A lower-precedence layer cannot weaken a safety floor. Managed settings show lock/reason in UI. Settings updates use optimistic revision checks.

## 3.13 Error model

Every error has:

- stable code (e.g. `storage.disk_full`);
- source category and stage;
- retryability (`never`, `manual`, `automatic_after`);
- user message key + safe parameters;
- redacted internal chain and correlation ID;
- optional recovery actions.

| Condition | Behavior |
|---|---|
| Network failure/lost connection | checkpoint; exponential backoff with jitter; resume; cap attempts/time |
| Disk full | pause writes, stop credits, retain safe staging/checkpoint, offer destination/cleanup |
| Permission denied | stop affected item/transfer; ask to choose/grant destination; no privilege workaround |
| Version mismatch | show supported range and upgrade path; never attempt unversioned fallback |
| File locked/source changed | pause/fail item with explicit retry/rescan; do not send inconsistent bytes |
| Checksum failed | discard affected staging item/ranges, bounded retry, terminal integrity error after threshold |
| Timeout | stage-specific timeout; keep resumable state if authenticated and safe |

## 3.14 Data retention

- Transfer payload: sender source and receiver destination only; staging cleaned by age/policy.
- History: local, default 90 days or 1,000 records; user can disable/delete/export.
- Logs: rotating, default 7 days / 20 MiB; no payload/full paths.
- Pairing invitations/session keys: memory only, expiry/replay cache; no retention after use.
- Trust identity: until user revokes; key material in secure storage.
- Relay: no payload persistence; short-lived connection metadata only when operationally required and documented.

## 3.15 Compatibility

Protocol header advertises major/minor and capability IDs. Same major uses protobuf unknown-field tolerance and feature negotiation. A sender never assumes support from app version alone. Capability downgrade is transcript-bound. Previous minor remains supported through the next stable release. Golden packet fixtures and interop matrix are release gates.

## 3.16 Feature flags

Compile-time: `transport-webrtc`, `libp2p-experimental`, `preview-pdf`, `sqlcipher`, `gpu-compression-experimental`, `managed-policy`. Runtime rollout flags are local configuration—not remote tracking—and cannot weaken security defaults.

## 3.17 Out-of-process daemon decision

- Desktop MVP may embed core in the Flutter process for simpler lifecycle.
- Background transfers can move to `latticesendd` after the local gRPC boundary is stable.
- Android uses a foreground service and embedded Rust core; process death is handled through persisted resume.
- If daemon mode is enabled, OS ACLs and peer credentials authenticate the UI; TCP loopback requires an install-scoped random token and origin restrictions.
