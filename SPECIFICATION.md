# LatticeSend — Complete Product & Engineering Specification

**Provisional product name:** LatticeSend  
**Baseline:** 22 July 2026  
**License:** MIT  
**Status:** implementation-ready architecture package; not a completed binary

This master document assembles the twenty requested deliverables in the required order. Machine-readable OpenAPI, protobuf, SQL migration, CI workflows, design tokens, and the high-fidelity HTML screen gallery remain separate linked artifacts.

> Production correction: the prompt requested Flutter 4, but the verified stable baseline is Flutter 3.44.6; Flutter 4 has no official stable release at this date. The plan therefore pins the latest qualified stable release and adds a Flutter 4 migration gate after official release and platform qualification. Rust is pinned to 1.97.1 at baseline.

## Artifact map

- Interactive high-fidelity screens: [`ui/wireframes.html`](ui/wireframes.html)
- OpenAPI: [`api/openapi.yaml`](api/openapi.yaml)
- Protobuf/gRPC: [`proto/latticesend/v1/`](proto/latticesend/v1/)
- SQLite migration: [`database/migrations/0001_initial.sql`](database/migrations/0001_initial.sql)
- CI/CD: [`.github/workflows/`](.github/workflows/)
- Optional WAN test infrastructure: [`infra/docker-compose.yml`](infra/docker-compose.yml)
- Standards/technology baseline: [`docs/REFERENCES.md`](docs/REFERENCES.md)

---

# 1. Product Vision

## Vision statement

**LatticeSend makes moving data between nearby or personally controlled devices feel instant and universal, while keeping the user—not a cloud provider—in control of the bytes and the trust decision.**

## Problem

People routinely move files through email, chat, and cloud drives even when both devices are in the same room. Platform-native experiences are fast but ecosystem-bound; many cross-platform alternatives are inconsistent under network failure, expose too much discovery metadata, cannot reliably resume large folder transfers, or hide relay/privacy behavior.

## Product thesis

A shared Rust transfer core, a native-quality Flutter interface, and a layered transport strategy can provide one predictable experience across Windows, macOS, Linux, and Android. LAN mode must remain useful with no Internet. Optional WAN connectivity may use self-hostable coordination infrastructure, but transfer content is always encrypted end-to-end and never stored centrally.

## Product principles

1. **Three actions to success:** choose content, choose a device, confirm trust.
2. **Private by default:** inbound offers require explicit approval unless a narrowly scoped trusted-device policy says otherwise.
3. **Failure is a state, not data loss:** disconnect, sleep, interface changes, and process restarts lead to resume—not restart.
4. **Progress tells the truth:** separate “sent,” “verified,” and “committed to disk.”
5. **Fast paths never weaken safety:** compression, parallelism, deduplication, and memory mapping are capability-negotiated and bounded.
6. **No lock-in:** open protocol, MIT code, documented contracts, reproducible artifacts, and self-hostable optional services.
7. **Platform respectful:** common interaction model with native conventions for files, windows, notifications, permissions, and accessibility.

## Target outcome

Within 12 months of public alpha, LatticeSend should be a dependable daily tool for mixed-device households, creative teams, developers, schools, and privacy-conscious organizations, with audited protocol version 1 and stable desktop/Android releases.

## Positioning

- **Compared with AirDrop:** cross-platform and open, not tied to one vendor ecosystem.
- **Compared with LAN-only senders:** stronger resume, explicit trust, encrypted metadata, and transport failover.
- **Compared with cloud transfer links:** no content upload or storage dependency.
- **Compared with browser-only P2P:** native filesystem/background integration and very-large-file reliability.

## MVP value proposition

Discover a peer on the same LAN, verify a short authentication string or trusted identity, send files/folders via encrypted QUIC, pause/resume/retry safely, verify SHA-256, and review a privacy-preserving local history.

## Release guardrails

The project will not market “anonymous,” “untraceable,” “zero metadata,” or literal “unlimited” claims. Network peers, routers, relay operators, and operating systems may observe connection metadata. Documentation must explain those boundaries plainly.

## Name and license

“LatticeSend” is a provisional working name. Legal name, app-store identifiers, domains, and trademarks must be cleared before beta. Source code is MIT; third-party dependencies must pass automated license policy and attribution generation.

---

# 2. Product Requirements Document

**Product:** LatticeSend (provisional)  
**Baseline:** 22 July 2026  
**Owners:** Product / Architecture / Security / Design / QA  
**Status:** implementation-ready draft

## 2.1 Executive summary

LatticeSend is an open-source, cross-platform, peer-to-peer transfer application for Windows, macOS, Linux, and Android, designed for future iOS and web support. It transfers files, folders, clipboard content, and URLs without storing payloads in cloud infrastructure. Same-network operation is fully offline. Optional wide-area connections use self-hostable signaling and NAT traversal while maintaining application-level E2EE.

The MVP prioritizes dependable discovery, explicit authentication, secure streaming, resumability, truthful progress, platform integration, and accessibility. Advanced deduplication, Wi-Fi Direct, browser/iOS clients, and GPU compression follow only after protocol stability and measured user value.

## 2.2 Vision

Make secure cross-platform transfer as simple as selecting a nearby device, and as dependable as copying to a local disk, without requiring an account or surrendering content to a storage provider.

## 2.3 Goals

| ID | Goal | Target |
|---|---|---|
| G-01 | Fast local success | median time from app-ready to peer-visible ≤2 s on a healthy LAN |
| G-02 | Reliable large transfers | ≥99.5% successful or resumable sessions in supported test networks |
| G-03 | Privacy | zero payload persistence outside sender/receiver; zero telemetry by default |
| G-04 | Strong peer authentication | no silent trust-on-first-use; user-verifiable or previously trusted identity |
| G-05 | Cross-platform parity | core send/receive/pause/resume/history on four launch platforms |
| G-06 | Accessible usability | WCAG 2.2 AA; complete keyboard and screen-reader critical path |
| G-07 | Maintainable OSS | versioned protocol, clean architecture, reproducible signed releases, ≥90% core coverage |

## 2.4 Non-goals

- Cloud backup, asynchronous mailbox delivery, or server-side payload storage.
- Multi-user chat, collaboration workspaces, or content editing.
- Filesystem synchronization or conflict resolution like Syncthing.
- Security anonymity: direct peers and network operators can observe connection metadata.
- Bypassing OS permissions, enterprise policy, DRM, mobile sandboxing, or file locks.
- Promising literal infinite size or guaranteed line-rate on every device.
- Public Internet mode in MVP; WAN is an opt-in later milestone.
- Blockchain, proprietary accounts, advertising, behavioral analytics, or data brokerage.

## 2.5 User personas

### P1 — Mixed-device individual (“Rina”)
Uses Android, Windows, and a Linux laptop. Wants to move photos and documents without messaging herself. Values simple discovery and no account.

### P2 — Creative professional (“Marco”)
Moves 10–500 GB project folders between workstation and laptop. Needs resume, integrity proof, stable folder semantics, bandwidth controls, and clear disk-space estimates.

### P3 — Privacy-conscious administrator (“Alya”)
Deploys software in a school or lab. Requires offline operation, auditable cryptography, package signing, policy configuration, quiet discovery, exportable redacted logs, and self-hosted infrastructure.

### P4 — Accessibility-first user (“Jon”)
Uses keyboard navigation and a screen reader. Needs predictable focus, non-color progress/error states, adjustable text, and reduced motion.

### P5 — Developer/operator (“Chen”)
Uses CLI/diagnostics, transfers build artifacts, and investigates network behavior. Wants structured logs, protocol documentation, deterministic test tools, and API stability.

### P6 — Casual recipient (“Maya”)
Receives a few photos. Wants a clear sender identity, preview, destination choice, and one-tap accept without security jargon.

## 2.6 User stories

| ID | Story | Priority |
|---|---|---|
| US-001 | As a sender, I can discover peers on my LAN automatically so I do not type addresses. | P0 |
| US-002 | As a sender, I can connect by manual IP when multicast is blocked. | P0 |
| US-003 | As a user, I can pair by QR and compare a short authentication string. | P0 |
| US-004 | As a recipient, I see authenticated sender, item count, total bytes, and risk warnings before accepting. | P0 |
| US-005 | As a sender, I can drag files/folders and preserve relative folder structure. | P0 |
| US-006 | As either peer, I can pause, resume, cancel, and retry without corrupting committed files. | P0 |
| US-007 | As a large-file user, I can resume after app/network/device interruption. | P0 |
| US-008 | As a user, I receive SHA-256 verification and a clear result. | P0 |
| US-009 | As a user, I can send batches with aggregate and per-item progress. | P0 |
| US-010 | As a user, I can cap bandwidth and parallel streams. | P1 |
| US-011 | As a trusted-device owner, I can allow narrowly scoped auto-accept rules. | P1 |
| US-012 | As a user, I can share text, image, and URL clipboard payloads with confirmation. | P1 |
| US-013 | As a user, I can inspect, search, filter, and export local transfer history. | P1 |
| US-014 | As a user, I can preview supported incoming content safely before acceptance. | P1 |
| US-015 | As an administrator, I can disable discovery methods, WAN mode, clipboard, auto-accept, or history. | P1 |
| US-016 | As a user, I can switch theme/language and use assistive technology. | P0 |
| US-017 | As an operator, I can export a redacted diagnostic bundle. | P1 |
| US-018 | As a user, I can use Android background/foreground transfer within OS policy. | P0 |
| US-019 | As a future browser user, I can connect via QR/link over WebRTC without filesystem assumptions. | P2 |
| US-020 | As a future iOS user, I can use the same protocol and trust identity. | P2 |

## 2.7 Functional requirements

### Discovery and connection

- **FR-DIS-001 (P0):** Advertise and browse a minimal DNS-SD service over mDNS/Bonjour/Zeroconf on active private interfaces.
- **FR-DIS-002 (P0):** Provide rate-limited UDP multicast/broadcast fallback with randomized jitter; never expose device public key or human-readable file metadata in discovery.
- **FR-DIS-003 (P0):** Support IPv4 and IPv6, link-local scope IDs, multi-homed hosts, interface changes, and duplicate-record coalescing.
- **FR-DIS-004 (P0):** Manual host/IP and port connection, with clear TLS/identity verification.
- **FR-DIS-005 (P0):** QR invite containing protocol version, one-time invitation secret, expiry, endpoints, and identity fingerprint; no filename.
- **FR-DIS-006 (P1):** Android nearby/Wi-Fi Direct adapter behind a capability flag and explicit OS permissions.
- **FR-DIS-007 (P2):** Optional Bluetooth discovery only; payload remains on a higher-bandwidth authenticated transport.
- **FR-DIS-008 (P1):** Discovery privacy mode rotates ephemeral advertisement IDs and suppresses display name until authenticated.

### Pairing and trust

- **FR-TRU-001 (P0):** Generate an Ed25519 identity on first run and store its private key in platform secure storage.
- **FR-TRU-002 (P0):** Authenticate sessions with signed ephemeral X25519 exchange and transcript-bound keys.
- **FR-TRU-003 (P0):** New peers require QR secret confirmation or a user-compared short authentication string; a six-digit PIN is a confirmation aid, never the sole source of session entropy.
- **FR-TRU-004 (P0):** Persist trust only after explicit consent; show fingerprint and last-seen details; allow revoke/rename.
- **FR-TRU-005 (P0):** Detect identity-key change and hard-fail automatic trust until re-paired.

### Transfer lifecycle

- **FR-XFR-001 (P0):** Select or drag/drop files and folders, calculate a safe manifest, and preserve relative paths.
- **FR-XFR-002 (P0):** Represent sizes/offsets as unsigned 64-bit values; impose no application-level file-size cap.
- **FR-XFR-003 (P0):** Stream bounded chunks without loading a whole file into memory.
- **FR-XFR-004 (P0):** Pause, resume, cancel, retry, batch, and bounded parallel item/stream transfer.
- **FR-XFR-005 (P0):** Atomically checkpoint verified ranges; resume across reconnection and process restart when source identity still matches.
- **FR-XFR-006 (P0):** Compute SHA-256 for final file integrity. Optional Merkle/chunk digests support sparse resume and localized retry.
- **FR-XFR-007 (P0):** Write to a staging name and atomically commit only after size and digest verification.
- **FR-XFR-008 (P1):** Compress eligible content using negotiated Zstandard; skip pre-compressed/encrypted media and stop when gain is below threshold.
- **FR-XFR-009 (P2):** Deduplicate only after authentication and explicit opt-in, scoped to the receiving device; never advertise a global hash inventory.
- **FR-XFR-010 (P0):** Detect insufficient space before acceptance when possible and during streaming; never overwrite without policy/confirmation.
- **FR-XFR-011 (P0):** Symlinks are skipped by default and may be transferred as safe metadata only under an advanced policy; never follow links outside selected roots.
- **FR-XFR-012 (P0):** Sanitize absolute paths, traversal, reserved names, case collisions, Unicode normalization collisions, and device files.
- **FR-XFR-013 (P1):** Adaptive chunk size and parallelism respond to RTT, loss, throughput, CPU, battery, thermal state, and receiver backpressure.
- **FR-XFR-014 (P1):** Bandwidth limiter supports global and per-transfer caps.
- **FR-XFR-015 (P2):** GPU compression is experimental and disabled by default until it outperforms CPU without battery/security regressions.

### Network transport

- **FR-NET-001 (P0):** Prefer QUIC/TLS 1.3 with ALPN `latticesend/1` on LAN.
- **FR-NET-002 (P0):** Fall back to TLS 1.3 over TCP when UDP/QUIC is unavailable.
- **FR-NET-003 (P1/P2 web):** WebRTC DataChannel for browser interoperability and optional NAT traversal.
- **FR-NET-004 (P2):** Optional STUN/TURN/rendezvous service; relay content remains application-E2EE and is never persisted.
- **FR-NET-005 (P0):** Survive IP/interface changes by reconnecting and resuming; migration within QUIC is used where platform support is reliable.
- **FR-NET-006 (P0):** Capability negotiation must safely handle version mismatch and unknown fields.

### Clipboard, preview, actions

- **FR-CLP-001 (P1):** Send text, URLs, and images only after an explicit user action; no continuous clipboard monitoring by default.
- **FR-CLP-002 (P1):** Receiver chooses copy/open; URLs display normalized host and suspicious-scheme warning.
- **FR-PRV-001 (P1):** Sandboxed preview for image, text, PDF, and supported video; preview parser input is size-limited and treated as untrusted.
- **FR-ACT-001 (P1):** Open file/folder and copy path through OS-safe APIs.
- **FR-ACT-002 (P2):** “Delete source after transfer” is off by default, excludes folders initially, and requires verified completion plus a second confirmation.

### Settings, history, notifications

- **FR-SET-001 (P0):** Configure destination folder, theme, language, notification level, concurrency, and bandwidth.
- **FR-SET-002 (P1):** Auto-accept rules require a trusted device and explicit content type, size cap, destination, network class, and expiry; global unrestricted auto-accept is prohibited.
- **FR-HIS-001 (P1):** Local history stores outcome, peer alias/fingerprint suffix, item count, bytes, duration, transport, and timestamps; filenames are optional/redactable.
- **FR-HIS-002 (P1):** Search/filter/export history to CSV/JSON with a redaction preview.
- **FR-NOT-001 (P0):** Native incoming, complete, failed, and actionable background notifications, respecting OS quiet modes.
- **FR-LOG-001 (P1):** Structured diagnostic logs with levels, rotation, redaction, export, and developer mode; payloads, full paths, secrets, keys, and clipboard content are never logged.

## 2.8 Non-functional requirements

| ID | Requirement |
|---|---|
| NFR-REL-001 | A committed destination file is never observably partial; staging files are recoverable/cleanable. |
| NFR-REL-002 | Resume metadata is crash-safe and idempotent; duplicate frames cannot duplicate committed content. |
| NFR-SEC-001 | All post-handshake control, metadata, preview, clipboard, and file bytes are application-E2EE. |
| NFR-SEC-002 | Cryptographic operations use audited libraries and OS CSPRNG; no in-house primitive. |
| NFR-PER-001 | Idle memory ≤120 MB desktop and ≤90 MB Android target; active memory bounded by negotiated buffers, not file size. |
| NFR-PER-002 | Idle CPU <1% average on a reference desktop; background discovery uses bounded bursts. |
| NFR-MNT-001 | Domain/core has no Flutter, SQL, transport, or OS dependencies; adapters satisfy stable ports. |
| NFR-COM-001 | Protocol backward compatibility for at least the previous minor version; explicit incompatible major versions. |
| NFR-OBS-001 | Local diagnostics correlate by random transfer/session IDs while minimizing personal data. |
| NFR-PORT-001 | Core compiles on tier-1 launch targets with no required unsafe code. |
| NFR-I18N-001 | UI strings, plurals, dates, numbers, units, and bidirectional layout are localization-ready. |

## 2.9 Success metrics

Telemetry is off and absent by default. Project-wide metrics come from opt-in, aggregated diagnostics, issue templates, lab automation, and voluntary release surveys.

- First successful transfer completion rate ≥95% in usability cohort.
- Median same-LAN discovery ≤2 s; p95 ≤5 s on supported multicast networks.
- Transfer setup (device tap to first byte, trusted peer) p50 ≤500 ms, p95 ≤1.5 s.
- Payload throughput ≥85% of a comparable `iperf3` single-host baseline on 1 GbE for files ≥1 GiB; ≥70% on reference Wi-Fi 6.
- Resume sends ≤1 chunk-window of already verified content after an unclean disconnect.
- Crash-free transfer sessions ≥99.9% in opt-in cohort.
- Integrity mismatch resulting in a committed corrupt file: 0.
- Critical-path task success ≥95% with keyboard and representative screen readers.
- Core/domain statement coverage ≥90%, branch ≥85%; security parsers ≥95% branch plus fuzzing.
- Zero unresolved critical/high vulnerabilities at stable release.

## 2.10 Technical constraints

- Flutter 4 is not assumed until officially stable; use latest qualified Flutter stable (3.44.x at baseline) and Dart bundled with it.
- Rust stable 1.97.1 baseline, MSRV documented and changed intentionally.
- Android background execution, scoped storage, nearby permissions, and battery policy must be respected.
- Apple background/network/file sandbox restrictions shape future iOS behavior.
- Browsers cannot perform raw UDP, mDNS, arbitrary filesystem, or native QUIC; web uses WebRTC/WebTransport where available and explicit user-selected files.
- QUIC requires UDP and TLS 1.3; enterprise networks may require TCP/TLS fallback.
- True kernel zero-copy conflicts with userspace application encryption; use copy-minimizing paths and benchmark honestly.
- Some filesystems cannot atomically rename across volumes or preserve all metadata.
- No central server applies to LAN content transfer, not to optional WAN coordination.

## 2.11 Security requirements

1. Threat model maintained for every trust boundary and release.
2. TLS 1.3 only; no downgrade to plaintext or legacy TLS.
3. Ed25519 identity, ephemeral X25519, HKDF-SHA-256 transcript derivation, AES-256-GCM application payload; algorithm identifiers are negotiated from an allowlist.
4. Unique nonces and per-session/per-transfer subkeys; enforced rekey limits.
5. QR invitation secret has ≥128 bits, ≤5 minute expiry, one successful use, replay cache, and no sensitive metadata.
6. Certificate/public-key pin is bound to the signed handshake; identity change is blocking.
7. Rate limits for discovery, pairing, offers, failed PIN/SAS attempts, and expensive manifest/hash work.
8. Metadata and payload confidentiality after handshake; discovery emits minimal rotating data.
9. Secure key storage (Windows CNG/DPAPI, macOS Keychain/Secure Enclave where appropriate, Linux Secret Service with protected-file fallback warning, Android Keystore).
10. Path traversal, symlink, device-file, archive-bomb, parser, and disk-exhaustion defenses.
11. Signed updates/artifacts, SLSA provenance target, SBOM, dependency/license scanning, reproducible-build tracking.
12. Local API disabled by default or OS-ACL protected; no wildcard bind; per-install bearer/session token where needed.
13. Secrets zeroized where feasible; core dumps and logs exclude key material.
14. Independent crypto/protocol audit and penetration test before 1.0.
15. Security controls map to OWASP ASVS 5.0 and MASVS 2.1.

## 2.12 Performance targets

Reference profiles are versioned in the benchmark repository.

| Scenario | Target |
|---|---|
| Cold start to usable shell | p50 <700 ms desktop, <1.2 s Android reference |
| Warm start | p50 <350 ms |
| LAN discovery | p50 <2 s, p95 <5 s |
| Trusted handshake | p95 <750 ms on LAN |
| 1 GbE large-file throughput | ≥850 Mb/s where storage permits |
| Wi-Fi 6 large-file throughput | ≥70% of iperf baseline |
| Pause acknowledgement | <500 ms after in-flight bounded buffers drain |
| Resume negotiation | <2 s for 1 million chunks using compressed ranges/Merkle summary |
| Active memory | <32 MiB transfer buffers per active transfer by default; adaptive ceiling configurable |
| Idle battery | Android discovery duty cycle and wakelocks produce <1% battery/hour on reference device target |
| UI | 60 fps baseline; ≥95% frames within budget on reference devices |

## 2.13 Accessibility

- WCAG 2.2 AA target on all applicable UI; Material semantics are verified, not assumed.
- Logical focus order, visible focus, skip navigation, keyboard shortcuts, Escape/back behavior, and no keyboard traps.
- Screen-reader labels for device identity, trust, item counts, progress, speed, remaining time, and action consequences.
- Text scales to 200% without clipping or loss of function; reflow supports narrow windows.
- Status never depends only on color; contrast ≥4.5:1 normal text and ≥3:1 large/non-text.
- Minimum 44×44 logical-pixel targets (48 preferred); reduced motion and reduced transparency modes.
- Announce progress at bounded intervals to avoid assistive-technology spam.
- Captions/transcripts for any future instructional media.

## 2.14 Localization

Initial locales: English (`en`), Indonesian (`id`), Spanish (`es`), German (`de`), French (`fr`), Portuguese-Brazil (`pt-BR`), Japanese (`ja`), Simplified Chinese (`zh-Hans`), and Arabic (`ar`). English and Indonesian ship in alpha; others follow translation readiness.

Use ICU messages, locale-aware dates/numbers/file sizes, Unicode-safe truncation, RTL mirroring, grammatical plurals, and screenshots without embedded text. Protocol error codes are language-neutral; clients localize them. Device aliases remain user text and are isolated for bidirectional display.

## 2.15 Offline capability

LAN/hotspot/Ethernet transfers, discovery, manual IP, QR pairing, trust, history, previews, and diagnostics work without DNS or Internet. No startup, license, font, analytics, or configuration call may block the app. Optional WAN controls explain Internet dependency. Update checks are opt-in/configurable and never block transfers.

## 2.16 Edge cases

- Multiple interfaces, VPNs, virtual adapters, captive portals, AP client isolation, multicast disabled.
- IPv6 link-local addresses requiring scope identifiers; NAT64 and dual-stack preference.
- Duplicate names/aliases, identity rotation, cloned device database, clock skew, expired QR.
- Sender modifies, truncates, renames, or deletes source during transfer.
- Destination becomes full/read-only/unmounted; removable media is removed.
- Case-insensitive and normalization-insensitive path collisions; Windows reserved names and long paths.
- Empty files/folders, sparse files, hard links, symlinks, ACLs, xattrs, executable bits, alternate data streams.
- Android revokes permission, kills process, enters Doze, loses Wi-Fi, or changes hotspot role.
- Sleep/hibernate/reboot; router roam; DHCP address change; QUIC blocked; TCP proxy interception.
- Receiver app is older/newer; capability conflict; malicious frame lengths; unknown message types.
- Final checksum mismatch; duplicate/reordered chunks; resume bitmap corrupted.
- Two senders target the same filename; simultaneous cross-send; cancel races with completion.
- Preview decompression bomb or malformed codec; URL uses `file:`, `javascript:`, or lookalike host.
- History export on shared device; logs contain user-chosen aliases designed for log injection.
- Very large folders (millions of entries) and deep trees; manifest memory/UX limits.

## 2.17 Acceptance criteria

### MVP release acceptance

1. **Discovery:** two launch-platform devices on a normal IPv4 or IPv6 LAN see one another within p95 target in 95/100 automated runs; manual IP succeeds when multicast is disabled.
2. **Authentication:** unpaired peers cannot transfer before SAS/QR confirmation; MITM test causes transcript/fingerprint failure; changed trusted key blocks auto-accept.
3. **Files/folders:** a corpus covering empty, Unicode, long, nested, 0 B, 4 GiB+, and 100k-item transfers reproduces supported content and structure with matching SHA-256.
4. **Resume:** connection is killed at random 100 times; each run resumes and commits exact output without restarting already verified ranges beyond budget.
5. **Atomicity:** crash/power-loss simulation never exposes an incomplete file under the final name.
6. **Controls:** pause/cancel/retry are idempotent under races; user sees terminal state and cleanup options.
7. **Security:** no plaintext metadata/payload after handshake in captured traffic; parser fuzz targets meet budget; no unresolved high/critical audit findings.
8. **Paths:** traversal, symlink escape, absolute path, device name, and normalization collision corpus cannot write outside staging root.
9. **Platform:** Windows, macOS, Linux, and Android pass signed release smoke matrix; OS notifications and destination permissions work.
10. **Accessibility:** send and receive critical paths pass keyboard-only and representative screen-reader tests; automated accessibility checks have no serious findings.
11. **Performance:** reference throughput/startup/memory budgets meet targets or documented waiver approved before release.
12. **Privacy:** default install makes no analytics call; exported logs pass automated secret/path/clipboard redaction tests.

## 2.18 Risks

| Risk | Probability / impact | Mitigation / trigger |
|---|---|---|
| Cross-platform QUIC/FFI defects | M/H | thin typed FFI, stress matrix, soak tests, protocol simulator |
| Discovery blocked by networks/firewalls | H/M | manual IP/QR, UDP fallback, clear diagnostics, firewall guidance |
| Cryptographic design error | L/Critical | standard constructions, formal transcript spec, external audit, vectors |
| Resume metadata scales poorly | M/H | compressed ranges/Merkle checkpoints, million-file benchmarks |
| Flutter desktop/plugin instability | M/M | adapter isolation, qualify stable versions, native fallbacks |
| Mobile background restrictions | H/H | foreground service, OS-compliant UX, checkpoint/resume rather than promises |
| Scope expansion delays MVP | H/H | P0 gate, feature flags, move WAN/GPU/dedupe to later milestones |
| “No server” conflicts with WAN/browser | H/M | precise product modes and self-hostable optional coordination |
| Compression side channel or low value | L/H | separate untrusted classes, no secret co-compression, heuristic skip |
| Malicious filenames/files | H/H | strict path policy, sandboxed preview, no auto-open |
| Supply-chain compromise | M/Critical | pinning, SBOM, signed provenance, two-party release, reproducibility |
| Trademark/package collision | M/M | legal/name clearance before beta; provisional identifiers |
| Maintainer burnout | M/H | modular ownership, funded audit/maintenance, triage automation |

## 2.19 Future roadmap

- **0.1 Foundation:** protocol simulator, identity, discovery, QUIC file vertical slice.
- **0.2 Alpha:** folders, resume, history, notifications, signed nightly desktop/Android.
- **0.5 Beta:** TCP fallback, QR trust, accessibility/localization, policy deployment, audit remediation.
- **1.0 Stable:** four launch platforms, audited protocol v1, reproducible signed releases.
- **1.1:** clipboard, previews, favorite/trusted-device rules, richer diagnostics.
- **1.5:** opt-in WAN rendezvous/STUN/TURN and relay-only privacy mode.
- **2.0:** browser client via WebRTC/WebTransport where viable; protocol gateway, not weakened crypto.
- **2.x:** iOS client, Wi-Fi Direct maturity, plugin SDK, optional enterprise fleet policy.
- **Research:** content-scoped dedupe, post-quantum hybrid handshake migration, measured GPU compression.

## 2.20 Dependencies and launch gates

- Product name and application identifiers cleared.
- Protocol/crypto ADRs approved and test vectors published.
- Platform signing/notarization accounts and protected release environment ready.
- External security audit complete with critical/high remediation.
- Privacy notice accurately describes optional connection metadata.
- Store policy, export-control, third-party license, and accessibility reviews complete.

---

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

---

# 4. Architecture

## 4.1 Architectural style

LatticeSend combines **hexagonal architecture** at system boundaries, **DDD** for identity/discovery/transfer domains, **clean dependency direction**, **feature-first MVVM** in Flutter, repository abstractions for persistence, and CQRS only where read models (history/statistics) materially differ from write behavior. It does not apply patterns mechanically.

### Quality attribute priorities

1. Integrity and authenticated privacy
2. Resumability and crash consistency
3. Interoperability and compatibility
4. Performance and bounded resources
5. Accessibility and usability
6. Evolvability and contributor experience

## 4.2 System context

```mermaid
C4Context
  title LatticeSend system context
  Person(sender, "Sender", "Selects files/folders or clipboard content")
  Person(receiver, "Receiver", "Authenticates sender and accepts content")
  System(ls1, "LatticeSend device A", "Discovers, encrypts, streams, and records locally")
  System(ls2, "LatticeSend device B", "Authenticates, receives, verifies, and commits locally")
  System_Ext(os1, "Operating system services", "Filesystem, key store, notifications, networking")
  System_Ext(coord, "Optional self-hosted coordination", "Rendezvous/STUN/TURN; no plaintext or stored payload")
  Rel(sender, ls1, "Uses")
  Rel(receiver, ls2, "Uses")
  Rel(ls1, ls2, "E2EE P2P transfer", "QUIC/WebRTC/TLS-TCP")
  Rel(ls1, os1, "Uses local capabilities")
  Rel(ls2, os1, "Uses local capabilities")
  Rel(ls1, coord, "Opt-in WAN metadata/ciphertext")
  Rel(ls2, coord, "Opt-in WAN metadata/ciphertext")
```

## 4.3 Container diagram

```mermaid
flowchart TB
  subgraph Device[One native device]
    UI[Flutter client\nMaterial 3 / MVVM]
    BIND[Generated FRB bindings\nDTO + event stream]
    APP[Rust application layer\nuse cases / orchestration]
    DOMAIN[Domain core\nentities · policies · state machines]
    NET[Networking adapters\nQUIC · WebRTC · TCP/TLS]
    DISC[Discovery adapters\nmDNS · UDP · QR · manual]
    STORE[Persistence adapters\nSQLx · SQLite]
    PLAT[Platform adapters\nfilesystem · key store · notifications]
    IPC[Optional daemon IPC\ngRPC over UDS/named pipe]
    UI --> BIND --> APP --> DOMAIN
    APP --> NET
    APP --> DISC
    APP --> STORE
    APP --> PLAT
    UI -. desktop background .-> IPC --> APP
  end
  NET <--> PEER[Peer device]
  NET -. optional WAN .-> COORD[Rendezvous/STUN/TURN]
```

## 4.4 Rust component diagram

```mermaid
flowchart LR
  FACADE[core_facade]
  ID[identity]
  TRUST[trust]
  XFER[transfer]
  MAN[manifest]
  SCHED[scheduler]
  PROTO[protocol]
  CRYPTO[crypto]
  DISC[discovery]
  TRANS[transport]
  DB[persistence_sqlite]
  FS[platform_fs]
  OS[platform_services]

  FACADE --> ID
  FACADE --> TRUST
  FACADE --> XFER
  XFER --> MAN
  XFER --> SCHED
  XFER --> PROTO
  XFER --> CRYPTO
  XFER -. ports .-> TRANS
  FACADE -. ports .-> DISC
  FACADE -. repositories .-> DB
  MAN -. ports .-> FS
  ID -. ports .-> OS
  TRUST -. repositories .-> DB
  PROTO --> CRYPTO
```

## 4.5 Flutter component diagram

```mermaid
flowchart TB
  ROUTER[GoRouter shell]
  HOME[Home / Discover]
  COMPOSE[Transfer composer]
  DETAIL[Transfer detail]
  HISTORY[History]
  SETTINGS[Settings / Logs / About]
  PAIR[Pairing]
  DESIGN[Shared design system]
  VM[Riverpod Notifiers / ViewModels]
  REPO[UI repositories]
  FFI[Generated core client]

  ROUTER --> HOME & COMPOSE & DETAIL & HISTORY & SETTINGS & PAIR
  HOME & COMPOSE & DETAIL & HISTORY & SETTINGS & PAIR --> DESIGN
  HOME & COMPOSE & DETAIL & HISTORY & SETTINGS & PAIR --> VM
  VM --> REPO --> FFI
```

## 4.6 Deployment diagrams

### Native LAN

```mermaid
flowchart LR
  subgraph A[Windows/macOS/Linux/Android A]
    AUI[Flutter UI]
    AC[Rust core]
    ADB[(SQLite)]
    AK[OS key store]
    AUI <--> AC
    AC --> ADB & AK
  end
  subgraph LAN[Private LAN / hotspot / Ethernet]
    MDNS[mDNS + UDP presence]
    PIPE[QUIC/TLS 1.3\napp E2EE streams]
  end
  subgraph B[Device B]
    BC[Rust core]
    BUI[Flutter UI]
    BDB[(SQLite)]
    BK[OS key store]
    BC <--> BUI
    BC --> BDB & BK
  end
  AC <--> MDNS <--> BC
  AC <--> PIPE <--> BC
```

### Optional WAN/browser

```mermaid
flowchart LR
  NATIVE[Native LatticeSend\nRust core]
  SIGNAL[Rendezvous/signaling\nshort-lived metadata]
  STUN[STUN]
  TURN[TURN / relay\nciphertext only]
  WEB[Future browser client\nWebRTC + Web Crypto]
  NATIVE <-->|WSS authenticated invite| SIGNAL
  WEB <-->|WSS authenticated invite| SIGNAL
  NATIVE --> STUN
  WEB --> STUN
  NATIVE <-->|preferred direct WebRTC| WEB
  NATIVE -. fallback app-E2EE .-> TURN -.-> WEB
```

## 4.7 Device discovery flow

```mermaid
sequenceDiagram
  participant A as Device A
  participant LAN as LAN multicast/broadcast
  participant B as Device B
  participant UI as User
  A->>LAN: DNS-SD presence (rotating adv ID, port, capability summary)
  B->>LAN: Browse/query
  LAN-->>B: Presence record
  B->>A: QUIC ClientHello (ALPN latticesend/1)
  A-->>B: QUIC TLS response
  B->>A: ClientHello protocol frame + ephemeral key + nonce
  A-->>B: ServerHello + ephemeral key + signed transcript
  B->>UI: Show alias + SAS / trust state
  UI-->>B: Confirm or reject
  B->>A: Finished / pairing proof
  Note over A,B: Discovery identity is not trusted until handshake completes
```

## 4.8 New-device QR pairing

```mermaid
sequenceDiagram
  participant A as Inviting device
  participant U as User/camera
  participant B as Joining device
  A->>A: Create 256-bit one-time secret, expiry, replay nonce
  A-->>U: QR(invite version, endpoints, identity fingerprint, secret)
  U->>B: Scan QR
  B->>A: Connect + encrypted ClientHello with invite proof
  A->>B: Signed ephemeral X25519 transcript
  B->>A: Signed ephemeral X25519 transcript
  A->>A: Verify one-time secret, signature, expiry, replay cache
  B->>B: Verify expected identity fingerprint
  A-->>U: Show matching SAS and peer alias
  B-->>U: Show matching SAS and peer alias
  U->>A: Confirm
  U->>B: Confirm
  A->>B: TrustGranted(scope, policy revision)
  Note over A,B: Invitation is consumed after one successful handshake
```

## 4.9 Transfer sequence

```mermaid
sequenceDiagram
  autonumber
  participant SUI as Sender UI
  participant SC as Sender Core
  participant RC as Receiver Core
  participant RUI as Receiver UI
  participant FS as Receiver Filesystem
  SUI->>SC: createOffer(selection, peer, options)
  SC->>SC: Scan + canonical manifest digest
  SC->>RC: Encrypted Offer(summary, manifest digest)
  RC->>RUI: Incoming request
  RUI->>RC: Accept(destination, collision policy)
  RC->>SC: Accept + receiver limits
  SC->>RC: Manifest pages
  RC->>RC: Validate paths + capacity + resume ledger
  RC->>SC: NeedRanges(items, ranges)
  loop Bounded parallel data streams
    SC->>RC: Chunk(item, offset, len, ciphertext, tag)
    RC->>FS: Write staging at offset
    FS-->>RC: persisted/checkpointable
    RC-->>SC: Ack verified range / credit
  end
  RC->>FS: Full SHA-256 + fsync + atomic commit
  FS-->>RC: committed
  RC-->>SC: CompletionReceipt(verified digest)
  SC-->>SUI: Completed
  RC-->>RUI: Completed + actions
```

## 4.10 Pause, disconnect, resume

```mermaid
sequenceDiagram
  participant U as User/Network
  participant S as Sender
  participant R as Receiver
  participant DB as Receiver SQLite
  U->>S: Pause or connection lost
  S->>R: Pause request (if link exists)
  R->>DB: Coalesce + persist verified ranges and state
  R-->>S: PauseAck(last durable checkpoint)
  Note over S,R: No new chunks scheduled; bounded in-flight chunks drain/discard safely
  U->>S: Resume/reconnect
  S->>R: Authenticate new session + ResumeRequest(transfer ID, manifest digest)
  R->>DB: Load peer-bound transfer and verified ranges
  R-->>S: ResumePlan(missing ranges, current policy)
  S->>R: Send only missing chunks
```

## 4.11 Transfer state machine

```mermaid
stateDiagram-v2
  [*] --> Idle
  Idle --> Searching: discovery/start
  Searching --> Connecting: peer selected/found
  Connecting --> Authenticating: transport established
  Authenticating --> Preparing: trust accepted
  Authenticating --> Failed: auth/version/policy failure
  Preparing --> Transferring: offer accepted + plan ready
  Preparing --> Cancelled: reject/cancel
  Transferring --> Paused: user/policy/backpressure
  Paused --> Transferring: resume link healthy
  Transferring --> Retrying: recoverable network/integrity error
  Retrying --> Connecting: retry timer
  Retrying --> Failed: budget exhausted
  Connecting --> Retrying: recoverable failure
  Transferring --> Completed: all items verified + committed
  Transferring --> Failed: terminal I/O/security error
  Transferring --> Cancelled: cancel acknowledged
  Paused --> Cancelled: cancel
  Failed --> Retrying: user retry + retryable
  Completed --> Idle: dismiss/archive
  Failed --> Idle: dismiss
  Cancelled --> Idle: cleanup/dismiss
```

### State invariants

- `Completed` requires all accepted items verified and committed or an explicit documented partial-success terminal variant.
- `Cancelled`, `Completed`, and terminal `Failed` are idempotent.
- `Retrying` never suppresses authentication or checksum failures; integrity retry has a strict count and security logging.
- UI derives controls from allowed transitions supplied by core, not duplicated logic.

## 4.12 Trust boundaries

```mermaid
flowchart TB
  subgraph TrustedUI[Local user boundary]
    UI[Flutter UI]
  end
  subgraph CoreBoundary[Process / device trusted computing base]
    CORE[Rust core]
    KEY[OS key store]
    DB[(Encrypted sensitive DB fields)]
  end
  subgraph UntrustedLocal[Untrusted inputs]
    FS[Filesystem names/content]
    DISC[LAN discovery packets]
    CLIP[Clipboard]
  end
  subgraph UntrustedNetwork[Network boundary]
    PEER[Peer]
    RELAY[Optional relay]
  end
  UI --> CORE
  CORE <--> KEY & DB
  FS & DISC & CLIP --> CORE
  PEER & RELAY <--> CORE
```

Every arrow from an untrusted boundary is parsed with explicit length/count/depth limits before allocation or side effects.

## 4.13 Key architecture decisions

| ADR | Decision | Rationale |
|---|---|---|
| ADR-001 | Rust shared native core | Bounded memory, safe concurrency, reusable protocol implementation |
| ADR-002 | Flutter latest qualified stable, not hypothetical 4.0 | Production stability and verifiable toolchain |
| ADR-003 | Custom narrow peer protocol over QUIC; libp2p optional | Smaller attack surface and exact transfer/resume semantics |
| ADR-004 | TLS 1.3 plus app-layer E2EE | Secure transport and ciphertext remains protected through optional relays |
| ADR-005 | SQLite range checkpoints | Crash-safe resume without per-chunk row explosion |
| ADR-006 | Embedded core first, daemon boundary ready | Reduce MVP lifecycle complexity while preserving background evolution |
| ADR-007 | No global dedupe in MVP | Privacy oracle and complexity outweigh initial benefit |
| ADR-008 | Discovery privacy aliases | Reduce passive tracking on shared LANs |

## 4.14 CQRS and event model

Transfer commands execute through one authoritative aggregate per transfer. Domain events (`OfferCreated`, `PeerAuthenticated`, `ChunkRangeVerified`, `TransferPaused`, `ItemCommitted`, `TransferCompleted`) update persistence and UI. High-frequency byte progress is coalesced and not durably event-sourced. History/statistics are read projections; the database is not a full immutable event store.

## 4.15 Scalability

Device-to-device throughput scales horizontally because payload does not traverse a project server. A single client bounds concurrent peers/transfers by resources. Optional coordination is stateless where possible, sharded by invitation/rendezvous key, rate-limited, and independently deployable. TURN capacity is bandwidth-bound; operators publish quotas and relay-only mode impact. Protocol manifests are paged so millions of entries do not require a whole-tree allocation.

---

# 5. Folder Structure

## 5.1 Proposed monorepo

```text
latticesend/
├── apps/
│   ├── client/                    # Flutter app: desktop + Android, future iOS/web shell
│   │   ├── lib/
│   │   │   ├── app/              # bootstrap, router, theme, localization
│   │   │   ├── core/             # UI-only common abstractions and generated DTO wrappers
│   │   │   ├── features/
│   │   │   │   ├── discovery/
│   │   │   │   ├── pairing/
│   │   │   │   ├── transfer_compose/
│   │   │   │   ├── transfer_detail/
│   │   │   │   ├── history/
│   │   │   │   ├── settings/
│   │   │   │   ├── logs/
│   │   │   │   └── about/
│   │   │   ├── l10n/
│   │   │   └── main.dart
│   │   ├── test/                 # unit/widget/accessibility
│   │   ├── integration_test/
│   │   ├── android/ ios/ macos/ windows/ linux/ web/
│   │   └── pubspec.yaml
│   ├── daemon/                   # optional desktop background service wrapper
│   └── cli/                      # Rust CLI/debug/automation client
├── crates/
│   ├── domain/                   # pure entities, value objects, state machines, ports
│   ├── application/              # use cases and orchestration
│   ├── facade/                   # stable FFI-facing API, DTO mapping
│   ├── identity/                 # identity/trust use cases
│   ├── crypto/                   # approved constructions and key schedule wrappers
│   ├── protocol/                 # frame codec, negotiation, transcript, limits
│   ├── discovery/                # aggregator and provider traits
│   ├── discovery-mdns/
│   ├── discovery-udp/
│   ├── discovery-android/
│   ├── transport/                # transport-agnostic session traits
│   ├── transport-quic/
│   ├── transport-tcp/
│   ├── transport-webrtc/
│   ├── manifest/                 # path policy, scan, page, source identity
│   ├── transfer/                 # scheduler, resume, verification, commit coordinator
│   ├── persistence-sqlite/
│   ├── platform/                 # abstract OS capabilities
│   ├── platform-windows/
│   ├── platform-macos/
│   ├── platform-linux/
│   ├── platform-android/
│   ├── local-api/                # gRPC/Axum adapters
│   ├── diagnostics/
│   └── test-support/
├── packages/
│   ├── design_system/            # Flutter tokens/components
│   ├── latticesend_client/       # generated local API Dart package
│   └── protocol_conformance/     # fixtures and language-neutral vectors
├── services/                     # optional; never needed for LAN
│   ├── rendezvous/               # Go or Rust stateless invitation rendezvous
│   └── relay-config/             # TURN deployment/config, no custom payload storage
├── proto/latticesend/v1/         # peer/local contracts by audience
├── api/openapi.yaml              # opt-in loopback diagnostics API
├── database/migrations/
├── docs/
│   ├── adr/
│   ├── threat-model/
│   ├── protocol/
│   ├── operations/
│   └── *.md
├── ui/
│   ├── wireframes.html
│   └── design-tokens.json
├── tests/
│   ├── interoperability/
│   ├── network-chaos/
│   ├── security-corpus/
│   ├── performance/
│   └── e2e/
├── fuzz/                         # cargo-fuzz targets and corpora
├── benchmarks/                   # criterion + transfer harness
├── infra/                        # compose, Helm/Terraform later, TURN config
├── scripts/                      # hermetic bootstrap/codegen/release helpers
├── .github/workflows/
├── Cargo.toml
├── rust-toolchain.toml
├── melos.yaml
├── justfile
├── deny.toml
├── LICENSE
└── README.md
```

## 5.2 Flutter feature structure

```text
features/transfer_detail/
├── application/
│   ├── transfer_detail_controller.dart
│   └── transfer_detail_state.dart
├── domain/                       # UI concepts only; Rust remains source of protocol truth
│   └── transfer_action.dart
├── data/
│   └── transfer_repository.dart
├── presentation/
│   ├── transfer_detail_page.dart
│   ├── widgets/
│   └── semantics/
└── test/
```

Rules:

- Pages render immutable state and send intents to controllers.
- Controllers call repositories; repositories call generated core facade.
- Cross-feature imports use public barrels or shared packages, never another feature’s internals.
- All visible strings use localization keys.
- Design tokens and shared components live in `packages/design_system`.
- Platform channels exist only in platform adapters, not feature widgets.

## 5.3 Rust crate dependency rule

```mermaid
flowchart LR
  ADAPTERS[transport/discovery/sqlite/platform/local-api] --> APP[application]
  FACADE[facade/FFI] --> APP
  APP --> DOMAIN[domain]
  PROTOCOL[protocol] --> DOMAIN
  CRYPTO[crypto] --> DOMAIN
  TEST[test-support] -. dev only .-> DOMAIN & APP & ADAPTERS
```

`domain` depends only on small utility crates with `no_std` compatibility where reasonable. `application` owns transactions/use cases. Adapters do not call one another directly; orchestration belongs to `application`.

## 5.4 Naming and visibility

- Rust crates: `latticesend-*`; modules and protobuf packages use `latticesend.v1`.
- Dart packages: `latticesend_*`; application ID remains provisional until legal gate.
- Types are private by default. Public APIs carry rustdoc/dartdoc and stability annotation.
- Generated files are segregated and never hand-edited.
- File names use lowercase snake case except platform conventions.

## 5.5 Repository policies

- `Cargo.lock` and Flutter lockfiles are committed.
- No large binary fixtures in Git; deterministic fixture generators or Git LFS under policy.
- No secrets or production TURN credentials; `.env.example` contains non-secret names only.
- Protocol golden fixtures are immutable per release and checksum-listed.
- Database migrations are append-only after release; rollback is application-level backup/restore, not destructive down migrations.
- Build outputs, package caches, signing material, and local databases are ignored.

## 5.6 Ownership

- `crates/crypto`, handshake/protocol, updater, and `.github/release*`: Security + protocol CODEOWNERS.
- `database/migrations`: persistence owner + security for sensitive schema.
- `packages/design_system`: design system + accessibility owner.
- `services`: DevOps/service owner; LAN app cannot acquire a hard dependency on these.
- `proto`: owning domain + compatibility reviewer.

---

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

---

# 7. API Specification

## 7.1 API surfaces

| Surface | Audience | Transport | Stability |
|---|---|---|---|
| Flutter/Rust facade | first-party client | in-process typed FFI | SemVer, generated |
| Local gRPC | desktop UI/CLI ↔ optional daemon | UDS/named pipe; authenticated loopback fallback | versioned `latticesend.v1` |
| Local REST | diagnostics/automation, opt-in | `127.0.0.1` only, TLS optional on loopback, bearer token | OpenAPI 3.1 |
| Peer control protocol | other LatticeSend devices | encrypted frames over QUIC/TCP/WebRTC | protocol major/minor |
| Event stream | UI/CLI | gRPC stream or REST SSE | resumable cursor, bounded |

The local REST/gRPC APIs are **not** LAN services and MUST NOT bind to `0.0.0.0` or `::` by default. Peer protocol is not REST or gRPC because it needs narrow frames, browser adapters, and explicit stream scheduling.

## 7.2 Authentication and authorization

### In-process FFI

The process boundary is trusted; no key material is exposed. UI actions are still checked against core policy and current state.

### Local daemon

1. Prefer Unix domain sockets with `0600`/peer credentials and Windows named pipes with owner-only DACL.
2. Loopback TCP fallback requires an install-scoped 256-bit bearer token stored in secure storage, rotated on reinstall/revoke.
3. Reject non-loopback, proxy headers, unexpected Host/Origin, and browser cross-origin requests. CORS is disabled.
4. Developer mode grants no new destructive capability; it only enables diagnostics explicitly.

### Peer

Authenticated by the protocol handshake and transfer capability tokens scoped to peer/session/transfer/action/expiry. See Protocol and Security designs.

## 7.3 Conventions

- JSON property names: `lowerCamelCase`; protobuf: `snake_case` fields.
- IDs: opaque strings; transfer IDs serialize as UUID format but clients MUST NOT derive meaning.
- Time: RFC 3339 UTC in REST, Unix milliseconds in protobuf where efficient.
- Byte counts: JSON decimal strings where values might exceed JavaScript’s safe integer; protobuf `uint64`.
- Pagination: opaque `pageToken`, stable snapshot order, maximum page size 200.
- Idempotency: mutating REST commands accept `Idempotency-Key`; gRPC carries `request_id`.
- Optimistic updates: settings use revision/`If-Match`.
- Unknown enum values map to `UNKNOWN`, never panic.

## 7.4 Stable error envelope

```json
{
  "error": {
    "code": "storage.disk_full",
    "messageKey": "errors.storage.diskFull",
    "params": {"requiredBytes": "1048576"},
    "retry": {"kind": "manual"},
    "correlationId": "01J...",
    "actions": ["chooseDestination", "freeSpace"]
  }
}
```

HTTP mapping: validation 400, authentication 401, policy/permission 403, not found 404, state conflict 409, too large 413, rate limit 429, transient unavailable 503. Security details and filesystem paths never appear in client-facing messages.

## 7.5 REST resource summary

The machine-readable contract is [`../api/openapi.yaml`](api/openapi.yaml).

| Method/path | Purpose |
|---|---|
| `GET /v1/health` | readiness/version without sensitive data |
| `GET /v1/snapshot` | initial app state and effective capabilities |
| `GET /v1/devices` | observed/recent/trusted devices |
| `GET /v1/devices/{id}` | device and trust summary |
| `POST /v1/discovery:start` / `:stop` | lifecycle |
| `POST /v1/connections:probe` | manual host/QR endpoint probe |
| `POST /v1/pairing/invitations` | create expiring one-time QR payload |
| `POST /v1/pairing/invitations:consume` | consume scanned invite |
| `POST /v1/pairing/{id}:confirm` | confirm/reject SAS |
| `POST /v1/devices/{id}:trust` / `:revoke` | trust lifecycle |
| `POST /v1/transfers` | create outgoing offer |
| `GET /v1/transfers` / `{id}` | list/detail |
| `POST /v1/transfers/{id}:accept|reject|pause|resume|cancel|retry` | idempotent commands |
| `GET /v1/history` / `POST /v1/history:export` | local records/export |
| `GET /v1/settings` / `PATCH /v1/settings` | effective/editable settings |
| `GET /v1/events` | SSE stream with `Last-Event-ID` |
| `POST /v1/diagnostics:export` | redacted bundle |

File selections are represented by opaque handles minted by a trusted native picker, not arbitrary paths submitted by a remote local API client. A CLI may request path access only when local policy explicitly allows it.

## 7.6 gRPC services

Defined in [`../proto/latticesend/v1/daemon.proto`](proto/latticesend/v1/daemon.proto):

- `AppService`: initialize, snapshot, health, shutdown.
- `DiscoveryService`: start, stop, list, watch observations.
- `PairingService`: create/consume/confirm/revoke trust.
- `TransferService`: create/respond/action/get/list.
- `SettingsService`: get/update with expected revision.
- `HistoryService`: query/export/delete.
- `EventService`: server-stream events from cursor.
- `DiagnosticsService`: create redacted export.

All commands return the authoritative entity snapshot and accepted/rejected outcome. Streaming delivery is at-least-once; consumers deduplicate by monotonically increasing local event cursor.

## 7.7 Internal application commands

```text
StartDiscovery(reason)
StopDiscovery(reason)
ProbeEndpoint(endpoint, expectedFingerprint?)
CreatePairingInvitation(ttl)
ConsumePairingInvitation(envelope)
ConfirmPairing(pairingId, decision)
CreateTransferOffer(selectionHandles, peerId, options)
RespondToOffer(transferId, decision, destinationHandle?, collisionPolicy)
PauseTransfer / ResumeTransfer / CancelTransfer / RetryTransfer
UpdateSettings(patch, expectedRevision)
RevokeTrust(deviceId)
ExportHistory(query, format, redaction)
ExportDiagnostics(options)
```

Commands are serialized per aggregate and idempotent by `(caller, request_id)`. Queries never mutate discovery/transfer lifecycle implicitly.

## 7.8 Event taxonomy

Envelope:

```text
Event {
  cursor, event_id, occurred_at, aggregate_type, aggregate_id,
  kind, schema_version, safe_payload, coalesced
}
```

Key events:

- `AppReady`, `PermissionRequired`, `NetworkInterfacesChanged`
- `DiscoveryStarted`, `DeviceObserved`, `DeviceExpired`, `DiscoveryStopped`
- `PairingInviteCreated`, `PairingSasReady`, `TrustGranted`, `TrustRevoked`, `IdentityChanged`
- `IncomingOffer`, `OfferAccepted`, `OfferRejected`
- `TransferStateChanged`, `TransferProgress` (coalesced ≤10 Hz foreground, ≤1 Hz background)
- `ItemStateChanged`, `IntegrityRetry`, `TransferCompleted`, `TransferFailed`, `TransferCancelled`
- `SettingsChanged`, `HistoryPruned`, `DiagnosticExportReady`

An event payload includes no key, QR secret, clipboard text, full path, full filename in logs, or raw network packet.

## 7.9 Protocol APIs

Peer protobuf messages are defined in [`../proto/latticesend/v1/peer.proto`](proto/latticesend/v1/peer.proto). Logical methods:

- `ClientHello ↔ ServerHello ↔ HandshakeFinished`
- `Capabilities`
- `Offer ↔ OfferDecision`
- `ManifestStart/Page/End ↔ ManifestResult`
- `ResumeRequest ↔ ResumePlan`
- `ChunkHeader + encrypted payload ↔ RangeAck/Credit`
- `Pause/Resume/Cancel ↔ CommandAck`
- `ItemResult`
- `TransferReceipt`
- `Ping/Pong`
- `ProtocolError`

Control messages carry sequence numbers and are replay-checked within session. All post-handshake messages are encrypted and their type/sequence/transfer ID are authenticated as AAD.

## 7.10 Rate and resource limits

Default hard/soft limits are negotiated to the lower value and transcript-bound:

| Limit | Default / hard ceiling |
|---|---|
| Control frame | 1 MiB / 4 MiB |
| Offer items summary | 10,000 / manifest paging required above |
| Manifest page | 1,000 entries and 1 MiB |
| Path UTF-8 bytes | 1,024 / 4,096 hard |
| Tree depth | 128 / 256 hard |
| Active transfer peers | 4 / 16 hard |
| Data streams per transfer | 4 / 32 hard |
| Chunk plaintext | 256 KiB adaptive / 4 MiB hard |
| Pair attempts | 5 per 10 min per source + global cap |
| Incoming offers | 20 per minute per peer; UI coalesces/blocks abuse |
| Event queue | 10,000 durable/coalesced cursor entries; resnapshot on overflow |

## 7.11 API versioning/deprecation

Local APIs use URI/protobuf package major (`v1`). Additive fields and methods require minor release notes. Removed/semantic-breaking behavior requires `v2` and parallel migration period. Peer capability IDs are never reused. Deprecations include replacement, first-deprecated version, and earliest removal version. The compatibility CI runs current ↔ previous stable and rejects contract-breaking diffs.

---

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

---

# 9. UI Design

## 9.1 Experience goals

- A first transfer is understandable without onboarding.
- Device identity/trust is visible at the decision point, not hidden in settings.
- Progress distinguishes sent/received, verified, and safely saved.
- Error recovery is action-oriented and preserves work.
- Desktop feels at home with mouse/keyboard and drag/drop; Android feels touch-native.
- Privacy is calm and explicit, not fear-based.

Open the self-contained [high-fidelity screen gallery](ui/wireframes.html). It includes every requested screen and responsive states with no network assets.

## 9.2 Information architecture

```mermaid
flowchart TB
  SPLASH[Splash / startup checks] --> HOME[Home / Discover]
  HOME --> COMPOSE[Send / transfer composer]
  HOME --> PAIR[Pair device]
  HOME --> INCOMING[Incoming request]
  HOME --> DETAIL[Transfer progress/detail]
  DETAIL --> COMPLETE[Completed]
  DETAIL --> ERROR[Error / recovery]
  HOME --> HISTORY[History]
  HOME --> SETTINGS[Settings]
  SETTINGS --> TRUST[Trusted devices]
  SETTINGS --> LOGS[Logs & diagnostics]
  SETTINGS --> ABOUT[About / licenses]
```

Desktop primary navigation: Home, History, Settings, with Logs/About nested. Mobile bottom navigation: Home, History, Settings. Pair and Send are task actions, not permanent nav destinations.

## 9.3 Primary flow: send

1. Home shows online devices and a large drag/drop/select surface.
2. User adds files/folders; composer shows safe summary, size, collision/compression options.
3. User selects an authenticated device; unknown device opens pairing verification.
4. Preparing shows manifest/hash work separately from network transfer and can be canceled.
5. Progress card shows overall percent, current items, speed, verified/saved status, pause/cancel.
6. Completed page confirms integrity and destination actions.

Target: trusted-device send in ≤3 user actions after selection; unknown peer adds one clear verification step.

## 9.4 Primary flow: receive

Incoming sheet/modal includes:

- authenticated alias and platform;
- trusted/new/key-changed status with fingerprint suffix;
- content class, item count, total logical bytes;
- optional safe preview after metadata acceptance policy;
- destination and free-space status;
- `Reject` and `Accept` with non-destructive default;
- auto-accept controls only via a separate scoped-policy flow.

Never auto-open received content. New/key-changed peers cannot use auto-accept.

## 9.5 Screen specifications

### Splash

Logo, product name, concise private-transfer line, indeterminate progress with text such as “Starting secure transfer engine.” If startup takes >3 s, show the current stage and “Open diagnostics.” No fake percentage.

### Home / Discover

Responsive device cards grouped Online, Trusted, and Recent. Each card has avatar, alias, platform, connection/trust status, and Send action. Discovery status, manual connect, pair QR, and permission/firewall banner are visible. Drag/drop zone is the main desktop affordance; mobile uses “Choose files” and “Choose folder.”

### Transfer composer

Selected-item list, aggregate size/count, remove controls, destination peer, compression (`Automatic`), bandwidth, and send button. Selection does not expose full paths unnecessarily. Extremely large manifests show incremental scanning and allow review.

### History

Search, filters (direction/status/device/date), summary statistics, paginated records, export, and local-retention notice. Filenames are hidden when privacy mode is enabled. Destructive clear actions explain that destination files are unaffected.

### Settings

Sections: General, Transfer, Privacy & trust, Network, Notifications, Appearance, Language, Accessibility, Storage/history, Advanced/developer. Managed settings show lock/reason. Dangerous options use progressive disclosure, not red text alone.

### Pair device

Tabs “Show code” and “Scan code”; QR expiry and refresh; SAS comparison; full fingerprint expandable; explicit “Codes match” / “Cancel.” Camera permission rationale is contextual.

### Incoming request

Modal on desktop, full-height bottom sheet on mobile. Primary Accept is disabled until destination is valid/free space is known. Trust status uses icon+label. A key-changed warning replaces accept with re-pair.

### Transfer progress

Overall ring/bar, state label, speed/ETA, network/transport detail disclosure, item list with status, pause/resume/cancel, minimize/background. Screen-reader announcement is throttled (state changes immediately, progress by milestone/time).

### Completed

Verified icon and text “SHA-256 verified and saved,” destination, duration/speed summary, item results, Open folder/Open file/Copy path, Done. Partial success uses a separate state with failed item list.

### Error

Plain-language title, what remains safe, recovery actions, expandable technical code/correlation ID, and diagnostic export. Examples: connection lost → retry/resume; disk full → choose destination/free space; checksum failed → discard and retry; identity mismatch → cancel/re-pair only.

### Logs

Level/category/date filters, pause live view, copy safe line, export redacted bundle, retention indicator, and fixed privacy note. Logs never reveal clipboard text, keys, QR, complete paths, or payload names by default.

### About

Version/protocol/schema, update status, website/source, license, third-party notices, security reporting, privacy principles, and copy diagnostics version block.

## 9.6 Responsive behavior

| Width | Layout |
|---|---|
| <600 dp | bottom navigation, one column, sheets/full-screen dialogs, 16 dp margins |
| 600–1023 dp | navigation rail, 2-column device grid, 24 dp margins |
| ≥1024 dp | 240 dp side navigation, max content width 1280, 3–4 card grid, persistent transfer rail |

At 200% text scale, breakpoints respond to available logical width; controls wrap and no horizontal scrolling is required except code/log tables with a labeled scroll region.

## 9.7 Visual direction

Brand character: precise, calm, lightweight, trustworthy. Material 3 supplies layout/elevation/state behavior; Fluent conventions inform Windows density/keyboard details. Glass/transparency is restricted to decorative top surfaces and disabled for reduced-transparency/high-contrast modes. Content surfaces remain opaque enough to meet contrast.

Primary seed: deep cyan/teal (`#0A7F78` light, `#57DAD1` dark). Supporting indigo conveys connected state; green is reserved for verified success, amber for attention, red for terminal/destructive action. Status always has text/icon.

## 9.8 Accessibility behavior

- Focus begins on screen heading or first actionable control after navigation.
- Device cards expose a concise semantic label and separate Send/Details actions.
- QR has a text/manual alternative; SAS is selectable/readable.
- Drop zones always have button alternatives.
- Progress bar exposes value/min/max and textual stage; animation stops under reduced motion.
- Dialogs trap focus intentionally and return focus to invoker; Escape rejects only after safe confirmation when work exists.
- Touch targets 48×48 preferred; pointer hover is not required for information.
- Keyboard shortcuts: `Ctrl/Cmd+O` choose files, `Ctrl/Cmd+Shift+O` folder, `Ctrl/Cmd+K` device search, `Ctrl/Cmd+,` settings, Space pause/resume when transfer control focused.

## 9.9 Content design

- Use verbs: “Send files,” “Pause,” “Choose another folder.”
- Avoid unexplained acronyms in primary UI; “QUIC” and hash details live in disclosure.
- Say “No app size limit; storage and filesystem limits still apply,” not “unlimited.”
- Say “Encrypted directly between devices” and disclose relays in Network details.
- ETA is `About 2 min` and hidden when unstable; never display absurd precision.
- Error includes safe result: “Your original file is unchanged. The incomplete copy is kept for resume.”

## 9.10 Localization and bidirectionality

No text in images; flexible widths; 40% expansion budget; localized file-size formatting; RTL mirrors navigation/progress direction where conventional but does not reverse hashes, IPs, codes, paths, or QR. Aliases are isolated with bidi controls in rendering, not modified in storage.

## 9.11 Motion

- 100/200/300 ms motion durations for small/standard/emphasized transitions.
- Device discovery uses a subtle fade/scale once, not continuous pulsing.
- Transfer progress is linear and truthful; no confetti by default.
- Reduced motion replaces spatial movement with instant/fade ≤100 ms.

## 9.12 Usability validation

Test with six personas across four platforms: first send, unknown-peer pairing, incoming reject, pause/resume after Wi-Fi loss, disk-full recovery, history export/redaction, keyboard-only transfer, screen-reader receive. Release blocks on critical task failures, identity confusion, or destructive misunderstanding.

---

# 10. Component Design

## 10.1 Design token strategy

Canonical tokens live in [`../ui/design-tokens.json`](ui/design-tokens.json) and generate Flutter `ThemeExtension`s plus CSS preview variables. Tokens are semantic (`surface`, `statusVerified`) rather than page-specific. Platform adaptations may change typography/density but not semantic meaning or accessibility.

## 10.2 Core component library

| Component | Variants | Key contract |
|---|---|---|
| `LsAppShell` | bottom bar / rail / side nav | landmarks, selected route, responsive |
| `LsTopBar` | standard / search / detail | heading semantics, window drag region excludes controls |
| `LsButton` | filled / tonal / outline / text / danger | loading does not change width; 48 dp target |
| `LsIconButton` | standard / toggle / danger | tooltip + semantic label required |
| `LsDeviceCard` | online / recent / trusted / identity-changed | alias, platform, trust label, primary Send |
| `LsDeviceAvatar` | platform glyph / initials | decorative image hidden when label duplicates text |
| `LsDropZone` | idle / hover / scanning / disabled / error | button alternative; never pointer-only |
| `LsFileRow` | file / folder / clipboard / URL | safe name, size, status, remove/retry action |
| `LsTransferCard` | incoming / outgoing / compact / expanded | overall state and allowed core actions |
| `LsProgress` | linear / ring / multi-stage | received/verified/committed semantics |
| `LsTrustBadge` | new / verified / trusted / changed / revoked | icon + text; no color-only state |
| `LsSasCode` | words / digits / fingerprint | selectable, monospaced digits, screen-reader grouping |
| `LsQrPanel` | active / expiring / expired | countdown text, manual alternative, refresh |
| `LsStatusBanner` | info / success / warning / error | title, concise body, recovery action, dismiss policy |
| `LsIncomingSheet` | normal / risky / identity changed | explicit authenticated sender and safe summary |
| `LsSettingTile` | switch / select / numeric / navigation / managed | explanation, validation, managed lock |
| `LsFilterBar` | chips / date / device / search | keyboard and clear-all |
| `LsEmptyState` | no devices / no history / offline | one primary next step |
| `LsLogViewer` | live / paused | virtualized, selectable, redacted, horizontal region |
| `LsConfirmDialog` | standard / destructive / security | explicit consequence and focus return |
| `LsPreview` | image / text / PDF / video / unavailable | sandboxed, bounded, no auto-execution |

## 10.3 Component state pattern

Every interactive component defines:

- default, hover, focus-visible, pressed, selected, disabled, loading, error;
- light/dark/high-contrast and reduced-transparency variants;
- keyboard/touch/pointer behavior;
- semantic role/name/value/hint/live-region policy;
- minimum/max content constraints and text-scale behavior;
- golden test cases.

## 10.4 Device card anatomy

```text
┌──────────────────────────────────┐
│ [avatar] Maya’s Pixel   [Trusted]│
│          Android · Online        │
│                                  │
│ Last seen now          [ Send ]  │
└──────────────────────────────────┘
```

Primary click opens details except explicit Send button to avoid accidental transfer. Unknown peers display `New device`; identity-changed replaces Send with `Review identity`. Favorite is a labeled toggle in details, not an unlabeled decorative star.

## 10.5 Transfer progress model

Use one component with three counters:

1. **Received/sent over network** — throughput feedback.
2. **Verified** — authenticated/hash-checked staging content.
3. **Saved** — committed final content.

For normal fast transfers, UI may visually collapse them but accessible text remains precise. “100%” is reserved for verified/committed completion, not bytes placed on socket. Paused state freezes ETA and shows durable checkpoint.

## 10.6 Component sizing

- Spacing base 4 dp; common gaps 8/12/16/24/32.
- Touch/control height 48 dp; desktop compact opt-in 40 dp while target remains accessible.
- Card radius 20 dp; dialog 28 dp; button 14/24 pill by context.
- Content line length 45–75 characters; max app content 1280 dp.
- Device grid minimum card width 260 dp.

## 10.7 Typography

System UI font stack for platform authenticity and offline behavior. Scale:

- Display: 44/52, medium
- Headline: 32/40 and 24/32, semibold
- Title: 20/28 and 16/24, semibold
- Body: 16/24 and 14/20, regular
- Label: 14/20 and 12/16, medium
- Code/hash: platform monospace, 13/20, with selectable text

Never force fixed text height under accessibility scaling.

## 10.8 Form and validation

Validation occurs on submit and after touched fields, not on every keystroke for network addresses. Error text is adjacent and programmatically associated. Destination picker returns an opaque handle; displayed path is abbreviated middle-safe with full value on focus/accessible description when privacy mode allows.

## 10.9 Preview safety component

- Renderer process/isolate sandbox where platform supports it.
- Byte/time/dimension/page limits before decode.
- SVG scripts/external resources disabled; HTML never rendered as active content.
- PDF/video codecs use maintained platform/sandbox paths; fallback to icon/metadata.
- No network fetch for remote references, fonts, thumbnails, or URLs.
- Preview does not grant trust or imply malware safety.

## 10.10 Notifications

Notification component model contains stable transfer ID, authenticated alias, safe content summary, state, and allowed actions. Lock-screen privacy setting can hide alias/names. “Accept” from notification is allowed only for trusted peers under policy; otherwise opens the incoming screen. Android foreground notification includes progress, pause/resume, and cancel according to OS rules.

## 10.11 Design QA

- Automated contrast check against generated themes.
- Golden images at light/dark/high-contrast, 1×/1.5×/2× text, mobile/tablet/desktop.
- Semantics snapshots for critical components.
- Keyboard traversal tests and pointer/touch hit-region tests.
- Pseudolocalization and Arabic RTL golden tests.
- No component enters stable library without usage docs and failure/empty/loading states.

---

# 11. Security Design

## 11.1 Security objectives

1. Only the intended authenticated peer can read or alter content and metadata.
2. A network, discovery, signaling, or relay attacker cannot silently become a trusted peer.
3. Received content cannot escape the selected destination or execute automatically.
4. Disconnect/retry/resume cannot commit corrupt, replayed, or mixed-version data.
5. Local history, logs, keys, and updates minimize compromise impact.
6. Security claims accurately describe metadata and platform limitations.

Target baseline: OWASP ASVS 5.0 Level 2 plus relevant Level 3 cryptography/supply-chain controls, OWASP MASVS 2.1 for mobile, and platform secure development requirements.

## 11.2 Assets

| Asset | Confidentiality | Integrity | Availability |
|---|---:|---:|---:|
| Transfer payload and filenames | Critical | Critical | High |
| Clipboard/URL content | Critical | High | Medium |
| Device identity private key | Critical | Critical | High |
| Trust records/policies | High | Critical | High |
| Ephemeral/session/transfer keys | Critical | Critical | High |
| Manifest/checksums/resume ranges | High | Critical | High |
| Destination filesystem | High | Critical | Critical |
| Update/signing system | Critical | Critical | High |
| Logs/history/network metadata | High | High | Medium |

## 11.3 Adversaries

- Passive LAN observer mapping devices and traffic.
- Active LAN attacker spoofing discovery, MITM, replaying invites, flooding offers.
- Malicious authenticated peer sending hostile names, frames, content, previews, or resource claims.
- Compromised rendezvous/STUN/TURN operator.
- Local unprivileged process attacking daemon IPC or reading files/logs.
- Supply-chain attacker compromising dependency, CI action, release key, or update metadata.
- Lost/stolen device with filesystem access.
- Curious shared-device user reading history/notifications.
- Accidental failures: bit rot, disk full, clock skew, process kill, source mutation.

Out of scope for full prevention: fully compromised OS/kernel/root account, physical attacks against unlocked device, traffic-analysis elimination, recipient exfiltration after legitimate decryption. The design should still reduce key/log exposure and support revocation.

## 11.4 Trust boundaries and entry points

- Discovery packets and DNS-SD records: untrusted hints.
- QUIC/TCP/WebRTC handshakes and every peer frame: untrusted until authenticated and still hostile afterward.
- QR/deep links/manual IP: bearer/untrusted input.
- Filenames, metadata, file bytes, archive/preview codecs: hostile.
- Flutter↔Rust DTOs and local RPC: validate process/IPC caller and lengths.
- SQLite and resume files: may be corrupted/tampered locally.
- Managed policy/update metadata: must be signed and freshness-checked.
- Notifications/clipboard/file pickers: privacy-sensitive OS surfaces.

## 11.5 STRIDE threat summary

| Threat | Example | Primary controls |
|---|---|---|
| Spoofing | attacker advertises “Maya’s Pixel” | display name not identity; signed ephemeral handshake; SAS/QR; pinned Ed25519 |
| Tampering | modify capabilities or chunks | transcript binding; AES-GCM; SHA-256; atomic commit |
| Repudiation | peer disputes result | local session-authenticated receipt/history; no claim of legal non-repudiation |
| Information disclosure | relay reads filenames | app-layer E2EE; encrypted metadata; minimal rotating discovery |
| Denial of service | manifest with billions of items | pre-auth limits, count/byte/depth bounds, rate limits, backpressure |
| Elevation of privilege | path writes startup executable | rooted capability-safe path joins, no auto-open, OS ACL/sandbox |

## 11.6 Misuse/abuse cases

1. **Name impersonation:** attacker copies alias/avatar. UI labels “New device” and requires SAS/QR; trusted badge is identity-derived.
2. **PIN guessing:** six digits are not a secret; session entropy comes from X25519/QR secret. Pair attempts are limited.
3. **QR shoulder surfing/replay:** short TTL, 256-bit secret, one use, expected fingerprint, replay cache, no logs.
4. **Downgrade to TCP/plaintext:** fallback transport and capabilities are signed; only TLS 1.3 + app E2EE accepted.
5. **Nonce reuse:** per-direction/stream/epoch key hierarchy, monotonic sequence, hard rekey limits, vectors/assertions.
6. **Path traversal:** reject absolute/parent/device paths and use directory-handle-relative safe APIs.
7. **Symlink race:** do-not-follow opens, reparse-point checks, rooted handles, staging under controlled directory.
8. **Disk exhaustion:** offer estimate, reserve/check space, receiver credit, per-peer quotas, stop before unsafe state.
9. **Decompression bomb:** chunk-level exact output limit, ratio/time/memory bounds, no archive extraction.
10. **Hash inventory oracle:** global dedupe absent; future dedupe trust-scoped and proof-based.
11. **Clipboard poisoning:** explicit send/receive, scheme/host display, no automatic URL open, expiry/no history by default.
12. **Notification leak:** lock-screen privacy controls; names/content hidden when configured.
13. **Resume hijack:** unguessable ID plus full peer re-authentication, direction/manifest/policy checks, new session keys.
14. **Source swap during send:** open-handle identity and before/after metadata/hash checks; fail affected item.
15. **Malicious update:** offline root, threshold-signed release metadata, rollback/freeze protection, signed artifacts/provenance.

## 11.7 Cryptographic design

See [Protocol Design](docs/08-protocol-design.md) and ADR-0003. Required properties:

- Ed25519 long-term identities; no raw private-key export in normal UI.
- Fresh X25519 per session with all-zero rejection.
- Exact role/version/algorithm/capability/limit/TLS certificate-exporter transcript signatures.
- HKDF-SHA-256 domain-separated subkeys.
- AES-256-GCM app records with unique nonce per key; ChaCha20-Poly1305 optional negotiated alternative.
- TLS 1.3 only on QUIC/TCP and certificate binding/pinning.
- SHA-256 full-file verification; optional chunk/Merkle proofs do not replace it.
- OS CSPRNG only; no timestamp/UUID RNG for secrets.
- Constant-time compare for MAC/fingerprint secret verification.
- Secret types avoid accidental `Debug`/serialization, and zeroize ephemeral/session material where practical.

### Crypto agility

Algorithm IDs are allowlisted and transcript-bound. “Agility” does not mean accepting arbitrary algorithms. Deprecation uses a minimum secure policy and protocol capability rollout. Post-quantum hybrid KEM is a research/migration item; it must be standardized, audited, benchmarked, and combined with classical X25519 before use.

### Key lifecycle

| Key | Storage | Lifetime | Rotation |
|---|---|---|---|
| Device Ed25519 | OS secure store / hardware-backed where available | until explicit rotation/device reset | guided re-pair; old key revoked |
| TLS cert key | memory/short-lived secure store | hours/day maximum | automatic; signed/bound by identity |
| X25519 ephemeral | memory only | one session | every connection |
| Session root/subkeys | locked/normal memory as available | connection | rekey by record/byte/time limit |
| Transfer key | memory; encrypted resume capability only if absolutely required | active/resume window | new session wraps/derives fresh traffic keys |
| DB field key | OS secure store | install lifetime | versioned envelope rewrap in batches |
| QR secret | memory only | ≤5 minutes/one use | regenerate |
| Release signing keys | offline/HSM protected | policy-defined | threshold process and root rotation ceremony |

Linux without Secret Service must use owner-only protected storage with a prominent security status and optional passphrase/hardware integration; never silently degrade.

## 11.8 Local data security

- Database and staging files owner-only; Android app-private storage for metadata.
- Sensitive DB fields AEAD-encrypted with table/PK/column AAD. DB page encryption optional defense-in-depth.
- History off/retention configurable; clipboard value not persisted by default.
- Staging filenames random, not source names; final name applied at verified commit.
- Logs use allowlisted structured fields, sanitize control characters, hash/redact IDs, rotate and delete.
- Diagnostic export is generated into a protected temporary file, shows redaction level/contents, and expires.
- Crash dumps exclude or minimize secret-bearing process memory where platform APIs allow.

## 11.9 File and content security

- Treat file content as opaque; no antivirus claim. Optionally invoke OS reputation/scanning APIs only with consent and documented privacy.
- Never auto-open or execute. Executable/script/macro-capable types receive a warning.
- Preview is sandboxed, resource-limited, network-disabled, and optional. Unsupported/malformed content degrades to metadata only.
- Do not extract archives. Folder transfer represents paths individually.
- Preserve only allowlisted portable metadata; strip ownership, setuid/setgid, Windows ADS, quarantine override, device types.
- Delete-after-send is post-MVP, off, verified-receipt gated, confirmation required, and recoverable/trash-first where possible.

## 11.10 Network/privacy controls

- Discovery IDs rotate and contain no stable identity/name.
- Interface allowlist defaults to private networks; public-network discovery needs explicit confirmation.
- Manual endpoint resolution protects against DNS rebinding by pinning resolved/connected endpoint to handshake and applying local API restrictions.
- STUN/TURN/rendezvous are opt-in/self-hostable; privacy notice lists metadata visible to each role.
- Relay-only mode can hide peer IP where WebRTC/transport supports it but increases latency and operator metadata.
- No analytics SDK, ad SDK, crash upload, remote config, or tracking identifier in default builds.

## 11.11 Local API security

- Disabled unless needed; prefer UDS/named pipe with owner ACL/peer credentials.
- Loopback bearer token ≥256 bits in secure storage, constant-time validation, rotation/revoke, short connection limits.
- Strict Host, Origin, content-type, body length, method, and rate checks; CORS off; no JSONP/WebSocket wildcard.
- Native picker returns opaque capabilities; API cannot read an arbitrary path submitted by a web page.
- State-changing requests require idempotency key and explicit policy. CSRF protections remain despite loopback.
- Axum diagnostics never returns keys, full paths, QR, clipboard, or raw logs without redaction.

## 11.12 Mobile/platform security

- Android Keystore identity, scoped storage, foreground service, network/nearby permissions requested just-in-time.
- Android exported components false unless required; deep links strictly verified and length-limited; backups exclude identity keys/trust by default.
- Windows named pipe DACL, Authenticode signing, DPAPI/CNG, long-path/reparse safety.
- macOS hardened runtime, sandbox entitlements minimized, Keychain, notarization, security-scoped bookmarks.
- Linux owner-only socket/database, Secret Service, Flatpak portals/sandbox, package signatures.
- Future iOS uses Keychain/Secure Enclave where applicable, Network/Local Network permission rationale, document picker/security-scoped access, background limits.

## 11.13 Supply-chain and release security

- Lockfiles committed; dependency additions reviewed for maintenance, transitive tree, license, unsafe/build scripts.
- `cargo deny`, RustSec, OSV, dependency review, secret scanning, SAST, Flutter/Dart advisories, license allowlist.
- GitHub Actions pinned to full commit SHAs before production; minimal permissions; no untrusted PR secrets; OIDC short-lived cloud credentials.
- Hermetic/reproducible-build target, CycloneDX/SPDX SBOM, SLSA provenance, checksums, signatures with Sigstore plus platform signing.
- Two-person protected release approval. Signing keys in HSM/keychain/offline environment; no long-lived secret in repository variables.
- Updater follows a TUF-style metadata model: offline root, threshold targets, timestamp/snapshot freshness, rollback/freeze protection, staged rollout with local opt-out.

## 11.14 Security verification

- Threat-model review each milestone and for protocol/permission/new parser changes.
- Fuzz every discovery/frame/manifest/range/QR/deep-link decoder continuously.
- Property tests for path containment, state invariants, nonce uniqueness, range arithmetic, idempotency.
- Differential tests for canonical transcript and protobuf across versions.
- Miri/sanitizers where relevant; unsafe denied by default.
- Static/dynamic analysis, mobile MASVS tests, IPC and update tests.
- Independent protocol/crypto review before beta; external penetration test before 1.0; remediation retest.
- Public security test vectors and vulnerability reporting process.

## 11.15 Security release gates

Stable release is blocked by:

- unresolved critical/high vulnerability;
- unaudited handshake/key schedule or changed crypto after audit;
- reproducible nonce/key collision test failure;
- path traversal/symlink escape in any supported platform corpus;
- unsigned/unattested artifact or unexplained SBOM dependency;
- default telemetry/network call unrelated to transfer/update choice;
- key-change auto-accept bypass;
- unbounded parser allocation or persistent fuzz crash;
- privacy notice mismatch.

## 11.16 Residual risks communicated to users

The peer receives the file by design and can copy it. Network observers may infer transfer timing/size; direct peers see IP addresses unless relay-only mode is used. Malware can be transferred as opaque content; verification proves integrity, not safety. A compromised unlocked OS can access decrypted files/keys. Some filesystems cannot provide atomic commit or preserve all metadata; UI indicates this when relevant.

---

# 12. Testing Strategy

## 12.1 Quality model

Testing proves domain invariants and realistic cross-platform behavior; coverage is a floor, not the objective. Target ≥90% statement coverage for Rust domain/application and critical Dart controllers, ≥85% branch overall, and ≥95% branch for protocol/path/range parsers. Generated code, platform boilerplate, and unreachable defensive branches are reported separately rather than gaming totals.

## 12.2 Test pyramid

| Layer | Scope | Frequency |
|---|---|---|
| Static | format, lint, type, dependency/license, contract diff | every PR |
| Unit/property | entities, state, key schedule wrappers, path/range math, controllers | every PR |
| Component/widget | Flutter components, semantics, states, goldens | every PR / visual lane |
| Integration | SQLite, filesystem, transport adapter, FFI, platform service | every PR on Linux; full nightly matrix |
| Interoperability | current/previous clients and transport variants | nightly/release |
| End-to-end | signed app transfer on real/virtual devices | nightly/release |
| Performance/chaos | throughput, memory, battery, packet/network faults | nightly/weekly |
| Security | fuzz, SAST, DAST, MASVS, penetration | continuous/milestone |

## 12.3 Unit tests

### Rust

- Transfer state transition table and idempotent terminal actions.
- Aggregate byte invariants and partial-success semantics.
- Path parser/canonicalizer and platform collision policy.
- Range set merge/subtract/encode/decode under boundaries near `u64::MAX`.
- Manifest page/digest and source-mutation detection.
- Scheduler fairness, credits, bandwidth token bucket, adaptive bounds.
- Error classification/backoff jitter with fake clock.
- Trust policy precedence and identity-change quarantine.
- Crypto wrapper known-answer vectors, labels, role separation, rekey threshold, nonce uniqueness model.
- Redaction allowlist/control-character handling.

Use `proptest` for range/state/path properties and deterministic entropy/clock fixtures. No test depends on public Internet.

### Dart/Flutter

- Riverpod controller intents → state/events.
- Router guards for incoming/pairing/identity-changed flows.
- Localization/plural/file-size/ETA formatting.
- Settings validation/managed lock behavior.
- Progress coalescing and screen-reader announcement throttling.

## 12.4 Integration tests

- SQLx migrations from every supported schema, encrypted envelope rotation, WAL recovery, DB busy/corrupt/no-space.
- Filesystem staging, fsync/rename/reconcile on NTFS/APFS/ext4 and representative removable/network filesystems.
- mDNS browse/advertise and UDP fallback on multi-interface IPv4/IPv6 namespaces.
- QUIC/TCP secure session, fallback, key change, version/capability mismatch.
- FFI cancellation, panic mapping, process restart, event cursor overflow/resnapshot.
- Key store adapters using platform test identities; ensure backups/exports omit keys.
- Native notifications and action routing without auto-accept bypass.

## 12.5 Widget, golden, and accessibility tests

Every stable component gets light/dark/high-contrast goldens at phone/tablet/desktop, 1×/1.5×/2× text, English pseudolocale and Arabic RTL. Mask only nondeterministic system-rendered regions.

Critical paths run semantics assertions for roles, labels, values, focus order, live regions, target size, and dialog focus return. Manual matrix: NVDA + Windows, VoiceOver + macOS/future iOS, TalkBack + Android, Orca + Linux where support is viable; keyboard-only and switch-control representative testing.

## 12.6 End-to-end scenarios

1. First run → grant only needed permission → discover → SAS pair → send file.
2. QR pair offline on IPv4 and IPv6.
3. Send folder with empty dirs, Unicode names, 100k files, and a >4 GiB file.
4. Incoming reject; verify no manifest/file write beyond allowed staging metadata.
5. Pause/resume manually and after Wi-Fi/interface/process interruption.
6. Disk full → choose new destination → resume.
7. Permission revoked/removable disk removed/file locked/source changed.
8. QUIC blocked → authenticated TCP/TLS fallback.
9. Key changed → auto-accept blocked and clear re-pair.
10. Checksum mismatch injection → no final file; bounded retry/error.
11. Collision policies ask/rename/skip/replace across platform filesystems.
12. Clipboard text/image/URL explicit transfer; dangerous schemes not auto-opened.
13. History search/filter/export redaction and delete (destination unaffected).
14. Android foreground/background/Doze/process kill resume within OS policy.

## 12.7 Network chaos matrix

Use Linux netns/Toxiproxy/custom transport shim and real Wi-Fi lab:

- latency 0–1000 ms, jitter, 0–30% random/burst loss;
- bandwidth 64 Kb/s–10 Gb/s, asymmetric links;
- duplication, reordering at protocol adapter, blackhole, half-open socket;
- DHCP address change, Wi-Fi↔Ethernet, IPv4↔IPv6 preference, VPN appear/disappear;
- multicast blocked, AP isolation, captive portal, UDP blocked, MTU 576–9000;
- sleep/hibernate and clock jumps (logic uses monotonic time).

Pass criteria: bounded memory/CPU, no final corruption/path escape, cancel remains responsive, and recoverable transfers resume within retry policy.

## 12.8 Performance tests

### Benchmarks

- handshake and capability negotiation latency;
- SHA-256, AES-GCM, zstd across x86_64/ARM64 with/without hardware acceleration;
- chunk scheduler at 64 KiB–4 MiB and 1–32 streams;
- range codec sparse/dense up to millions of ranges;
- SQLite checkpoint frequency/size and startup recovery;
- file scan for 1M entries; UI list virtualization;
- FFI event throughput/coalescing;
- end-to-end 1/10/100 GiB and million-small-file corpus.

Compare transfer throughput to `iperf3` and raw storage baseline; report bottleneck. CI alerts at >5% statistically significant regression and blocks at >10% without waiver. Track p50/p95, CPU, peak RSS, allocations, wakeups, energy/thermal state, disk writes.

## 12.9 Stress/load/soak

- 72-hour repeated mixed transfers with random interrupts.
- 10,000 transfer lifecycle operations and history pruning.
- Four peers × four active transfers within configured limits.
- 1M-file manifest and pathological deep/wide trees at boundaries.
- Repeated pairing/offer abuse under rate limits.
- TURN capacity test (later): concurrent sessions, bandwidth, allocation expiry; never use production user payload.

“Load testing” applies to optional coordination/relay services and one client’s bounded peer concurrency—not centralized payload throughput.

## 12.10 Security tests

- `cargo fuzz` targets: mDNS TXT, UDP packet, QR/CBOR, outer record, protobuf frame, handshake canonicalization, manifest path/page, range codec, compression envelope, deep link, update metadata.
- AFL/libFuzzer corpora retained and minimized; OSS-Fuzz application before beta.
- Property assertions: all writes remain below destination root; nonce tuple uniqueness; state invariants; parser allocation bounded by input policy.
- MITM/replay/downgrade/unknown identity/key-change/expired QR and brute-force simulations.
- IPC: unauthorized local user, DNS rebinding, malicious web page loopback request, Host/Origin/CORS, token rotation.
- Preview malformed PDF/image/video/text and decompression bomb corpus in sandbox.
- SAST, RustSec/OSV, secret scan, SBOM/license, CodeQL, mobile static/dynamic checks.
- Independent audit and pentest scope includes protocol, all launch OS path behavior, updater, local IPC, Android components, relay privacy.

## 12.11 Compatibility matrix

| Sender | Receiver | Required |
|---|---|---|
| current stable | current stable | all launch platforms/transports |
| current stable | previous stable | required v1 core capabilities |
| previous stable | current stable | required v1 core capabilities |
| current prerelease | current stable | safe rejection or negotiated supported set |
| native | future web | WebRTC supported subset |

Golden packet fixtures cannot be rewritten after release. Contract diff tooling rejects removed fields, reused enum numbers, changed semantics without major version, and incompatible DB/API changes.

## 12.12 Test data

Generate deterministic synthetic content; never copy production/user data into CI. Corpus covers zero bytes, random/incompressible, repeated/compressible, media-like, sparse, Unicode/RTL/confusable, reserved names, long/deep trees, permissions, locked files, and malicious structures. Expected SHA-256 and tree manifests are committed or reproducibly generated.

## 12.13 Defect severity

- **S0 Critical:** security boundary bypass, committed corruption, arbitrary write/code execution, signing compromise. Stop release; incident process.
- **S1 High:** data loss, unrecoverable widespread transfer failure, auth/privacy failure. Release blocker.
- **S2 Medium:** recoverable core failure, major accessibility violation, performance budget >10%. Normally blocker.
- **S3 Low:** cosmetic/minor workaround. May defer with owner/date.

## 12.14 Release quality gates

- All acceptance criteria and supported-platform smoke suites pass.
- No flaky test rate >0.5%; quarantining needs issue/owner/expiry and cannot hide security/core tests.
- Coverage floors met with mutation score ≥80% on critical domain modules target.
- 24-hour release-candidate soak passes; no memory growth outside tolerance.
- Performance budgets pass on reference hardware.
- No critical/high security findings or dependency advisories without approved non-exploitability evidence.
- External audit/pentest gates for 1.0 complete and retested.
- Accessibility/manual localization checklist signed off.

---

# 13. CI/CD

## 13.1 Principles

- Pull requests are untrusted; they never receive signing, store, relay, or production secrets.
- Reusable workflows use least-privilege permissions and production actions are pinned to immutable commit SHAs.
- Builds are deterministic from committed lockfiles and a pinned Flutter/Rust/protoc toolchain.
- Build once, test that artifact, then promote; do not rebuild between candidate and release.
- Every release includes checksums, signatures, SBOM, provenance, licenses, changelog, and protocol/schema compatibility metadata.

The workflow files in [`.github/workflows`](.github/workflows/) are architecture scaffolds. Action tags MUST be replaced by reviewed full commit SHAs before repository protection marks them production-ready.

## 13.2 Pull request pipeline

```mermaid
flowchart LR
  PR[Pull request] --> PATH[Path/contract classification]
  PATH --> STATIC[Format · lint · generated diff]
  PATH --> TEST[Rust + Flutter unit/widget]
  PATH --> CONTRACT[Proto/OpenAPI/DB compatibility]
  PATH --> SEC[Dependency · secret · SAST]
  STATIC & TEST & CONTRACT & SEC --> PKG[Linux debug package smoke]
  PKG --> REVIEW[CODEOWNERS + required approvals]
  REVIEW --> MERGE[Merge queue]
```

Required checks:

- `cargo fmt --check`, clippy with warnings denied, rustdoc, `cargo nextest`.
- `dart format`, `flutter analyze`, Flutter unit/widget/semantics/golden.
- Protobuf lint/breaking check, OpenAPI validate/lint, migration checksum and upgrade tests.
- FFI/codegen clean diff.
- `cargo deny`, RustSec/OSV, license and secret scans, dependency review.
- Changed protocol/crypto/path/updater files trigger security CODEOWNER.
- Coverage report and threshold; no secrets on fork PR.

## 13.3 Nightly pipeline

- Windows/macOS/Linux Rust/Flutter integration matrix.
- Android emulator matrix (supported API range) and physical-device smoke lab.
- Current ↔ previous protocol interoperability.
- Network chaos scenarios and process-kill resume.
- Sanitizers/Miri where supported, long fuzz jobs, mutation testing slices.
- Performance trend on dedicated runners; noisy shared runner numbers are informational only.
- Dependency update rehearsal and reproducible-build comparison.
- Nightly unsigned/non-store artifacts clearly marked, short retention.

## 13.4 Release pipeline

Trigger: signed SemVer tag created by protected release automation after changelog/version PR.

1. Verify tag signer, source commit, clean lockfiles, release approvals, compatibility matrix.
2. Compile in isolated matrix:
   - Windows x64/ARM64 where supported → MSIX + portable archive.
   - macOS universal/architectures → signed app + notarized DMG.
   - Linux x64/ARM64 → Flatpak bundle, AppImage, optional distro packages.
   - Android arm64/armv7/x64 → signed AAB and APK variants.
3. Run artifact-level smoke/E2E and malware/reputation scans where available.
4. Generate CycloneDX/SPDX SBOM, dependency/license notices, SHA-256 checksums, SLSA provenance.
5. Platform-sign and Sigstore-sign using protected environment + OIDC/HSM. Two-person approval.
6. Publish GitHub prerelease; staged canary channel first.
7. Monitor voluntary reports; then promote identical digest to stable/store channels.
8. Publish signed update metadata with rollback/freeze protections.

## 13.5 Versioning

- App uses SemVer: `MAJOR.MINOR.PATCH[-prerelease]`.
- Peer protocol has independent major/minor shown in compatibility metadata.
- DB schema is monotonically increasing integer; local API uses `v1` major.
- Conventional Commits drive proposed changelog/version; maintainers approve final bump.
- Breaking protocol/API/database behavior cannot hide in a patch/minor app release.

## 13.6 Branch and environment protections

- Trunk-based `main`, short-lived branches, merge queue, linear history optional.
- At least two approvals for crypto/protocol/release; one for normal code.
- CODEOWNERS, signed commits/tags, no force push/delete, all conversations resolved.
- Environments: `nightly`, `canary`, `production`; production has reviewers and no branch except protected tags.
- OIDC short-lived credentials; no personal access token or signing key in repository secrets.

## 13.7 Artifact retention

- PR artifacts 7 days, nightly 14 days, release candidates 90 days, public releases permanent.
- Test logs redact paths/aliases/IPs and use synthetic data.
- Provenance/SBOM/checksums are retained with release and mirrored.

## 13.8 Rollback

Desktop updater never silently downgrades. If a release is bad, revoke/update signed metadata, halt rollout, publish fixed higher version, and communicate safe manual rollback with database compatibility. Android/macOS/Windows store rollback follows store policy. Relay/rendezvous deploys use blue/green and schema-compatible rollback because LAN clients must remain independent.

---

# 14. DevOps

## 14.1 Operating model

Core LAN transfer is serverless and needs no Docker. DevOps concerns are reproducible developer tooling, artifact delivery, update metadata, and optional WAN coordination. Payload never enters application servers; TURN relays opaque E2EE packets transiently.

## 14.2 Development containers and Compose

Docker is used for:

- protocol/conformance/test harnesses;
- optional rendezvous service;
- coturn STUN/TURN integration tests;
- observability stack with synthetic data only;
- Linux package reproducibility.

[`../infra/docker-compose.yml`](infra/docker-compose.yml) requires explicit image tags and a secret in `.env`; it has no production defaults. Docker Desktop networking is not a faithful mDNS/multi-interface lab, so real OS/network tests remain mandatory.

## 14.3 Optional service architecture

```mermaid
flowchart TB
  DNS[DNS / anycast optional] --> LB[Layer 4/7 load balancer]
  LB --> R1[Rendezvous replica]
  LB --> R2[Rendezvous replica]
  R1 & R2 --> REDIS[(Optional short-TTL presence/rate store)]
  CLIENTA[Client A] --> STUN[STUN]
  CLIENTB[Client B] --> STUN
  CLIENTA -. fallback ciphertext .-> TURN[TURN pool] -.-> CLIENTB
  CLIENTA & CLIENTB --> R1
```

Rendezvous stores only opaque invitation/routing IDs with TTL, candidate envelopes, abuse/rate metadata, and no transfer content. Prefer stateless signed tokens; Redis is optional for one-time/replay/rate state. TURN credentials are short-lived HMAC credentials minted after invitation authorization.

## 14.4 Service SLOs (WAN feature only)

- Rendezvous availability 99.9% monthly; p95 API latency <250 ms regionally.
- STUN availability 99.95%; TURN allocation success ≥99% excluding client policy.
- No payload-at-rest objective: verified by architecture, config, and periodic audit.
- Log retention ≤7 days by default for security operations, IP pseudonymization where legally/operationally viable.
- LAN transfer SLO is unaffected by service outage.

## 14.5 Infrastructure as code

- Terraform/OpenTofu modules for network, load balancer, compute, secrets references, DNS, monitoring.
- Helm/Kustomize only if Kubernetes materially helps; small deployments may use hardened VMs/systemd for TURN performance.
- Environments isolated by account/project/network and keys.
- Policy-as-code blocks public databases, wildcard IAM, mutable image tags, unencrypted volumes, and open admin ports.
- Images are distroless/minimal, non-root, read-only root filesystem, dropped capabilities, seccomp/AppArmor, signed and scanned.

## 14.6 Secrets

- No secrets in Git, images, Compose files, logs, or crash reports.
- Production secrets in cloud secret manager/HSM; workloads access with OIDC/workload identity.
- TURN shared secret rotates with overlap; rendezvous signing uses HSM-backed key and key IDs.
- Incident revocation is rehearsed. Developer `.env` uses generated local-only values and is ignored.

## 14.7 Observability without product tracking

Optional services collect only operational/security metrics:

- request count/status/latency, active allocations, aggregate bytes, saturation, rate-limit decisions;
- no filenames, device aliases, identity keys, clipboard, manifest, transfer IDs shared with clients, or payload samples;
- random request correlation IDs; IP handling documented, minimized, access-controlled, and retained briefly;
- logs structured, redacted, encrypted, with audit trail; metrics labels bounded to prevent cardinality/PII leaks.

No client analytics is required. Opt-in crash diagnostics go through a separate consent/redaction flow, not service logs.

## 14.8 Capacity planning

Rendezvous is request-light; TURN is network-heavy. Capacity model:

```text
relay_egress ≈ concurrent_relay_transfers × p95_transfer_rate × 2 directions/overhead
```

Set per-invitation byte/time/concurrency quotas, admission control, and egress alarms. Autoscale TURN cautiously around network bandwidth/conntrack; do not promise unlimited free public relay. Publish self-host guide.

## 14.9 Deployment

- Rendezvous: canary then blue/green; readiness checks verify key/TTL/rate store.
- TURN: rolling pool drain; existing allocations expire naturally; no in-place disruptive restart.
- Database/cache changes backward-compatible for at least two service revisions.
- Signed image digest promotion, not mutable tag rebuild.
- Region failure shifts coordination only; active direct transfers continue. Relayed transfers reconnect/resume through another allocation.

## 14.10 Backups and disaster recovery

No payload/content database exists. Back up infrastructure definitions, signed configuration, and minimal abuse/rate configuration where needed. Short-TTL rendezvous data is intentionally not backed up. Update signing root/HSM recovery uses offline threshold ceremony. Quarterly restore and region-failover exercise. RTO 4 h / RPO 24 h for non-ephemeral operational configuration; ephemeral rendezvous RPO is zero-value by design.

## 14.11 Hardening

- TLS 1.3 preferred for control services; secure WebSocket/HTTPS with HSTS.
- TURN TLS/DTLS options and UDP/TCP ports documented; admin interface private.
- DDoS edge protection, source/global token buckets, proof-of-invitation before expensive allocation.
- Egress allowlist, metadata-service blocking, patched base images, automated CVE triage.
- Regular external scan and annual service penetration test.

## 14.12 Cost controls

TURN egress dominates. Default WAN attempts direct; relay requires explicit quotas. Operators set region, maximum rate/file/session duration, and user-visible errors. No cost control may weaken E2EE or silently upload/store payload.

---

# 15. Documentation Plan and Set

## 15.1 Documentation principles

- One canonical source per fact; other pages link rather than fork behavior.
- Version product, protocol, API, schema, security, and compatibility facts together.
- Task-oriented user docs lead with outcomes; reference docs are precise and normative.
- Security/privacy limitations are stated beside claims, not buried.
- Examples use synthetic names/addresses/content and never real secrets.
- English source is plain, translation-friendly, and accessibility checked.

## 15.2 Generated documentation

| Required artifact | File | Audience |
|---|---|---|
| README | [`../README.md`](README.md) | everyone |
| CONTRIBUTING | [`../CONTRIBUTING.md`](CONTRIBUTING.md) | contributors |
| ARCHITECTURE | [`ARCHITECTURE.md`](docs/ARCHITECTURE.md) | engineers/reviewers |
| SECURITY | [`../SECURITY.md`](SECURITY.md) | reporters/users |
| INSTALLATION | [`INSTALLATION.md`](docs/INSTALLATION.md) | users/builders |
| API documentation | [`API.md`](docs/API.md), OpenAPI/protobuf | integrators |
| Developer guide | [`DEVELOPER_GUIDE.md`](docs/DEVELOPER_GUIDE.md) | contributors |
| User guide | [`USER_GUIDE.md`](docs/USER_GUIDE.md) | end users |
| FAQ | [`FAQ.md`](docs/FAQ.md) | users/evaluators |
| Troubleshooting | [`TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md) | users/support |

Product/technical/backlog documents are indexed in [`00-index.md`](docs/00-index.md).

## 15.3 Documentation information architecture

```text
Get started
  Install → First transfer → Pair safely
Use LatticeSend
  Send → Receive → Resume → Clipboard → History → Settings
Understand privacy
  LAN vs WAN → Trust → Encryption → Metadata → Logs
Troubleshoot
  Discovery → Firewall → Permissions → Disk → Resume → Diagnostics
Contribute
  Bootstrap → Architecture → Protocol/API → Tests → Release
Operate optional services
  Self-host → Hardening → Capacity → Incident/upgrade
Reference
  CLI/API/protocol/schema/error codes/compatibility/changelog
```

## 15.4 Documentation tooling

- Markdown in repository; Mermaid for source diagrams.
- `rustdoc`, `dartdoc`, generated OpenAPI and protobuf reference.
- Link checker, Markdown lint, spelling/terminology lint, code example compilation, Mermaid render smoke.
- Versioned static site generated from release tag; no required third-party trackers/fonts/scripts.
- Offline docs bundled or downloadable; security/update notices signed.
- Screenshot automation at stable UI milestones, with alt text and localization policy.

## 15.5 Ownership and review

- Product owns user claims and scope.
- Architecture owns system/protocol/API consistency.
- Security owns cryptography, trust, privacy, reporting, self-host hardening.
- QA validates procedures on clean supported platforms.
- Localization lead owns source freeze, glossary, translator context, RTL/pseudolocale.
- Every changed user behavior must update docs in the same PR or carry a blocking docs issue.

## 15.6 Versioning and lifecycle

Docs header identifies app/protocol range. Stable site retains current and previous stable; old pages show a prominent banner. Removed/deprecated features include replacement and date. Security corrections may update docs without app release and are signed/announced. Release notes categorize security, breaking/compatibility, fixes, known issues, and checksums/signatures.

## 15.7 Localization

English is canonical; Indonesian is first maintained translation. Use a glossary for “device,” “pair,” “trusted,” “verified,” “resume,” “relay,” and “end-to-end encrypted.” Never translate protocol literals, hashes, CLI flags, error codes, or paths. Translation PRs run placeholder/link/code checks and require a language reviewer.

## 15.8 Documentation acceptance

Before 1.0, a new user on each launch OS must complete install, pair, send, receive, resume, find destination, and export diagnostics using only docs. A new contributor must bootstrap and run unit tests on a clean machine. Every public endpoint/error has reference content. Broken links, stale screenshots, untested commands, and undocumented privacy caveats block release.

---

# 16. Milestone Planning

## 16.1 Planning assumptions

- Start: **3 August 2026** after specification approval.
- Target 1.0: **2 July 2027**, subject to external audit and platform signing/store review.
- Core team: 2 Rust/network, 2 Flutter/client, 1 platform/mobile, 1 QA automation, 1 DevOps/security, Product/Design shared; independent audit budgeted.
- Two-week sprints, trunk-based delivery, risk/quality work inside milestones—not deferred.
- MVP launch: Windows, macOS, Linux, Android. Browser/iOS/WAN/dedupe/GPU compression are not 1.0 critical path.

## 16.2 Milestone map

```mermaid
gantt
  title LatticeSend implementation milestones
  dateFormat YYYY-MM-DD
  axisFormat %b %Y
  section Foundation
  M0 Repository & contracts        :m0, 2026-08-03, 4w
  M1 Secure vertical slice         :m1, after m0, 6w
  section Alpha
  M2 Cross-platform alpha          :m2, after m1, 8w
  Year-end hardening buffer        :buf, after m2, 4w
  section Reliability
  M3 Resume, folders, UX           :m3, 2027-01-04, 8w
  section Beta
  M4 Feature-complete beta         :m4, after m3, 8w
  section Release
  M5 Audit & release candidate     :m5, after m4, 8w
  M6 Stable 1.0                    :m6, after m5, 4w
```

## M0 — Repository and contracts (3–28 August 2026)

**Outcome:** contributors can reproduce code generation/test skeleton and architecture decisions are frozen enough to implement.

Scope:

- governance, issue/RFC/ADR/CODEOWNERS, DCO, branch/environment protections;
- Cargo/Flutter monorepo, pinned toolchains, `just`/codegen;
- domain/error/state types, FFI facade skeleton;
- protobuf/OpenAPI/SQLite migration validation;
- security baseline, threat model, benchmark/test harness skeleton;
- design system tokens and app shell.

Exit:

- clean bootstrap on Windows/macOS/Linux;
- CI quality/security checks green;
- crypto transcript/canonical encoding review issue resolved enough for vectors;
- no app claims a working transfer yet.

## M1 — Secure transfer vertical slice (31 August–9 October 2026)

**Outcome:** two desktop test clients manually connect and transfer one file over QUIC with authenticated pairing, app E2EE, staging, SHA-256, and completion receipt.

Scope:

- identity/keystore abstractions and test adapter;
- TLS 1.3/QUIC transport, exact handshake/key schedule, SAS;
- bounded frame codec/control stream;
- single file stream and atomic commit;
- golden crypto/protocol vectors and fuzz targets;
- simple Flutter send/receive/progress states through FFI.

Exit:

- MITM/downgrade/replay negative tests pass;
- 0 B, 1 B, 4 GiB+ synthetic file test passes with exact SHA-256;
- path writes remain rooted; no final partial file under crash injection;
- security reviewer approves vertical-slice construction for alpha use (not final audit).

## M2 — Cross-platform alpha (12 October–4 December 2026)

**Outcome:** signed nightly Windows/macOS/Linux/Android builds discover and transfer batches on a normal LAN.

Scope:

- mDNS and UDP fallback, IPv4/IPv6, manual IP;
- batch files, bounded parallel streams, pause/cancel;
- SQLx persistence/history baseline;
- Android foreground service/keystore/scoped storage;
- desktop packaging/nightly artifacts/notifications;
- responsive Home/Composer/Incoming/Progress/Error.

Exit:

- four-platform smoke matrix green;
- discovery p95 target in lab normal LAN;
- no unresolved S0/S1 defects;
- alpha privacy/accessibility review; known limitations published.

## Hardening buffer (7–18 December 2026; freeze through holidays)

Only stabilization, docs, dependency updates, and test-infrastructure work. No new protocol behavior. Validate release process and collect alpha feedback without telemetry dependency.

## M3 — Reliability, folders, resume, and UX (4 January–26 February 2027)

**Outcome:** large folders and interrupted transfers are dependable across restarts/network changes.

Scope:

- paged folder manifest/path collision engine;
- persistent range resume and process-start reconciliation;
- adaptive chunks/credits/parallelism/bandwidth limiter;
- TCP/TLS fallback and interface change recovery;
- history/search/filter/export and settings/trusted devices;
- full requested screen set and design components;
- network chaos, million-entry, disk-full, filesystem corpus.

Exit:

- random-kill resume test 100/100 exact outputs;
- 100k item and 100+ GB synthetic acceptance corpus;
- performance budgets within approved tolerance;
- keyboard and representative screen-reader critical path passes.

## M4 — Feature-complete beta (1 March–23 April 2027)

**Outcome:** 1.0 feature scope is complete and public beta quality.

Scope:

- QR pairing; scoped auto-accept; key-change quarantine;
- eligible zstd compression; clipboard text/image/URL;
- bounded image/text/PDF/video preview only where safely qualified;
- settings, logs/diagnostics, notifications, localization EN/ID and pseudolocale/RTL readiness;
- optional Android Wi-Fi Direct if quality gate passes (may slip post-1.0);
- updater/update metadata design and package signing pipeline.

Exit:

- feature freeze; all P0 and accepted P1 issues done;
- protocol v1 wire format frozen for audit;
- OWASP ASVS/MASVS checklist evidence ready;
- beta packages signed/notarized; docs task-tested.

## M5 — Audit and release candidate (26 April–18 June 2027)

**Outcome:** audited, interoperable, reproducible candidate with no known high/critical issue.

Scope:

- external protocol/crypto audit and multi-platform penetration test;
- remediation and independent retest;
- 72-hour soak, full chaos/performance/accessibility/localization matrices;
- SBOM, provenance, reproducibility comparison, updater rollback/freeze test;
- store submissions/canary rollout and incident-response exercise.

Exit:

- zero open S0/S1; S2 only with explicit go/no-go approval;
- audit high/critical remediated and retested;
- signed candidate digest passes artifact E2E on all launch platforms;
- support, security, rollback, and release runbooks exercised.

## M6 — Stable 1.0 (21 June–2 July 2027)

**Outcome:** identical audited artifacts promoted to stable in stages.

Scope:

- 5% voluntary/canary → 25% → 100% release channels as evidence permits;
- final release notes/known issues/compatibility/docs/translations;
- triage cadence and patch readiness;
- retrospective and 1.1 planning.

Exit:

- stable availability on all launch channels or explicitly documented platform hold;
- crash-free/transfer success evidence from lab and opt-in cohort meets gate;
- no privacy/security regression; signed update metadata published.

## 16.3 Scope gates

**1.0 P0:** LAN discovery/manual/QR, IPv4/IPv6, QUIC + TLS/TCP, authenticated E2EE, files/folders/batch/parallel, pause/cancel/retry/resume, SHA-256, staging/atomic commit, settings/trust/history/logs/notifications, dark/light/accessibility/localization foundation, four launch platforms.

**1.0 P1 if quality permits:** zstd, clipboard, safe previews, scoped auto-accept, bandwidth/adaptive tuning.

**Post-1.0:** WAN/STUN/TURN/WebRTC browser, iOS, global plugin system, dedupe, GPU compression, Bluetooth discovery, delete-after-send. Android Wi-Fi Direct may ship after 1.0 if permissions/device fragmentation threaten quality.

## 16.4 Go/no-go governance

Product can reduce scope but cannot waive authentication, integrity, path safety, signed release, critical accessibility path, or high/critical security gates. Architecture approves compatibility changes; Security approves protocol/crypto/release; QA owns evidence; release manager makes operational go/no-go with all leads.

---

# 17. Sprint Planning

**Cadence:** two weeks, Monday–Friday; planning Monday, async daily, demo/retro Friday. 15% capacity reserved for defects/security/dependency maintenance; no sprint closes with hidden quality debt. Issue IDs refer to [GitHub Issues](docs/18-github-issues.md).

## Sprint 1 · 3–14 Aug 2026 — Reproducible foundation

- LS-001 governance/repository controls
- LS-002 Cargo/Flutter workspace and pinned toolchains
- LS-003 deterministic protobuf/FRB/token generation
- LS-004 CI quality baseline
- LS-005 domain state/error model

Demo: clean checkout → doctor/bootstrap/generate/test; Flutter shell renders generated design tokens; state-transition unit tests.

## Sprint 2 · 17–28 Aug — Contracts and security harness

- LS-006 protocol frame/canonical transcript specification
- LS-007 SQLite migration/repository skeleton
- LS-008 threat model and abuse-test mapping
- LS-009 benchmark/fuzz/property harness
- LS-010 FFI facade/event stream skeleton

Demo: bounded parser rejects malicious corpus; DB migration/reopen; Dart receives typed synthetic transfer events.

## Sprint 3 · 31 Aug–11 Sep — Identity and secure channel

- LS-011 Ed25519 identity/keystore ports
- LS-012 QUIC/TLS transport adapter
- LS-013 X25519/Ed25519 handshake + HKDF vectors
- LS-014 SAS pairing state/UX

Demo: two test clients authenticate manually; MITM/key substitution fails; vector suite published.

## Sprint 4 · 14–25 Sep — Encrypted single-file stream

- LS-015 app-record AES-256-GCM and rekey model
- LS-016 manifest/file offer MVP
- LS-017 bounded chunk stream/credits
- LS-018 staged writer/SHA-256/atomic commit

Demo: 0 B/1 B/10 GiB synthetic files transfer with receiver digest and no whole-file memory growth.

## Sprint 5 · 28 Sep–9 Oct — Vertical slice hardening

- LS-019 completion receipt/error mapping
- LS-020 crash/kill/integrity/fuzz tests
- LS-021 Flutter send/incoming/progress/completed/error flow
- protocol/security vertical-slice review and fixes

Demo: desktop app manual connect → SAS → transfer → verified completion; crash never exposes final partial file.

## Sprint 6 · 12–23 Oct — LAN discovery

- LS-022 mDNS privacy-preserving provider
- LS-023 UDP fallback/manual IP/endpoint planner
- LS-024 IPv4/IPv6/multi-interface tests
- Home/Discover UI permissions and diagnostics

Demo: devices appear on normal dual-stack LAN; multicast-disabled manual connection; rotating advertisement ID capture.

## Sprint 7 · 26 Oct–6 Nov — Batch and control

- LS-025 batch scheduler/parallel streams/fairness
- LS-026 pause/cancel/idempotent command sequence
- LS-027 transfer persistence/checkpoints baseline
- LS-028 desktop notifications/background lifecycle baseline

Demo: batch transfer pauses/cancels safely under network loss; active state survives UI restart.

## Sprint 8 · 9–20 Nov — Android vertical slice

- LS-029 Android keystore/scoped storage/foreground service
- LS-030 Android FFI/package pipeline
- mobile Home/Incoming/Progress/Error semantics
- physical-device Wi-Fi/battery smoke

Demo: Windows↔Android encrypted file batch with notification actions and exact hashes.

## Sprint 9 · 23 Nov–4 Dec — Four-platform alpha

- LS-031 Windows/macOS/Linux packaging/signing rehearsal
- LS-032 four-platform E2E matrix
- LS-033 alpha diagnostics/privacy/accessibility pass
- triage all S0/S1/S2 alpha blockers

Demo: signed nightly artifacts and documented alpha installation on four platforms.

## Buffer · 7–18 Dec — Stability only

No scope additions. Flaky-test elimination, dependency/CI hardening, alpha feedback, docs, release rehearsal. Freeze 19 Dec–3 Jan except critical security response.

## Sprint 10 · 4–15 Jan 2027 — Folder manifest/path safety

- LS-034 paged folder scanner/manifest
- LS-035 cross-platform path/collision engine
- empty directories/100k item corpus/symlink policy

Demo: safe folder reproduction on NTFS/APFS/ext4; traversal/reserved/collision corpus contained.

## Sprint 11 · 18–29 Jan — Persistent resume

- LS-036 range ledger codec and crash checkpoints
- LS-037 authenticated resume negotiation
- LS-038 startup staging reconciliation

Demo: 100 random process/network kills resume exact output with bounded retransmission.

## Sprint 12 · 1–12 Feb — Transport resilience/performance

- LS-039 TLS/TCP fallback and connection planner
- LS-040 adaptive chunk/stream controller
- LS-041 bandwidth limiter/backpressure/performance dashboard

Demo: QUIC-blocked fallback; interface change resume; throughput/memory targets reported.

## Sprint 13 · 15–26 Feb — History, settings, accessibility

- LS-042 history/search/filter/export/redaction
- LS-043 settings/effective managed policy/trusted device pages
- LS-044 design system/accessibility/RTL golden completion

Demo: all requested core screens; keyboard/screen-reader receive flow; redacted export.

## Sprint 14 · 1–12 Mar — QR and scoped trust

- LS-045 one-time QR invitation/deep-link/camera flow
- LS-046 auto-accept policy and identity-change quarantine
- replay/rate/MITM usability testing

Demo: offline QR pairing, expiry/replay rejection, key-change blocks auto-accept.

## Sprint 15 · 15–26 Mar — Compression and clipboard

- LS-047 negotiated zstd heuristics/resource limits
- LS-048 clipboard text/image/URL explicit sharing
- side-channel, dangerous URL, no-persistence tests

Demo: compressible corpus improves throughput; video skips; URL never auto-opens.

## Sprint 16 · 29 Mar–9 Apr — Preview and diagnostics

- LS-049 sandboxed bounded preview adapters
- LS-050 structured logs/diagnostic export
- LS-051 notification privacy/actions

Demo: malformed preview corpus contained; strict export passes secret scanner.

## Sprint 17 · 12–23 Apr — Beta freeze

- LS-052 updater/TUF-style metadata and release signing
- LS-053 EN/ID localization + pseudolocale/RTL
- LS-054 beta acceptance/ASVS/MASVS evidence
- feature freeze and audit handoff

Demo: signed beta artifact + SBOM/provenance/update simulation; complete acceptance evidence.

## Sprint 18 · 26 Apr–7 May — Audit support

No unaudited feature changes. Reproduce findings, add regression tests, prioritize remediation; 72-hour soak preparation and store canary setup.

## Sprint 19 · 10–21 May — Audit remediation

Critical/high findings first; protocol wire changes only with auditor/architecture approval and version impact. Run full interop/security matrix.

## Sprint 20 · 24 May–4 Jun — Release candidate 1

- artifact-level four-platform E2E;
- reproducibility/SBOM/provenance/signature checks;
- accessibility/localization/documentation task testing;
- incident/rollback exercise.

## Sprint 21 · 7–18 Jun — RC stabilization

Independent retest, performance/chaos/soak, zero S0/S1, known-issues review, immutable artifact candidate.

## Sprint 22 · 21 Jun–2 Jul — 1.0 staged launch

5% canary → 25% → 100% as evidence allows, daily triage, patch branch readiness, final docs and retrospective.

## Sprint metrics

Track cycle time, escaped defects, flaky rate, security finding age, test/coverage/mutation trend, protocol compatibility, performance budgets, accessibility defects, and scope burn-up. Do not use lines of code, individual velocity comparisons, or invasive user telemetry.

---

# 18. GitHub Issues Backlog

This is an import-ready backlog specification. Convert IDs to repository issues while preserving acceptance criteria, labels, milestone, dependencies, and security reviewers. Estimates are ideal engineering days and are planning inputs, not commitments.

## Labels

- Type: `epic`, `feature`, `security`, `quality`, `docs`, `devops`, `design`
- Area: `area:core`, `protocol`, `crypto`, `network`, `storage`, `flutter`, `android`, `desktop`, `release`
- Priority: `P0`, `P1`, `P2`
- Risk: `risk:critical`, `risk:high`
- Needs: `needs:adr`, `needs:security-review`, `needs:ux`, `needs:benchmark`

## Foundation (M0)

### LS-001 — Establish repository governance and protected delivery
**Labels:** `devops P0 risk:high` · **Estimate:** 3d  
**Acceptance:** CODEOWNERS/DCO/PR/RFC/security templates; protected main/merge queue/signed tags; least-privilege environment model documented; public security advisory channel tested.

### LS-002 — Create pinned Rust/Flutter monorepo and developer commands
**Labels:** `feature area:core P0` · **Estimate:** 5d · **Depends:** LS-001  
**Acceptance:** folder boundaries match architecture; exact toolchain/lockfiles; clean doctor/bootstrap on Win/macOS/Linux; `just fmt lint test`; unsafe denied by default.

### LS-003 — Deterministic protobuf, FRB, localization and token codegen
**Labels:** `feature protocol flutter P0` · **Estimate:** 5d · **Depends:** LS-002  
**Acceptance:** one command regenerates all outputs; CI dirty-diff check; generated files isolated; same output on three desktop OSs.

### LS-004 — Implement pull-request quality/security workflows
**Labels:** `devops quality P0` · **Estimate:** 5d · **Depends:** LS-002  
**Acceptance:** format/lint/test/docs/coverage/contracts/dependency/license/secret checks; action SHAs pinned; fork PR receives no secrets; required gate documented.

### LS-005 — Implement pure transfer domain/state/error model
**Labels:** `feature area:core P0` · **Estimate:** 6d  
**Acceptance:** exact states/transitions/invariants; idempotent terminal actions; typed stable errors/retry; fake clock/entropy; property and mutation tests.

### LS-006 — Freeze bounded frame and canonical transcript format
**Labels:** `protocol security P0 risk:critical needs:adr needs:security-review` · **Estimate:** 8d  
**Acceptance:** canonical bytes specified; role/version/capability/limit/TLS binding included; length/count limits before allocation; valid/invalid golden fixtures; two security approvals.

### LS-007 — Build SQLx migration and repository skeleton
**Labels:** `storage P0 security` · **Estimate:** 6d  
**Acceptance:** migration 0001, WAL/foreign keys/runtime PRAGMAs, encrypted envelope API, transfer transaction tests, newer-schema refusal, no per-chunk rows.

### LS-008 — Turn threat model into tracked security requirements
**Labels:** `security P0 risk:critical` · **Estimate:** 4d  
**Acceptance:** assets/adversaries/trust boundaries/misuse cases assigned; ASVS/MASVS mapping; release blockers and evidence owner; review cadence.

### LS-009 — Create test, fuzz, property and benchmark harnesses
**Labels:** `quality security P0` · **Estimate:** 6d  
**Acceptance:** synthetic corpus, proptest, cargo-fuzz smoke, Criterion baseline, network shim, coverage reporting; no real user data.

### LS-010 — Generate typed cancellable FFI facade/event stream
**Labels:** `area:core flutter P0` · **Estimate:** 6d · **Depends:** LS-003, LS-005  
**Acceptance:** immutable DTOs, operation IDs/cancel, typed errors, panic containment, event cursor/coalescing, synthetic Flutter integration.

## Secure vertical slice (M1)

### LS-011 — Device identity and secure-store ports/adapters
**Labels:** `crypto security P0 risk:critical` · **Estimate:** 8d  
**Acceptance:** Ed25519 creation/sign/fingerprint; OS adapter contract and test key store; no key serialization/logging/export; key change/rotation states.

### LS-012 — QUIC/TLS 1.3 transport adapter
**Labels:** `network protocol P0 risk:high` · **Estimate:** 8d  
**Acceptance:** ALPN, TLS 1.3 only, pre-auth state/limits, control/data stream abstraction, cancellation/timeouts, TLS exporter/cert SPKI available to transcript.

### LS-013 — Implement authenticated ephemeral handshake and vectors
**Labels:** `crypto protocol security P0 risk:critical needs:security-review` · **Estimate:** 10d · **Depends:** LS-006, LS-011, LS-012  
**Acceptance:** X25519 all-zero rejection, Ed25519 signatures, HKDF labels, QR/no-PSK vectors, SAS derivation, MITM/replay/downgrade tests, external reviewer sign-off for alpha.

### LS-014 — Implement accessible SAS pairing UX/state
**Labels:** `flutter design security P0 needs:ux` · **Estimate:** 5d · **Depends:** LS-010, LS-013  
**Acceptance:** word/digit comparison, expiry/reject, full fingerprint disclosure, screen-reader grouping, keyboard/focus, no trust before explicit confirm.

### LS-015 — AES-256-GCM application record protection
**Labels:** `crypto protocol P0 risk:critical` · **Estimate:** 8d · **Depends:** LS-013  
**Acceptance:** per-role/stream/epoch keys, monotonic nonce, hard rekey, AAD, auth-failure close, KAT/invalid vectors, uniqueness property test.

### LS-016 — Single-file offer and manifest
**Labels:** `protocol storage P0` · **Estimate:** 5d · **Depends:** LS-015  
**Acceptance:** encrypted summary, explicit accept/reject, safe relative name, source identity, expected size/SHA-256, capacity/policy checks.

### LS-017 — Bounded chunk stream and receiver credits
**Labels:** `network area:core P0 needs:benchmark` · **Estimate:** 8d · **Depends:** LS-015, LS-016  
**Acceptance:** streaming no whole-file allocation; checked offsets/length; bounded in-flight memory; backpressure; 64 KiB–4 MiB support; cancellation.

### LS-018 — Staged writer, final SHA-256 and atomic commit
**Labels:** `storage security P0 risk:critical` · **Estimate:** 9d · **Depends:** LS-017  
**Acceptance:** random owner-only staging; rooted path; digest/fsync/rename; crash reconciliation; never final partial; NTFS/APFS/ext4 tests.

### LS-019 — Completion receipt and typed end-to-end errors
**Labels:** `protocol area:core P0` · **Estimate:** 4d · **Depends:** LS-018  
**Acceptance:** sender complete only after authenticated committed receipt; stable safe codes; received/verified/committed progress.

### LS-020 — Vertical-slice adversarial/crash/fuzz suite
**Labels:** `quality security P0 risk:critical` · **Estimate:** 8d · **Depends:** LS-019  
**Acceptance:** MITM/replay/downgrade/length/AEAD/path/process-kill corpus; 0 B/1 B/4 GiB+ exact transfer; no unbounded growth.

### LS-021 — Flutter single-file send/receive screens
**Labels:** `flutter design P0` · **Estimate:** 8d · **Depends:** LS-010, LS-019  
**Acceptance:** composer/incoming/progress/completed/error; core-authoritative actions; light/dark/responsive/keyboard/semantics; no fake completion.

## LAN alpha (M2)

### LS-022 — Privacy-preserving mDNS discovery
**Labels:** `network security P0` · **Estimate:** 8d  
**Acceptance:** minimal rotating advertisement, interface lifecycle, Bonjour/Zeroconf adapters, TTL/expiry, no name/key/file metadata, malformed TXT fuzz.

### LS-023 — UDP fallback, manual IP, connection planner
**Labels:** `network security P0` · **Estimate:** 8d · **Depends:** LS-022  
**Acceptance:** 512-byte local-only/rate/jitter/amplification controls; manual IPv4/IPv6/scope; endpoint ranking and cancel losers.

### LS-024 — IPv4/IPv6 multi-interface discovery lab
**Labels:** `quality network P0` · **Estimate:** 6d · **Depends:** LS-022, LS-023  
**Acceptance:** dual-stack/VPN/virtual/interface-change/multicast-blocked cases; p50/p95 report and redacted diagnostics.

### LS-025 — Batch/parallel fair transfer scheduler
**Labels:** `area:core network P0 needs:benchmark` · **Estimate:** 9d  
**Acceptance:** batches, 2 items/4 streams default, fairness, receiver credits, memory bound, aggregate/per-item progress.

### LS-026 — Pause, cancel and retry commands
**Labels:** `area:core protocol P0` · **Estimate:** 6d · **Depends:** LS-025  
**Acceptance:** monotonic command IDs/idempotency; safe checkpoint/drain; cancel cleanup policy; retry budget/jitter; race property tests.

### LS-027 — Transfer persistence and startup recovery baseline
**Labels:** `storage P0` · **Estimate:** 7d · **Depends:** LS-007, LS-026  
**Acceptance:** state/checkpoint transactions, event coalescing, restart snapshot, orphan staging detection, disk-full/DB-busy behavior.

### LS-028 — Desktop background lifecycle and notifications
**Labels:** `desktop flutter P0` · **Estimate:** 6d  
**Acceptance:** Windows/macOS/Linux notifications and privacy; UI close/minimize behavior; no accept bypass; destination action via safe OS API.

### LS-029 — Android secure platform adapters
**Labels:** `android security P0 risk:high` · **Estimate:** 12d  
**Acceptance:** Keystore, scoped picker/storage, foreground service, notification controls, contextual permissions, process-death checkpoint, exported components audit.

### LS-030 — Android FFI/build/package smoke pipeline
**Labels:** `android devops P0` · **Estimate:** 8d · **Depends:** LS-002, LS-010, LS-029  
**Acceptance:** ABI matrix, reproducible native libs, emulator/physical smoke, AAB/APK signing rehearsal, SBOM includes native/Dart dependencies.

### LS-031 — Desktop packaging/signing rehearsal
**Labels:** `desktop release P0 risk:high` · **Estimate:** 9d  
**Acceptance:** MSIX, notarized DMG, Flatpak/AppImage candidates; permissions/uninstall; synthetic artifact tests; no release keys in PR.

### LS-032 — Four-platform alpha E2E matrix
**Labels:** `quality P0` · **Estimate:** 8d · **Depends:** LS-024–LS-031  
**Acceptance:** every launch platform sends/receives with every other representative; exact hashes, notification, cancel/pause, known issues.

### LS-033 — Alpha privacy/accessibility/diagnostics gate
**Labels:** `quality security design P0` · **Estimate:** 5d  
**Acceptance:** default no analytics call; redaction scan; keyboard/screen-reader critical path; privacy copy matches network captures.

## Reliability and beta (M3–M4)

### LS-034 — Paged folder manifest and stable scanner
**Labels:** `storage protocol P0 risk:high` · **Estimate:** 12d  
**Acceptance:** streaming pages, 1M entry bound tests, empty dirs, source mutation, symlink/default metadata policy, deterministic digest.

### LS-035 — Cross-platform safe path and collision engine
**Labels:** `storage security P0 risk:critical` · **Estimate:** 12d · **Depends:** LS-034  
**Acceptance:** capability-rooted joins; traversal/reparse/reserved/ADS/case/Unicode/long path corpus; ask/rename/skip/replace; no root escape.

### LS-036 — Versioned compact resume range ledger
**Labels:** `storage area:core P0` · **Estimate:** 9d  
**Acceptance:** sorted range invariants; sparse/dense codec; million-range benchmark; corruption detection; optimistic checkpoint sequence.

### LS-037 — Peer-bound authenticated resume protocol
**Labels:** `protocol security P0 risk:high` · **Estimate:** 10d · **Depends:** LS-036  
**Acceptance:** same peer/direction/manifest/policy, new traffic keys, paged missing ranges, source revalidation, duplicate idempotency.

### LS-038 — Crash/staging reconciliation and resume E2E
**Labels:** `storage quality P0` · **Estimate:** 8d · **Depends:** LS-035–LS-037  
**Acceptance:** 100 random kills exact output; bounded retransmit; DB-after-rename repair; user cleanup/recovery.

### LS-039 — TLS/TCP fallback and interface recovery
**Labels:** `network security P0` · **Estimate:** 9d  
**Acceptance:** QUIC timeout starts TLS1.3 TCP without auth downgrade; fallback transcript-bound; network-switch resume; half-open handling.

### LS-040 — Adaptive chunks/parallelism controller
**Labels:** `network performance P1 needs:benchmark` · **Estimate:** 9d  
**Acceptance:** EWMA and resource hints bounded; no oscillation/starvation; reference throughput/memory/thermal report; safe static fallback.

### LS-041 — Bandwidth limiter and performance budgets
**Labels:** `performance area:core P1` · **Estimate:** 6d  
**Acceptance:** global/per-transfer token bucket, precise enough under parallelism, UI setting, benchmark regression gate.

### LS-042 — Privacy-scoped history/search/filter/export
**Labels:** `storage flutter P1 security` · **Estimate:** 8d  
**Acceptance:** pagination/search/filter/stats/retention; CSV/JSON redaction preview; delete never deletes destinations; encrypted fields.

### LS-043 — Settings, trusted devices and managed precedence
**Labels:** `flutter area:core security P1` · **Estimate:** 9d  
**Acceptance:** safety>managed>user>negotiated>adaptive; revision conflicts; revoke/favorite; transfer/theme/language/bandwidth/notifications/logs/dev mode.

### LS-044 — Complete design system and accessibility matrix
**Labels:** `design flutter quality P0` · **Estimate:** 12d  
**Acceptance:** every requested screen/component; light/dark/high contrast; keyboard/focus/semantics; 200% text; RTL/pseudolocale goldens; WCAG 2.2 AA review.

### LS-045 — One-time QR pairing and manual alternative
**Labels:** `crypto flutter security P0 risk:high` · **Estimate:** 9d  
**Acceptance:** 256-bit secret, ≤5 min/one use, expected fingerprint, no logs/clipboard/history, camera/deep-link hardening, expiry/replay tests.

### LS-046 — Scoped auto-accept and identity-change quarantine
**Labels:** `security area:core P1 risk:critical` · **Estimate:** 8d  
**Acceptance:** only trusted full ID; content/size/destination/network/expiry; managed floor; key change blocks; abuse/race tests.

### LS-047 — Negotiated bounded Zstandard compression
**Labels:** `performance protocol security P1 needs:benchmark` · **Estimate:** 8d  
**Acceptance:** eligible heuristic, <5% stop, exact output/ratio/time/memory cap, no secret co-compression, corpus benchmarks.

### LS-048 — Explicit clipboard text/image/URL sharing
**Labels:** `feature flutter security P1` · **Estimate:** 8d  
**Acceptance:** no continuous monitor, E2EE/no persistence default, size/type cap, URL scheme/host warning, no auto-open, privacy tests.

### LS-049 — Sandboxed bounded file previews
**Labels:** `feature security P1 risk:high` · **Estimate:** 12d  
**Acceptance:** image/text first; PDF/video only if sandbox qualified; no network/execution; parser dimension/page/time/memory limits; malformed corpus; fallback.

### LS-050 — Structured redacted logs and diagnostic export
**Labels:** `quality security P1` · **Estimate:** 7d  
**Acceptance:** allowlisted fields, rotation/retention, control-char safety, strict/standard export preview, automated secret/path/clipboard scan.

### LS-051 — Native notification privacy and actions
**Labels:** `flutter android desktop security P1` · **Estimate:** 6d  
**Acceptance:** incoming/completed/failed/background, lock-screen privacy, allowed actions from core, OS quiet modes, no new-peer quick accept.

### LS-052 — Signed update metadata and release pipeline
**Labels:** `release security P0 risk:critical` · **Estimate:** 15d  
**Acceptance:** threshold/offline root model, freshness/rollback protection, platform signing/notarization, SBOM/provenance/checksums/Sigstore, two-person promote, incident drill.

### LS-053 — English/Indonesian localization and RTL readiness
**Labels:** `flutter docs P1` · **Estimate:** 7d  
**Acceptance:** ICU strings/plurals/units, glossary/context, EN/ID review, Arabic pseudolocale layout, no embedded image text.

### LS-054 — Beta acceptance and ASVS/MASVS evidence
**Labels:** `quality security docs P0` · **Estimate:** 10d  
**Acceptance:** PRD acceptance traceability, ASVS/MASVS controls/evidence, protocol freeze package, zero S0/S1, audit-ready artifacts.

## Post-1.0 candidates (P2, not launch blockers)

- LS-055 Android Wi‑Fi Direct qualification.
- LS-056 Optional Bluetooth discovery only.
- LS-057 Self-hosted rendezvous/STUN/TURN WAN mode.
- LS-058 Browser WebRTC client/capability subset.
- LS-059 iOS platform client.
- LS-060 Trust-scoped privacy-preserving dedupe.
- LS-061 GPU compression experiment with strict benchmark/battery gate.
- LS-062 Delete-after-send safe/trash-first policy.
- LS-063 rust-libp2p rendezvous/relay adapter evaluation.

Each P2 begins with a separate PRD, threat model, measurable success target, maintenance owner, and proof it cannot weaken core LAN behavior.

---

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

---

# 20. Complete Implementation Plan

## 20.1 Outcome

Deliver an audited, signed LatticeSend 1.0 for Windows, macOS, Linux, and Android that performs authenticated, E2EE, crash-resumable LAN file/folder transfers with no central payload storage. This plan converts the approved product/protocol/contracts into increments that always preserve a demonstrable vertical slice.

## 20.2 Workstreams

| Workstream | Lead | Responsibilities |
|---|---|---|
| Product/design | PM + Product Designer | scope, flows, content, usability, roadmap |
| Domain/protocol | Principal Architect + Rust Lead | state, wire contracts, compatibility, review |
| Security | Security Engineer | threat model, crypto wrapper, supply chain, audit |
| Transport/discovery | Rust Network Engineers | QUIC/TCP/WebRTC boundary, mDNS/UDP, chaos/perf |
| Storage/content | Rust/Platform Engineer | manifests, paths, staging, resume, SQLite |
| Client/UI | Flutter Engineers | MVVM, FFI, design system, screens, accessibility/l10n |
| Platform | Mobile/Desktop Engineer | keystore, files, notifications, background, packaging |
| QA | QA Lead + automation | test architecture, matrices, lab, release evidence |
| DevOps/release | DevOps/Release Engineer | CI, signing, SBOM/provenance, distribution, optional services |
| Docs/community | shared/technical writer | guides, contribution, release/support |

## 20.3 Build sequence and dependencies

```mermaid
flowchart LR
  GOV[Governance/toolchains] --> DOMAIN[Domain state/errors/ports]
  GOV --> CONTRACT[Proto/API/DB/token codegen]
  DOMAIN & CONTRACT --> HARNESS[Test/fuzz/benchmark harness]
  DOMAIN --> ID[Identity/trust]
  CONTRACT --> CODEC[Bounded frame codec]
  ID & CODEC --> HS[Authenticated handshake + vectors]
  HS --> RECORD[App E2EE records]
  RECORD --> ONE[Single-file vertical slice]
  ONE --> DISC[LAN discovery]
  ONE --> DB[Persistence/checkpoints]
  ONE --> UI[Flutter transfer flow]
  DISC & DB & UI --> ALPHA[Four-platform alpha]
  ALPHA --> FOLDER[Folder/path engine]
  ALPHA --> RESUME[Persistent resume]
  FOLDER & RESUME --> RELIABILITY[Chaos/performance hardening]
  RELIABILITY --> BETA[QR/settings/history/clipboard/preview]
  BETA --> AUDIT[Freeze + external audit]
  AUDIT --> RC[Signed reproducible RC]
  RC --> GA[Staged 1.0]
```

Critical path: transcript/canonical encoding → secure records → staging/integrity → persistent resume → cross-platform path safety → audit remediation → signed RC. Keep experimental WAN/browser work off this path.

## 20.4 Phase 0 — Mobilize (week 0)

1. Approve provisional name policy and reserve non-production IDs; begin legal clearance.
2. Assign owners/CODEOWNERS, security contact, release manager, audit vendor shortlist.
3. Convert `docs/18-github-issues.md` into repository issues/milestones/projects.
4. Establish protected `main`, merge queue, DCO, signed tags, security advisory channel.
5. Approve supported OS baseline/reference hardware and budget for devices/signing/audit.

Deliverable: charter, staffing, risk register, repository governance. No production code before owners and security reporting exist.

## 20.5 Phase 1 — Engineering foundation

1. Create Cargo workspace and Flutter app/package monorepo exactly within dependency rules.
2. Pin Rust/Flutter/protoc/Buf/SQLx/tooling; commit lockfiles and toolchain manifests.
3. Implement `just doctor/bootstrap/generate/fmt/lint/test` without network surprises after bootstrap.
4. Generate protobuf, FFI, design tokens, localization; enforce clean codegen diff.
5. Implement domain transfer state, typed IDs, size/range checked arithmetic, errors, clocks/entropy ports.
6. Create SQLite adapter/migration runner and synthetic repository tests.
7. Add quality/security CI, coverage, fuzz smoke, contract checks.

Exit: deterministic clean build/test on three desktop OSs, typed synthetic event reaches Flutter, architecture import rules enforced.

## 20.6 Phase 2 — Secure protocol vertical slice

1. Freeze canonical transcript format and certificate/TLS exporter binding with security review.
2. Implement identity store adapters beginning with test key store, then OS key stores.
3. Implement QUIC secure transport adapter and pre-auth resource/rate limits.
4. Implement X25519/Ed25519/HKDF handshake through audited libraries; publish KAT vectors.
5. Implement per-stream AES-256-GCM record layer, nonce/rekey assertions, invalid vector corpus.
6. Implement offer/accept, one file manifest, chunk credit, staged writer, full SHA-256, atomic commit and receipt.
7. Add MITM/replay/downgrade/AEAD/path/crash tests and continuous fuzzing.
8. Connect minimal Flutter SAS/incoming/progress/completion UI via cancellable FFI.

Exit: security-reviewed desktop vertical slice and protocol fixtures. Do not add folders/compression before this is stable.

## 20.7 Phase 3 — LAN alpha and platformization

1. Implement discovery aggregator, mDNS rotating records, UDP fallback, manual IP, endpoint dedupe/ranking.
2. Add batch scheduler, bounded parallel streams, pause/cancel/idempotent commands.
3. Persist transfers/events/checkpoints and startup reconciliation.
4. Implement platform adapters: keystore, picker/capabilities, staging/commit, notification, network/power state.
5. Build responsive UI Home/Discover/Composer/Incoming/Progress/Complete/Error.
6. Package Windows/macOS/Linux; implement Android foreground service/keystore/scoped storage/FFI.
7. Run four-platform lab and publish signed nightlies with known limitations.

Exit: no S0/S1, normal-LAN discovery/transfer acceptance, alpha privacy/accessibility audit.

## 20.8 Phase 4 — Reliability and full folders

1. Build streaming/paged scanner with source identity and tree limits.
2. Define portable path profile; implement destination-specific collision simulation and directory-handle-rooted writes.
3. Implement versioned compressed range ledger, durable checkpoint, peer-bound resume plan and new-session rekey.
4. Implement TCP/TLS fallback, interface-change reconnect, backoff/jitter, scheduler fairness.
5. Add adaptive chunk/parallel controller, CPU pool, bandwidth limiter, memory-map/buffer fast paths.
6. Exercise disk-full, permission, file lock, source mutation, removable media, sleep/reboot.
7. Build History/Settings/Trusted/Logs/About and requested responsive screens/components.

Exit: 100 random-kill resume, 100k-file/100+ GB corpus, platform path corpus, throughput/memory/accessibility gates.

## 20.9 Phase 5 — Beta scope

1. Implement one-time QR invitations and manual alternative; deep-link/camera hardening.
2. Add scoped auto-accept and identity-key-change quarantine.
3. Add Zstandard capability with heuristics and decompression limits.
4. Add explicit clipboard text/image/URL and dangerous-scheme controls.
5. Add previews one parser/format at a time behind qualification flags; safely degrade unsupported formats.
6. Complete history export, redacted diagnostics, lock-screen notifications, EN/ID, pseudolocale/RTL.
7. Implement update metadata/client and artifact signing/provenance pipeline.
8. Freeze 1.0 protocol; generate ASVS/MASVS evidence; hand off to audit.

If preview/Wi-Fi Direct/GPU/dedupe risks gates, remove from 1.0 rather than weaken controls.

## 20.10 Phase 6 — Verification, audit, and release

1. External protocol/crypto architecture review and application penetration test.
2. Convert every finding into regression test before fix; retest externally.
3. Full current↔previous interop; four-platform signed artifact E2E; 72-hour soak.
4. Dedicated-hardware performance/battery and accessibility/manual localization matrix.
5. Build once in protected environment; sign, SBOM, provenance, checksums; compare reproducibility.
6. Exercise updater rollback/freeze, signing-key incident, relay outage (if any), support/diagnostic runbooks.
7. Promote identical digest canary → stable; daily launch triage and patch readiness.

## 20.11 Interfaces to implement first

### Domain

- `TransferAggregate::handle(command) -> events`
- `TrustPolicy::evaluate(context) -> decision`
- `RangeSet::{insert,missing,encode,decode}`
- `SafeRelativePath::parse` and platform `DestinationPlan`

### Ports

- identity/trust repositories;
- secure channel and connection planner;
- discovery provider;
- manifest source and chunk reader/writer;
- transfer repository and checkpoint transaction;
- filesystem capability, key store, notifications, power/network advisor.

Mock these ports early so UI, protocol and persistence proceed in parallel without duplicating domain rules.

## 20.12 RACI for high-risk decisions

| Decision | A | R | C | I |
|---|---|---|---|---|
| Protocol/compatibility | Principal Architect | Protocol Lead | Security, QA, client | PM/community |
| Crypto/key schedule | Security Lead | Rust Security Engineer | external reviewer, architect | all engineers |
| 1.0 scope | Product Lead | PM | Engineering/QA/Security/Design | community |
| Accessibility acceptance | Design Lead | Flutter/QA | users/accessibility reviewer | PM |
| Release signing/go-live | Release Manager | DevOps | Security/QA/Product | community |
| Security incident | Security Lead | incident commander | maintainers/legal/comms | affected users |

## 20.13 Definition of Ready

An issue has user/problem statement, acceptance and abuse cases, dependencies, design/protocol impact, data/permission/privacy, accessibility/localization, test/benchmark needs, estimate/owner. Security-sensitive items have a reviewer before sprint commitment.

## 20.14 Definition of Done

Code/review complete; architecture boundaries pass; unit/property/integration/UI/security tests; coverage/mutation trend; errors/logs/redaction; docs/changelog; localization/semantics; compatibility and migration if relevant; benchmark within budget; no high/critical findings; signed artifact acceptance when release-facing.

## 20.15 Feature flags and rollout

Compile-time flags isolate WebRTC/libp2p/preview/GPU/SQLCipher. Runtime flags are local, versioned, default-safe, and not remote tracking. Experimental protocol capabilities are never advertised by stable builds unless interop/support policy exists. Remove stale flags within two releases.

## 20.16 Risk controls during execution

- Weekly protocol/security review through M1; monthly threat-model delta thereafter.
- Performance baseline begins at single-file slice to avoid late regressions.
- Real platform/filesystem lab begins at alpha, not before release.
- Audit booked by M1 for M4 dates.
- Holiday/buffer protects protocol freeze; no hidden feature work.
- Product scope reduction trigger: any P1 threatens M3/M4 critical path by >1 sprint.
- Stop-the-line for committed corruption, path escape, nonce/key reuse, identity bypass, signing compromise.

## 20.17 Evidence and reporting

Sprint demo records synthetic scenario and acceptance evidence. Release dashboard includes issue burn-up, S0–S3 aging, coverage/mutation/fuzz hours, flaky tests, interop matrix, benchmark deltas, accessibility status, audit findings, artifact digests/provenance. Avoid invasive product telemetry and individual performance metrics.

## 20.18 First 30 days checklist

- [ ] Name/package namespace/legal process opened.
- [ ] Owners, security contact, protected repo, DCO/CODEOWNERS active.
- [ ] Toolchains/lockfiles/monorepo/codegen reproducible on 3 desktop OSs.
- [ ] Domain state/error/range types and import rules tested.
- [ ] Protocol canonical transcript review scheduled and vector format chosen.
- [ ] SQLite migration and encrypted-envelope spike complete.
- [ ] Flutter app shell/design tokens/semantics baseline visible.
- [ ] CI quality/security/contracts and fuzz harness active.
- [ ] Reference devices/network lab and benchmark methodology approved.
- [ ] External audit vendor/date/budget tentatively reserved.

## 20.19 What “production-ready” means here

Not merely compiling: supported-platform behavior is tested; protocol and cryptography are independently reviewed; data is staged/verified/atomic; resume survives real failures; UI is accessible/localized; default privacy is accurate; builds are signed/attested/reproducible as documented; incidents/rollback/support have owners; and no central service is required for core LAN transfer.

---

