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
