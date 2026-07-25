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
