# Installation

> This repository currently contains the approved architecture/specification package, not a completed application binary. The commands and package channels below are the implementation/release contract and become active with published builds.

## Supported launch platforms

- Windows 10/11 x64 (ARM64 after qualification)
- macOS supported vendor versions on Apple Silicon and Intel during transition policy
- Linux x64/ARM64 through Flatpak/AppImage, with distro packages as community-supported
- Android supported API range defined at alpha (target the current store/security policy)
- iOS and web are future roadmap platforms

## Verify a release

Download only from the canonical repository/site/store. Every GitHub release will contain:

- platform package;
- `SHA256SUMS`;
- Sigstore signature/bundle;
- SBOM and provenance;
- release notes and compatibility matrix.

Compare SHA-256 before installation and verify signature using the command published in the same signed documentation release. Do not trust a checksum copied from an unrelated mirror.

## Windows

1. Download signed MSIX (preferred) or portable ZIP.
2. Inspect publisher identity and signature before confirming.
3. Install. On first network use, allow LatticeSend only on **Private networks** unless you intentionally need another profile.
4. Choose a receive folder; application metadata remains in the per-user app-data directory.

Enterprise deployment uses signed MSIX policy; do not run as Administrator.

## macOS

1. Download notarized DMG and verify checksum/signature.
2. Drag LatticeSend to Applications.
3. Open it and approve Local Network and folder access only when prompted.
4. Confirm the Developer ID/notarization status if Gatekeeper warns; never bypass quarantine for an unsigned build.

## Linux

Flatpak is preferred for portal/sandbox integration. AppImage is available where FUSE/platform support permits. Distribution packages must publish maintainer/source provenance. Grant only selected-folder access and local-network permission. Install a Secret Service provider for protected identity storage; LatticeSend will show a security warning if secure storage is unavailable.

## Android

Install from the canonical store/F-Droid channel or verify a release APK signature/checksum. Android requests nearby/local-network/storage selection and notification permissions contextually. Active background transfers use a foreground notification. Disable battery optimization only if your device vendor prevents reliable transfers and you understand the battery impact.

## Build from source (implementation phase)

Prerequisites: pinned Flutter stable, Rust stable, `protoc`/Buf, platform compiler SDK, `just`, and package-specific tools. Versions are listed in toolchain files.

```bash
git clone https://example.invalid/latticesend/latticesend.git
cd latticesend
just bootstrap
just generate
just lint
just test
just run-desktop
```

The canonical URL remains a placeholder until project naming/legal setup is complete. Never pipe an unverified bootstrap script into a shell. Build documentation will list reproducibility status and deviations.

## Firewall ports

The final app uses a configurable/default LatticeSend UDP port for QUIC and the same/related TCP port for fallback; mDNS uses the platform standard multicast service. The exact registered/default port is frozen before alpha. Prefer application-specific private-network firewall rules instead of opening broad ranges. Optional WebRTC/TURN follows self-host configuration.

## Uninstall and data

Uninstalling the app does not delete received files. The uninstaller offers to remove local history, settings, trust identity, logs, and recoverable staging files with clear consequences. Deleting identity means other devices will see this device as new and require re-pairing.
