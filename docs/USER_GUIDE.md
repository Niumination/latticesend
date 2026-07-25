# User Guide

> This guide describes the planned stable behavior. The current repository is a specification package and has no completed binary yet.

## First transfer

1. Install LatticeSend on both devices from a verified source.
2. Connect them to the same private Wi‑Fi, hotspot, or Ethernet network.
3. Open LatticeSend. Nearby devices appear automatically when the network allows discovery.
4. Choose files/folder, select the destination device, and verify the new peer by matching the words/digits on both screens or scanning its QR.
5. On the receiver, review sender, item count, size, destination, and free space; choose **Accept and save**.
6. Completion means the receiver verified SHA‑256 and committed the files—not merely that the sender finished uploading bytes.

## Pair by QR

Open **Pair device → Show my code** on one device and **Scan a code** on the other. Keep the code private; it is a short-lived one-time secret. Compare the displayed words if asked. A changed identity always requires re-pairing.

## If a device is not visible

Use **Manual connect** with the local IP/host, or QR pairing. Ensure both devices are on the same network and the firewall permits the app on private networks. Guest/client-isolated Wi‑Fi may prevent direct connection.

## Pause and resume

Pause waits for a safe checkpoint. If Wi‑Fi drops, the app keeps verified partial data and reconnects with the same authenticated peer. Source files must remain unchanged. If the app/device restarts, open the transfer and choose Resume.

## Files and folders

Folder structure and empty directories are preserved where supported. Unsafe paths, device files, and symlinks are skipped by default. Some ownership/ACL/extended metadata is not portable. Existing-name behavior is Ask/Rename/Skip/Replace according to your selection.

## Clipboard and URLs

Clipboard sharing is explicit; continuous monitoring is off. Review a URL host/scheme before opening. Received content is not opened automatically.

## Trusted devices and auto-accept

Trust pins a cryptographic device identity, not its name. Auto-accept is only available as a narrow rule for a trusted device, content type, size limit, destination, network class, and expiry. Revoke trust from Settings at any time.

## History and privacy

History is local and can be disabled, pruned, searched, filtered, or exported with redaction. Logs never intentionally contain file contents, clipboard, private keys, QR secrets, or full paths. Lock-screen notification privacy can hide sender/content details.

## LAN and WAN privacy

LAN mode requires no account, Internet, or central service. Optional future WAN mode may use rendezvous/STUN/TURN; those services can observe connection metadata and encrypted packet timing/size, not plaintext content. Direct peers see network addresses unless relay-only privacy mode is used.

## Received-file safety

Encryption and SHA‑256 prove authenticated delivery/integrity, not that a file is malware-free. Open only expected content. LatticeSend never auto-executes received files.
