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
