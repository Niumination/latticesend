# LatticeSend

> A private, resilient, cross-platform device-to-device transfer system. No account. No cloud storage. No arbitrary file-size cap.

**Status:** architecture baseline / implementation-ready specification (22 July 2026)  
**License:** MIT  
**Name:** “LatticeSend” is a provisional product name; trademark and package-name clearance are release gates.

## What this repository contains

This package is the production blueprint requested before implementation: product requirements, technical architecture, wire protocol, local APIs, database migration, security threat model, accessible high-fidelity UI prototype, CI/CD, backlog, sprints, and delivery roadmap.

- Start at [`SPECIFICATION.md`](SPECIFICATION.md) for the 20 deliverables in order.
- Open [`ui/wireframes.html`](ui/wireframes.html) for the responsive high-fidelity screen gallery.
- Read [`docs/08-protocol-design.md`](docs/08-protocol-design.md) before implementing networking or cryptography.
- Machine-readable contracts are in [`api/openapi.yaml`](api/openapi.yaml), [`proto/`](proto/), and [`database/migrations/`](database/migrations/).

## Product promise

LatticeSend discovers nearby devices, authenticates peers, and streams files, folders, clipboard data, and URLs directly. LAN mode works without Internet or a central service. Optional WAN mode can use self-hostable rendezvous/STUN/TURN; relays see only end-to-end encrypted packets and never persist transfer content.

## Architecture at a glance

```mermaid
flowchart LR
  UI[Flutter stable UI\nMaterial 3 + Riverpod] <-->|typed FFI| CORE[Rust core\nDDD / hexagonal]
  CORE --> DISC[Discovery\nmDNS · UDP · QR · manual]
  CORE --> NET[Transport\nQUIC → WebRTC → TLS/TCP]
  CORE --> CRYPTO[E2EE\nX25519 · Ed25519 · HKDF-SHA256 · AES-256-GCM]
  CORE --> DB[(SQLite / SQLx)]
  NET <-->|ciphertext only| PEER[Peer device]
  NET -. optional .-> RELAY[Self-hostable\nrendezvous/STUN/TURN]
```

## Production technology baseline

The requirement named “Flutter 4,” but no official Flutter 4 stable release exists at the baseline date. Production therefore targets **the latest verified stable Flutter 3.x** (3.44.x at baseline), with an upgrade gate for Flutter 4 after official stable release and compatibility qualification. Rust is pinned to **1.97.1** at baseline. Dependencies are exact-pinned by lockfile and updated by reviewed automation, never by a floating “latest.”

| Area | Decision |
|---|---|
| UI | Flutter stable, Dart stable, Material 3, Riverpod, GoRouter, Freezed |
| Native core | Rust stable, Tokio, Quinn/QUIC, Serde, SQLx/SQLite, flutter_rust_bridge |
| Local IPC | gRPC over UDS / named pipe; authenticated loopback only when sockets are unavailable |
| P2P protocol | Versioned protobuf control frames; QUIC parallel streams; WebRTC DataChannel/browser fallback |
| Identity | Ed25519 long-term device identity in OS secure storage |
| Session | Ephemeral X25519, transcript signatures, HKDF-SHA-256, TLS 1.3 plus application E2EE |
| Payload | AES-256-GCM default; optional ChaCha20-Poly1305 capability |
| Integrity | SHA-256 file digest and resumable chunk/Merkle verification |
| Persistence | SQLite WAL; sensitive values encrypted at application layer using an OS-keystore key |
| Distribution | MSIX, notarized DMG, Flatpak/AppImage, signed Android AAB/APK |

## Scope truthfully stated

“Unlimited file size” means no application-imposed cap: protocol sizes use unsigned 64-bit integers, while actual limits remain the source/destination filesystem, available disk, OS APIs, and platform sandbox. “Zero copy” is a best-effort fast path: application-layer encryption necessarily touches bytes; the engine minimizes copies with pooled buffers, vectored I/O, and safe memory mapping.

## Planned developer quick start

The implementation phase will expose the following workflow:

```bash
# prerequisites: Flutter stable, Rust stable, protoc, platform SDKs
just bootstrap
just generate
just lint
just test
just run-desktop
```

This architecture package intentionally does not pretend to be a completed production binary. It defines the contracts, controls, quality gates, and phased backlog required to build one safely.

## Core principles

1. **Local first:** LAN transfers do not depend on Internet infrastructure.
2. **Secure by construction:** no unauthenticated acceptance, no custom cryptographic primitives, no secret-bearing logs.
3. **Progress survives failure:** content-addressed chunk verification and atomic checkpoints make resume normal.
4. **Honest privacy:** optional relays and discovery metadata are documented, minimized, and user-controllable.
5. **Accessible by default:** WCAG 2.2 AA, keyboard support, reduced motion, screen readers, and non-color status cues.
6. **Replaceable edges:** discovery, transport, persistence, notifications, and platform services implement ports around a stable domain core.

## Documents

See [`docs/00-index.md`](docs/00-index.md) for the full map, ownership, and review gates.

## Security

Do not report vulnerabilities in public issues. Follow [`SECURITY.md`](SECURITY.md). The target baseline is OWASP ASVS 5.0 Level 2 plus relevant Level 3 cryptography controls and OWASP MASVS 2.1.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). All contributions require signed commits or DCO sign-off, passing quality gates, and review by CODEOWNERS for protocol/security changes.
