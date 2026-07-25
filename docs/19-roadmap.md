# 19. Development Roadmap

## Now — Foundation through 1.0 (Aug 2026–Jul 2027)

**Theme: dependable private LAN transfer.**

- Windows, macOS, Linux, Android.
- mDNS/UDP/manual/QR discovery and pairing; IPv4/IPv6.
- QUIC/TLS 1.3 with TLS/TCP fallback.
- Ed25519 identity, ephemeral X25519, AES-256-GCM app E2EE.
- Files/folders/batches/parallel streams, pause/cancel/retry/persistent resume.
- SHA-256, staging/atomic commit, path safety and collision policies.
- Settings/trusted devices/scoped auto-accept, history, logs, notifications.
- Bandwidth/adaptive optimization, zstd where useful.
- Clipboard and safely qualified previews.
- Material 3 responsive UI, dark/light, EN/ID, WCAG 2.2 AA.
- External audit, reproducible signed packages, SBOM/provenance.

Not every requested technology is forced into 1.0: libp2p, Wi-Fi Direct, GPU compression, browser, iOS, TURN, and dedupe ship only when they improve measured outcomes without weakening privacy/reliability.

## Next — 1.1/1.2 (Q3–Q4 2027)

**Theme: polish and controlled reach.**

- performance/battery tuning from opt-in/lab evidence;
- favorite/recent device workflows, richer history statistics;
- preview coverage and accessibility/localization expansion;
- CLI and stable local automation API;
- managed policy packs for schools/labs;
- Android Wi-Fi Direct production qualification;
- Flatpak/Store/F-Droid distribution maturity;
- plugin/RFC boundary design (no arbitrary in-process code yet).

## Later — 1.5 (2028 H1)

**Theme: optional wide-area direct transfer.**

- self-hostable invitation rendezvous;
- ICE/STUN direct connectivity;
- TURN/libp2p relay fallback with app E2EE and quotas;
- relay-only IP privacy mode;
- transparent connection/privacy details and cost controls;
- service hardening, regional deployment, abuse controls.

LAN mode remains independent and full-featured during service outage.

## Future — 2.0+ (2028+)

### Browser

WebRTC DataChannel first, WebTransport where interoperable. QR/manual/signaling replaces raw mDNS. User-selected filesystem access, conservative background expectations, same identity/handshake semantics and explicit capability subset.

### iOS

Rust static core + Flutter UI with Keychain, local-network permission, document picker, notification/background rules, and App Store review. Protocol compatibility precedes feature parity promises.

### Advanced efficiency

Trust-scoped dedup with privacy-proof design, sparse-file capability, better multi-disk scheduler, optional measured GPU compression. No global hash oracle or secret co-compression.

### Cryptographic evolution

Evaluate standardized hybrid post-quantum KEM combined with X25519, only after ecosystem maturity, audit, performance testing, and versioned migration. Preserve identity continuity and downgrade resistance.

## Roadmap decision criteria

A roadmap item advances when it has: validated user problem, abuse/threat analysis, platform feasibility, measurable target, maintenance owner, accessibility/localization plan, test strategy, and no unbounded central cost. Security/integrity is never traded for feature parity or marketing dates.

## Explicit exclusions until evidence changes

- cloud payload inbox/storage;
- accounts required for LAN;
- ad/analytics SDKs;
- public global DHT broadcasting device/file identity;
- unrestricted auto-accept;
- auto-open/execute received content;
- literal “anonymous,” “zero metadata,” or “infinite size” claims.
