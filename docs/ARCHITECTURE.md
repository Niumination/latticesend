# Architecture Reference

The canonical architecture specification is [04-architecture.md](04-architecture.md), supported by:

- [03-technical-specification.md](03-technical-specification.md)
- [05-folder-structure.md](05-folder-structure.md)
- [06-database-design.md](06-database-design.md)
- [07-api-specification.md](07-api-specification.md)
- [08-protocol-design.md](08-protocol-design.md)
- [11-security-design.md](11-security-design.md)
- [ADRs](adr/)

## One-paragraph summary

A Flutter feature-first MVVM client calls a shared Rust application/domain core through generated typed FFI. The core uses hexagonal ports for discovery, authenticated transport, filesystem, persistence, key storage, notifications, and power/network hints. QUIC/TLS 1.3 is the primary peer transport, TLS/TCP the native fallback, and WebRTC the future browser/WAN adapter. Ed25519 identities and ephemeral X25519 derive application-level E2EE keys. SQLite stores crash-safe transfer/range checkpoints and privacy-scoped history. Optional coordination services never become a dependency of LAN mode and never receive plaintext content.
