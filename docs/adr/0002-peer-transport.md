# ADR-0002: QUIC-first narrow peer protocol

- Status: Accepted for MVP
- Date: 2026-07-22

## Decision

Use a small, versioned protobuf control protocol over QUIC/TLS 1.3 with parallel unidirectional data streams. Use TLS/TCP fallback. Keep WebRTC for browser/WAN interoperability. Keep rust-libp2p behind an experimental adapter rather than on the mandatory LAN path.

## Rationale

QUIC provides multiplexing, congestion control, stream isolation, and connection migration without forcing the complexity or metadata surface of a general P2P stack. A narrow protocol is easier to bound, fuzz, audit, and evolve for transfer/resume semantics.

## Consequences

NAT traversal and browser support need additional adapters. Every adapter must preserve the same authenticated handshake, application E2EE, frame limits, and state model; no transport-specific downgrade is allowed.
