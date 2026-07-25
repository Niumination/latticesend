# API Documentation

## Scope

LatticeSend has three distinct contracts:

1. Private Flutter↔Rust facade (generated typed FFI).
2. Optional local automation/daemon API (gRPC and loopback REST).
3. Peer protocol between authenticated devices.

Do not expose the local API to a LAN and do not treat peer messages as REST.

## Source contracts

- [API specification and conventions](07-api-specification.md)
- [OpenAPI 3.1](../api/openapi.yaml)
- [gRPC/local protobuf](../proto/latticesend/v1/daemon.proto)
- [Events protobuf](../proto/latticesend/v1/events.proto)
- [Peer message protobuf](../proto/latticesend/v1/peer.proto)
- [Protocol design](08-protocol-design.md)

## Local REST example (future implementation)

```bash
curl --fail --silent \
  --header "Authorization: Bearer $LATTICESEND_LOCAL_TOKEN" \
  http://127.0.0.1:53317/v1/snapshot
```

The token is an install-scoped secret from an OS-protected handoff; it is not printed in logs or command history by default. REST automation must use opaque file-picker capabilities rather than arbitrary browser-submitted paths.

## Command semantics

Mutations require `Idempotency-Key` (REST) or `request_id` (gRPC). Repeating the same key and semantically identical command returns the original/authoritative result. Reusing a key with a different command returns conflict. Transfer actions are validated against `allowedActions` from the core; UI/API cannot force an illegal state transition.

## Events

SSE uses `Last-Event-ID`; gRPC uses `after_cursor`. Delivery is at-least-once and progress may be coalesced. Deduplicate by cursor/event ID. If the stream sends reset/overflow, fetch a new snapshot and continue from its cursor.

## Errors

Stable error codes are language-neutral (e.g. `storage.disk_full`, `auth.identity_mismatch`). Use `messageKey`/parameters for first-party localization and `retry.kind` for recovery. Do not parse human text. Correlation IDs identify redacted local diagnostics only.

## Version policy

Local API major is in `/v1` and protobuf package. Peer protocol negotiates major/minor and capability IDs. Additive fields are tolerated; field/enum numbers are never reused. Breaking behavior requires a new major and migration window. Current stable supports the prior stable protocol minor.
