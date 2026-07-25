# Frequently Asked Questions

## Does LatticeSend upload files to the cloud?
No. LAN transfers move directly between devices. Optional future TURN relays forward only end-to-end encrypted traffic transiently and do not store payloads.

## Does it work without Internet?
Yes for LAN, Ethernet, hotspot, manual IP, QR pairing, transfer, resume, history, and settings. Both devices need a network path to each other.

## Is file size unlimited?
There is no application-imposed cap and the wire protocol uses 64-bit sizes. Actual limits are filesystem/OS APIs, free space, source stability, and the local SQLite representation. Product copy must not imply literal infinity.

## Is it end-to-end encrypted?
The design uses TLS 1.3 plus application E2EE with ephemeral X25519, Ed25519 identity authentication, HKDF-SHA-256, and AES-256-GCM. The protocol must pass independent review before 1.0.

## Why compare words or scan a QR?
A device name can be copied by an attacker. SAS/QR binds the connection to cryptographic identities. A six-digit display is confirmation only, not the secret key.

## Why can a relay still see metadata?
Routing requires observing connection endpoints and packet timing/size. App E2EE hides content and metadata inside records, but cannot eliminate all traffic analysis.

## Why not use Bluetooth for the whole transfer?
Bluetooth can help discovery but is usually slower and less predictable for large payloads. LatticeSend transfers over authenticated Wi‑Fi/Ethernet/QUIC where possible.

## What happens if Wi‑Fi drops?
Verified ranges and staging state are checkpointed. After re-authenticating the same peer, only missing ranges are requested when source and manifest still match.

## Does checksum verification scan for viruses?
No. SHA‑256 confirms bytes match what the authenticated sender offered; it does not determine whether content is safe.

## Can I send folders and symlinks?
Folders and empty directories are supported. Symlinks are skipped by default to prevent escape/alias attacks; a safe metadata-only option may come later.

## Why is Flutter 4 not used immediately?
At the 22 July 2026 baseline, Flutter 4 is not an official stable release. Production targets the latest qualified stable Flutter 3.x (3.44.x baseline) and upgrades only after official release and compatibility testing.

## Why Rust instead of Go?
Rust offers strong memory/concurrency guarantees and fine-grained buffer/FFI control for the shared native engine. Go remains a good option for optional stateless coordination services.

## Is there telemetry?
No analytics/data collection by default. Optional, explicitly consented diagnostics must be aggregated/redacted. Project metrics also come from lab tests and voluntary reports.

## Can the browser discover LAN devices automatically?
Browsers cannot use raw mDNS/UDP or arbitrary filesystem APIs like native apps. Future browser mode uses WebRTC/WebTransport where available and QR/manual/signaling flows.

## Is iOS supported?
It is future-ready in the architecture but not a launch platform. iOS needs specific background, local-network, keychain, and document-picker work.
