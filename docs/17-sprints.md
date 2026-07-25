# 17. Sprint Planning

**Cadence:** two weeks, Monday–Friday; planning Monday, async daily, demo/retro Friday. 15% capacity reserved for defects/security/dependency maintenance; no sprint closes with hidden quality debt. Issue IDs refer to [GitHub Issues](18-github-issues.md).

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
