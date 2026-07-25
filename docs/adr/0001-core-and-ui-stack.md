# ADR-0001: Rust core and Flutter stable UI

- Status: Accepted
- Date: 2026-07-22

## Context

The product needs one consistent UI and a high-throughput, crash-resumable core across desktop and Android, with future iOS/browser paths. The prompt requested Flutter 4, but no official Flutter 4 stable exists at this baseline.

## Decision

Use latest qualified Flutter stable (3.44.x baseline) with Riverpod/GoRouter/Material 3, and Rust stable 1.97.1 for a shared core exposed through generated typed flutter_rust_bridge APIs. Upgrade to Flutter 4 only after official stable release and platform/plug-in qualification.

## Consequences

The team manages cross-language code generation and FFI packaging, but protocol and transfer semantics remain identical across native clients. Browser support uses a separate WASM/WebRTC adapter because raw native capabilities are unavailable.
