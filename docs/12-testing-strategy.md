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
