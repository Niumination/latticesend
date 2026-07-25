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

See [Protocol Design](08-protocol-design.md) and ADR-0003. Required properties:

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
