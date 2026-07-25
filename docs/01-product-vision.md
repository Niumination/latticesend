# 1. Product Vision

## Vision statement

**LatticeSend makes moving data between nearby or personally controlled devices feel instant and universal, while keeping the user—not a cloud provider—in control of the bytes and the trust decision.**

## Problem

People routinely move files through email, chat, and cloud drives even when both devices are in the same room. Platform-native experiences are fast but ecosystem-bound; many cross-platform alternatives are inconsistent under network failure, expose too much discovery metadata, cannot reliably resume large folder transfers, or hide relay/privacy behavior.

## Product thesis

A shared Rust transfer core, a native-quality Flutter interface, and a layered transport strategy can provide one predictable experience across Windows, macOS, Linux, and Android. LAN mode must remain useful with no Internet. Optional WAN connectivity may use self-hostable coordination infrastructure, but transfer content is always encrypted end-to-end and never stored centrally.

## Product principles

1. **Three actions to success:** choose content, choose a device, confirm trust.
2. **Private by default:** inbound offers require explicit approval unless a narrowly scoped trusted-device policy says otherwise.
3. **Failure is a state, not data loss:** disconnect, sleep, interface changes, and process restarts lead to resume—not restart.
4. **Progress tells the truth:** separate “sent,” “verified,” and “committed to disk.”
5. **Fast paths never weaken safety:** compression, parallelism, deduplication, and memory mapping are capability-negotiated and bounded.
6. **No lock-in:** open protocol, MIT code, documented contracts, reproducible artifacts, and self-hostable optional services.
7. **Platform respectful:** common interaction model with native conventions for files, windows, notifications, permissions, and accessibility.

## Target outcome

Within 12 months of public alpha, LatticeSend should be a dependable daily tool for mixed-device households, creative teams, developers, schools, and privacy-conscious organizations, with audited protocol version 1 and stable desktop/Android releases.

## Positioning

- **Compared with AirDrop:** cross-platform and open, not tied to one vendor ecosystem.
- **Compared with LAN-only senders:** stronger resume, explicit trust, encrypted metadata, and transport failover.
- **Compared with cloud transfer links:** no content upload or storage dependency.
- **Compared with browser-only P2P:** native filesystem/background integration and very-large-file reliability.

## MVP value proposition

Discover a peer on the same LAN, verify a short authentication string or trusted identity, send files/folders via encrypted QUIC, pause/resume/retry safely, verify SHA-256, and review a privacy-preserving local history.

## Release guardrails

The project will not market “anonymous,” “untraceable,” “zero metadata,” or literal “unlimited” claims. Network peers, routers, relay operators, and operating systems may observe connection metadata. Documentation must explain those boundaries plainly.

## Name and license

“LatticeSend” is a provisional working name. Legal name, app-store identifiers, domains, and trademarks must be cleared before beta. Source code is MIT; third-party dependencies must pass automated license policy and attribution generation.
