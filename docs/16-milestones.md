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
