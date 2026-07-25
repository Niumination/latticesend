# Standards and Technology References

Baseline reviewed 22 July 2026. Dependency versions remain lockfile-pinned and are requalified; this list is not permission to float production builds.

## Toolchains

- Flutter 3.44.6 release: https://github.com/flutter/flutter/releases/tag/3.44.6
- Flutter 3.44.0 release notes: https://docs.flutter.dev/release/release-notes/release-notes-3.44.0
- Flutter SDK archive: https://docs.flutter.dev/release/archive
- Rust 1.97.1 announcement: https://blog.rust-lang.org/2026/07/16/Rust-1.97.1/
- Rust installation/toolchain management: https://rust-lang.org/tools/install/

## Network and protocol

- TLS 1.3, RFC 8446: https://www.rfc-editor.org/rfc/rfc8446
- QUIC transport, RFC 9000: https://www.rfc-editor.org/rfc/rfc9000
- QUIC TLS, RFC 9001: https://www.rfc-editor.org/rfc/rfc9001
- mDNS, RFC 6762: https://www.rfc-editor.org/rfc/rfc6762
- DNS-SD, RFC 6763: https://www.rfc-editor.org/rfc/rfc6763
- STUN, RFC 8489: https://www.rfc-editor.org/rfc/rfc8489
- TURN, RFC 8656: https://www.rfc-editor.org/rfc/rfc8656
- WebRTC protocols: https://www.w3.org/TR/webrtc/

## Cryptography

- X25519/X448, RFC 7748: https://www.rfc-editor.org/rfc/rfc7748
- Ed25519/EdDSA, RFC 8032: https://www.rfc-editor.org/rfc/rfc8032
- HKDF, RFC 5869: https://www.rfc-editor.org/rfc/rfc5869
- AEAD interface, RFC 5116: https://www.rfc-editor.org/rfc/rfc5116
- NIST GCM, SP 800-38D: https://csrc.nist.gov/pubs/sp/800/38/d/final
- SHA-2, FIPS 180-4: https://csrc.nist.gov/pubs/fips/180-4/upd1/final

## Security, privacy, accessibility

- OWASP ASVS 5.0 project/release: https://owasp.org/www-project-application-security-verification-standard/
- OWASP MASVS 2.1 release: https://mas.owasp.org/news/2024/01/18/masvs-v210-release--masvs-privacy/
- WCAG 2.2 W3C Recommendation: https://www.w3.org/TR/WCAG22/
- SLSA: https://slsa.dev/
- Sigstore: https://www.sigstore.dev/
- CycloneDX: https://cyclonedx.org/
- TUF: https://theupdateframework.io/

## Data/platform

- SQLite WAL: https://www.sqlite.org/wal.html
- SQLite security: https://www.sqlite.org/security.html
- Material 3: https://m3.material.io/

## Research/review note

The protocol design is an implementation proposal and must be independently reviewed. Standards references do not make a bespoke composition safe automatically; exact transcript encoding, key schedule, certificate binding, nonce/rekey construction, and test vectors are release gates.
