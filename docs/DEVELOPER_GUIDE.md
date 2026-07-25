# Developer Guide

## 1. Read first

1. [PRD](02-prd.md)
2. [Technical specification](03-technical-specification.md)
3. [Architecture](04-architecture.md)
4. [Protocol](08-protocol-design.md)
5. [Security](11-security-design.md)
6. [Testing](12-testing-strategy.md)
7. [Contributing](../CONTRIBUTING.md)

Protocol/crypto/path/updater changes require an issue/RFC, ADR where architectural, security review, vectors, and compatibility tests.

## 2. Planned toolchain

- Flutter latest qualified stable; version file committed.
- Rust stable 1.97.1 baseline through `rust-toolchain.toml`; documented MSRV.
- Buf/protoc pinned; SQLx tooling pinned.
- `just` as human entry point; scripts remain cross-platform or have PowerShell equivalents.
- Lockfiles are mandatory and dependency updates reviewed.

## 3. Bootstrap contract

```bash
just doctor       # show exact missing tools, no mutation
just bootstrap    # install repository-local tooling where safe
just generate     # protobuf, FRB, tokens, localization
just fmt
just lint
just test
just run-desktop
```

Code generation must be deterministic; CI fails on a dirty diff.

## 4. Architecture rules

- Domain crates import no network, SQL, Flutter, or OS adapter.
- Application layer coordinates ports and transactions.
- Adapters parse/translate at boundaries and return typed domain errors.
- Dart pages render state and emit intents; controllers/repositories call generated facade.
- Unsafe Rust denied by default. Crypto primitives are never implemented locally.
- Do not log payload, keys, QR, clipboard, full paths, or unredacted peer identity.

## 5. Adding a feature

1. Write user/abuse stories and acceptance criteria.
2. Update PRD/capability/API/protocol only if needed.
3. Identify trust boundary, permissions, data retention, accessibility, localization.
4. Implement domain behavior and tests first.
5. Add adapters and fault-injection integration tests.
6. Add UI states: loading/empty/error/offline/managed/accessibility.
7. Run compatibility, performance, security, and documentation gates.
8. Hide incomplete behavior behind a local compile/runtime flag that cannot weaken security.

## 6. Protocol development

Use length/count/depth limits before allocation, checked arithmetic, canonical transcript fixtures, and complete invalid vectors. Do not change released golden vectors. Record capability downgrade and selected limits in transcript. Test current↔previous release over every relevant transport.

## 7. Database development

Migrations are append-only after release. Use short transactions and never one row per chunk. Sensitive columns use application AEAD envelopes. Test upgrade from all supported schemas, interrupted migration/backfill, no space, corruption, and old-app refusal.

## 8. UI development

Use design-system tokens/components, localized strings, responsive layout, keyboard/focus/semantics. Add light/dark/high-contrast, text-scale, RTL/pseudolocale goldens. Progress and security states come from core authority.

## 9. Test commands (planned)

```bash
just test-unit
just test-integration
just test-flutter
just test-interop
just test-chaos
just test-fuzz-smoke
just bench
just coverage
```

## 10. Debugging safely

Developer mode increases local verbosity but keeps redaction. Synthetic fixtures only. Packet captures may contain IP/timing/size metadata; obtain consent and scrub before sharing. Use correlation IDs instead of asking users for raw databases or files.

## 11. Pull request checklist

Link issue; describe design/security/data/accessibility/compatibility impact; include tests/benchmarks/screenshots where relevant; update docs; show generated diff; pass all gates. Keep PR focused and reviewable.
