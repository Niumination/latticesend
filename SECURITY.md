# Security Policy

## Supported versions

Until the first stable release, only the latest published prerelease is supported. After 1.0, the current minor and previous minor receive security fixes; protocol compatibility follows the published matrix.

## Private reporting

Use GitHub Security Advisories for the canonical repository, or email the security address published in the signed release metadata. Do **not** include real user files, private keys, or third-party packet captures. Encrypt sensitive reports with the project PGP key published in release artifacts.

Target acknowledgement: 2 business days. Target triage: 5 business days. Critical remediation target: 7 days when feasible. Coordinated disclosure is normally 90 days and may be shortened for active exploitation.

## Scope

In scope: authentication bypass, identity confusion, E2EE failures, nonce/key reuse, path traversal, arbitrary file write/delete, parser memory safety, updater compromise, local IPC privilege issues, relay privacy failures, sensitive logging, and denial of service that violates documented limits.

## Security baseline

- OWASP ASVS 5.0 Level 2 plus selected Level 3 cryptography controls.
- OWASP MASVS 2.1 for Android/iOS.
- Threat model and abuse cases in `docs/11-security-design.md`.
- Memory-safe Rust core with `unsafe_code = "deny"` by default.
- Signed, provenance-attested releases and generated SBOM.
- Independent protocol/crypto audit before 1.0.

## Important privacy boundary

LAN mode needs no central service. Optional rendezvous, STUN, and TURN can observe connection metadata. TURN handles only application-level ciphertext and does not persist content. Peers necessarily learn one another’s network address unless a relay-only privacy mode is selected.
