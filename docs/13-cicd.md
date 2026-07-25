# 13. CI/CD

## 13.1 Principles

- Pull requests are untrusted; they never receive signing, store, relay, or production secrets.
- Reusable workflows use least-privilege permissions and production actions are pinned to immutable commit SHAs.
- Builds are deterministic from committed lockfiles and a pinned Flutter/Rust/protoc toolchain.
- Build once, test that artifact, then promote; do not rebuild between candidate and release.
- Every release includes checksums, signatures, SBOM, provenance, licenses, changelog, and protocol/schema compatibility metadata.

The workflow files in [`.github/workflows`](../.github/workflows/) are architecture scaffolds. Action tags MUST be replaced by reviewed full commit SHAs before repository protection marks them production-ready.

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
