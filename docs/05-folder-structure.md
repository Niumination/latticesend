# 5. Folder Structure

## 5.1 Proposed monorepo

```text
latticesend/
├── apps/
│   ├── client/                    # Flutter app: desktop + Android, future iOS/web shell
│   │   ├── lib/
│   │   │   ├── app/              # bootstrap, router, theme, localization
│   │   │   ├── core/             # UI-only common abstractions and generated DTO wrappers
│   │   │   ├── features/
│   │   │   │   ├── discovery/
│   │   │   │   ├── pairing/
│   │   │   │   ├── transfer_compose/
│   │   │   │   ├── transfer_detail/
│   │   │   │   ├── history/
│   │   │   │   ├── settings/
│   │   │   │   ├── logs/
│   │   │   │   └── about/
│   │   │   ├── l10n/
│   │   │   └── main.dart
│   │   ├── test/                 # unit/widget/accessibility
│   │   ├── integration_test/
│   │   ├── android/ ios/ macos/ windows/ linux/ web/
│   │   └── pubspec.yaml
│   ├── daemon/                   # optional desktop background service wrapper
│   └── cli/                      # Rust CLI/debug/automation client
├── crates/
│   ├── domain/                   # pure entities, value objects, state machines, ports
│   ├── application/              # use cases and orchestration
│   ├── facade/                   # stable FFI-facing API, DTO mapping
│   ├── identity/                 # identity/trust use cases
│   ├── crypto/                   # approved constructions and key schedule wrappers
│   ├── protocol/                 # frame codec, negotiation, transcript, limits
│   ├── discovery/                # aggregator and provider traits
│   ├── discovery-mdns/
│   ├── discovery-udp/
│   ├── discovery-android/
│   ├── transport/                # transport-agnostic session traits
│   ├── transport-quic/
│   ├── transport-tcp/
│   ├── transport-webrtc/
│   ├── manifest/                 # path policy, scan, page, source identity
│   ├── transfer/                 # scheduler, resume, verification, commit coordinator
│   ├── persistence-sqlite/
│   ├── platform/                 # abstract OS capabilities
│   ├── platform-windows/
│   ├── platform-macos/
│   ├── platform-linux/
│   ├── platform-android/
│   ├── local-api/                # gRPC/Axum adapters
│   ├── diagnostics/
│   └── test-support/
├── packages/
│   ├── design_system/            # Flutter tokens/components
│   ├── latticesend_client/       # generated local API Dart package
│   └── protocol_conformance/     # fixtures and language-neutral vectors
├── services/                     # optional; never needed for LAN
│   ├── rendezvous/               # Go or Rust stateless invitation rendezvous
│   └── relay-config/             # TURN deployment/config, no custom payload storage
├── proto/latticesend/v1/         # peer/local contracts by audience
├── api/openapi.yaml              # opt-in loopback diagnostics API
├── database/migrations/
├── docs/
│   ├── adr/
│   ├── threat-model/
│   ├── protocol/
│   ├── operations/
│   └── *.md
├── ui/
│   ├── wireframes.html
│   └── design-tokens.json
├── tests/
│   ├── interoperability/
│   ├── network-chaos/
│   ├── security-corpus/
│   ├── performance/
│   └── e2e/
├── fuzz/                         # cargo-fuzz targets and corpora
├── benchmarks/                   # criterion + transfer harness
├── infra/                        # compose, Helm/Terraform later, TURN config
├── scripts/                      # hermetic bootstrap/codegen/release helpers
├── .github/workflows/
├── Cargo.toml
├── rust-toolchain.toml
├── melos.yaml
├── justfile
├── deny.toml
├── LICENSE
└── README.md
```

## 5.2 Flutter feature structure

```text
features/transfer_detail/
├── application/
│   ├── transfer_detail_controller.dart
│   └── transfer_detail_state.dart
├── domain/                       # UI concepts only; Rust remains source of protocol truth
│   └── transfer_action.dart
├── data/
│   └── transfer_repository.dart
├── presentation/
│   ├── transfer_detail_page.dart
│   ├── widgets/
│   └── semantics/
└── test/
```

Rules:

- Pages render immutable state and send intents to controllers.
- Controllers call repositories; repositories call generated core facade.
- Cross-feature imports use public barrels or shared packages, never another feature’s internals.
- All visible strings use localization keys.
- Design tokens and shared components live in `packages/design_system`.
- Platform channels exist only in platform adapters, not feature widgets.

## 5.3 Rust crate dependency rule

```mermaid
flowchart LR
  ADAPTERS[transport/discovery/sqlite/platform/local-api] --> APP[application]
  FACADE[facade/FFI] --> APP
  APP --> DOMAIN[domain]
  PROTOCOL[protocol] --> DOMAIN
  CRYPTO[crypto] --> DOMAIN
  TEST[test-support] -. dev only .-> DOMAIN & APP & ADAPTERS
```

`domain` depends only on small utility crates with `no_std` compatibility where reasonable. `application` owns transactions/use cases. Adapters do not call one another directly; orchestration belongs to `application`.

## 5.4 Naming and visibility

- Rust crates: `latticesend-*`; modules and protobuf packages use `latticesend.v1`.
- Dart packages: `latticesend_*`; application ID remains provisional until legal gate.
- Types are private by default. Public APIs carry rustdoc/dartdoc and stability annotation.
- Generated files are segregated and never hand-edited.
- File names use lowercase snake case except platform conventions.

## 5.5 Repository policies

- `Cargo.lock` and Flutter lockfiles are committed.
- No large binary fixtures in Git; deterministic fixture generators or Git LFS under policy.
- No secrets or production TURN credentials; `.env.example` contains non-secret names only.
- Protocol golden fixtures are immutable per release and checksum-listed.
- Database migrations are append-only after release; rollback is application-level backup/restore, not destructive down migrations.
- Build outputs, package caches, signing material, and local databases are ignored.

## 5.6 Ownership

- `crates/crypto`, handshake/protocol, updater, and `.github/release*`: Security + protocol CODEOWNERS.
- `database/migrations`: persistence owner + security for sensitive schema.
- `packages/design_system`: design system + accessibility owner.
- `services`: DevOps/service owner; LAN app cannot acquire a hard dependency on these.
- `proto`: owning domain + compatibility reviewer.
