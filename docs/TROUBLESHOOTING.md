# Troubleshooting

> Never post private keys, pairing QR, clipboard contents, real files, raw databases, or unredacted packet captures in public issues.

## Device does not appear

1. Confirm both devices are on the same private network/hotspot and LatticeSend is open/discovery enabled.
2. Wait up to the documented p95 discovery time (target 5 s).
3. Check OS local-network/nearby permission and private-network firewall rule.
4. Guest Wi‑Fi/AP client isolation, VPNs, virtual adapters, and disabled multicast may block discovery.
5. Try QR pairing or Manual connect with local IP. IPv6 link-local addresses may require an interface scope.
6. Export a **strictly redacted** diagnostic bundle if it persists.

## Connection starts but fails

- QUIC/UDP may be blocked; the app should try authenticated TLS/TCP fallback.
- Ensure date/time is reasonably correct for invitation/certificate expiry, though transfer timers use monotonic time.
- An identity-change warning is not a network error: verify the other device and re-pair; do not bypass it.
- Version mismatch requires updating one device or using the supported overlap.

## Transfer pauses or retries

The app retains verified ranges. Keep source files unchanged and both apps available. Disable aggressive vendor battery optimization only if Android repeatedly kills foreground transfers. Changing network/interface should trigger reconnect/resume.

## Not enough disk space

Free the required amount or choose another writable destination. Verified staging data remains for resume by default. Cancel/delete partial data only if you no longer need resume. Existing destination files are not deleted.

## Permission denied

Choose a folder through the system picker. On macOS/Flatpak/Android, old access grants may expire or be revoked. Do not run the app as administrator/root. Removable media may have read-only or filesystem restrictions.

## File locked or source changed

Close applications holding exclusive locks. If the sender modified size/content/timestamp during transfer, restart or rescan that item; LatticeSend will not resume against a mismatched source.

## Checksum failed

A final SHA‑256 mismatch means the file is not committed under its final name. Retry once over a stable connection; repeated mismatch is a security/storage warning. Preserve redacted diagnostics and report privately if reproducible.

## Filename/path skipped

The path may be non-UTF-8, reserved on the receiver, too long/deep, collide by case/Unicode normalization, or be a symlink/device file. Use Rename policy or rename at source. LatticeSend never silently writes outside the destination.

## Slow transfer

- Compare Wi‑Fi signal and storage speed; small-file folders are metadata-bound.
- Ethernet is fastest and most stable.
- Compression helps text but is skipped for video/archives.
- Check bandwidth limit, battery/thermal state, VPN, relay status, and whether TCP fallback is active.
- “Sent” may lead “saved” while receiver verifies/writes; completion waits for both.

## Notifications missing

Enable OS notifications and Android foreground-service permission. Check quiet/focus modes. Lock-screen privacy may hide detail without suppressing the alert.

## Safe diagnostics

Open Settings → Logs & diagnostics → Export redacted bundle. Review the contents before sharing. Include app/protocol version, OS, approximate topology, steps, error code, and correlation ID. Use synthetic files to reproduce.
