# 15. Documentation Plan and Set

## 15.1 Documentation principles

- One canonical source per fact; other pages link rather than fork behavior.
- Version product, protocol, API, schema, security, and compatibility facts together.
- Task-oriented user docs lead with outcomes; reference docs are precise and normative.
- Security/privacy limitations are stated beside claims, not buried.
- Examples use synthetic names/addresses/content and never real secrets.
- English source is plain, translation-friendly, and accessibility checked.

## 15.2 Generated documentation

| Required artifact | File | Audience |
|---|---|---|
| README | [`../README.md`](../README.md) | everyone |
| CONTRIBUTING | [`../CONTRIBUTING.md`](../CONTRIBUTING.md) | contributors |
| ARCHITECTURE | [`ARCHITECTURE.md`](ARCHITECTURE.md) | engineers/reviewers |
| SECURITY | [`../SECURITY.md`](../SECURITY.md) | reporters/users |
| INSTALLATION | [`INSTALLATION.md`](INSTALLATION.md) | users/builders |
| API documentation | [`API.md`](API.md), OpenAPI/protobuf | integrators |
| Developer guide | [`DEVELOPER_GUIDE.md`](DEVELOPER_GUIDE.md) | contributors |
| User guide | [`USER_GUIDE.md`](USER_GUIDE.md) | end users |
| FAQ | [`FAQ.md`](FAQ.md) | users/evaluators |
| Troubleshooting | [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md) | users/support |

Product/technical/backlog documents are indexed in [`00-index.md`](00-index.md).

## 15.3 Documentation information architecture

```text
Get started
  Install → First transfer → Pair safely
Use LatticeSend
  Send → Receive → Resume → Clipboard → History → Settings
Understand privacy
  LAN vs WAN → Trust → Encryption → Metadata → Logs
Troubleshoot
  Discovery → Firewall → Permissions → Disk → Resume → Diagnostics
Contribute
  Bootstrap → Architecture → Protocol/API → Tests → Release
Operate optional services
  Self-host → Hardening → Capacity → Incident/upgrade
Reference
  CLI/API/protocol/schema/error codes/compatibility/changelog
```

## 15.4 Documentation tooling

- Markdown in repository; Mermaid for source diagrams.
- `rustdoc`, `dartdoc`, generated OpenAPI and protobuf reference.
- Link checker, Markdown lint, spelling/terminology lint, code example compilation, Mermaid render smoke.
- Versioned static site generated from release tag; no required third-party trackers/fonts/scripts.
- Offline docs bundled or downloadable; security/update notices signed.
- Screenshot automation at stable UI milestones, with alt text and localization policy.

## 15.5 Ownership and review

- Product owns user claims and scope.
- Architecture owns system/protocol/API consistency.
- Security owns cryptography, trust, privacy, reporting, self-host hardening.
- QA validates procedures on clean supported platforms.
- Localization lead owns source freeze, glossary, translator context, RTL/pseudolocale.
- Every changed user behavior must update docs in the same PR or carry a blocking docs issue.

## 15.6 Versioning and lifecycle

Docs header identifies app/protocol range. Stable site retains current and previous stable; old pages show a prominent banner. Removed/deprecated features include replacement and date. Security corrections may update docs without app release and are signed/announced. Release notes categorize security, breaking/compatibility, fixes, known issues, and checksums/signatures.

## 15.7 Localization

English is canonical; Indonesian is first maintained translation. Use a glossary for “device,” “pair,” “trusted,” “verified,” “resume,” “relay,” and “end-to-end encrypted.” Never translate protocol literals, hashes, CLI flags, error codes, or paths. Translation PRs run placeholder/link/code checks and require a language reviewer.

## 15.8 Documentation acceptance

Before 1.0, a new user on each launch OS must complete install, pair, send, receive, resume, find destination, and export diagnostics using only docs. A new contributor must bootstrap and run unit tests on a clean machine. Every public endpoint/error has reference content. Broken links, stale screenshots, untested commands, and undocumented privacy caveats block release.
