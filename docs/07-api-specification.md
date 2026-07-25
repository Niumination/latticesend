# 7. API Specification

## 7.1 API surfaces

| Surface | Audience | Transport | Stability |
|---|---|---|---|
| Flutter/Rust facade | first-party client | in-process typed FFI | SemVer, generated |
| Local gRPC | desktop UI/CLI ↔ optional daemon | UDS/named pipe; authenticated loopback fallback | versioned `latticesend.v1` |
| Local REST | diagnostics/automation, opt-in | `127.0.0.1` only, TLS optional on loopback, bearer token | OpenAPI 3.1 |
| Peer control protocol | other LatticeSend devices | encrypted frames over QUIC/TCP/WebRTC | protocol major/minor |
| Event stream | UI/CLI | gRPC stream or REST SSE | resumable cursor, bounded |

The local REST/gRPC APIs are **not** LAN services and MUST NOT bind to `0.0.0.0` or `::` by default. Peer protocol is not REST or gRPC because it needs narrow frames, browser adapters, and explicit stream scheduling.

## 7.2 Authentication and authorization

### In-process FFI

The process boundary is trusted; no key material is exposed. UI actions are still checked against core policy and current state.

### Local daemon

1. Prefer Unix domain sockets with `0600`/peer credentials and Windows named pipes with owner-only DACL.
2. Loopback TCP fallback requires an install-scoped 256-bit bearer token stored in secure storage, rotated on reinstall/revoke.
3. Reject non-loopback, proxy headers, unexpected Host/Origin, and browser cross-origin requests. CORS is disabled.
4. Developer mode grants no new destructive capability; it only enables diagnostics explicitly.

### Peer

Authenticated by the protocol handshake and transfer capability tokens scoped to peer/session/transfer/action/expiry. See Protocol and Security designs.

## 7.3 Conventions

- JSON property names: `lowerCamelCase`; protobuf: `snake_case` fields.
- IDs: opaque strings; transfer IDs serialize as UUID format but clients MUST NOT derive meaning.
- Time: RFC 3339 UTC in REST, Unix milliseconds in protobuf where efficient.
- Byte counts: JSON decimal strings where values might exceed JavaScript’s safe integer; protobuf `uint64`.
- Pagination: opaque `pageToken`, stable snapshot order, maximum page size 200.
- Idempotency: mutating REST commands accept `Idempotency-Key`; gRPC carries `request_id`.
- Optimistic updates: settings use revision/`If-Match`.
- Unknown enum values map to `UNKNOWN`, never panic.

## 7.4 Stable error envelope

```json
{
  "error": {
    "code": "storage.disk_full",
    "messageKey": "errors.storage.diskFull",
    "params": {"requiredBytes": "1048576"},
    "retry": {"kind": "manual"},
    "correlationId": "01J...",
    "actions": ["chooseDestination", "freeSpace"]
  }
}
```

HTTP mapping: validation 400, authentication 401, policy/permission 403, not found 404, state conflict 409, too large 413, rate limit 429, transient unavailable 503. Security details and filesystem paths never appear in client-facing messages.

## 7.5 REST resource summary

The machine-readable contract is [`../api/openapi.yaml`](../api/openapi.yaml).

| Method/path | Purpose |
|---|---|
| `GET /v1/health` | readiness/version without sensitive data |
| `GET /v1/snapshot` | initial app state and effective capabilities |
| `GET /v1/devices` | observed/recent/trusted devices |
| `GET /v1/devices/{id}` | device and trust summary |
| `POST /v1/discovery:start` / `:stop` | lifecycle |
| `POST /v1/connections:probe` | manual host/QR endpoint probe |
| `POST /v1/pairing/invitations` | create expiring one-time QR payload |
| `POST /v1/pairing/invitations:consume` | consume scanned invite |
| `POST /v1/pairing/{id}:confirm` | confirm/reject SAS |
| `POST /v1/devices/{id}:trust` / `:revoke` | trust lifecycle |
| `POST /v1/transfers` | create outgoing offer |
| `GET /v1/transfers` / `{id}` | list/detail |
| `POST /v1/transfers/{id}:accept|reject|pause|resume|cancel|retry` | idempotent commands |
| `GET /v1/history` / `POST /v1/history:export` | local records/export |
| `GET /v1/settings` / `PATCH /v1/settings` | effective/editable settings |
| `GET /v1/events` | SSE stream with `Last-Event-ID` |
| `POST /v1/diagnostics:export` | redacted bundle |

File selections are represented by opaque handles minted by a trusted native picker, not arbitrary paths submitted by a remote local API client. A CLI may request path access only when local policy explicitly allows it.

## 7.6 gRPC services

Defined in [`../proto/latticesend/v1/daemon.proto`](../proto/latticesend/v1/daemon.proto):

- `AppService`: initialize, snapshot, health, shutdown.
- `DiscoveryService`: start, stop, list, watch observations.
- `PairingService`: create/consume/confirm/revoke trust.
- `TransferService`: create/respond/action/get/list.
- `SettingsService`: get/update with expected revision.
- `HistoryService`: query/export/delete.
- `EventService`: server-stream events from cursor.
- `DiagnosticsService`: create redacted export.

All commands return the authoritative entity snapshot and accepted/rejected outcome. Streaming delivery is at-least-once; consumers deduplicate by monotonically increasing local event cursor.

## 7.7 Internal application commands

```text
StartDiscovery(reason)
StopDiscovery(reason)
ProbeEndpoint(endpoint, expectedFingerprint?)
CreatePairingInvitation(ttl)
ConsumePairingInvitation(envelope)
ConfirmPairing(pairingId, decision)
CreateTransferOffer(selectionHandles, peerId, options)
RespondToOffer(transferId, decision, destinationHandle?, collisionPolicy)
PauseTransfer / ResumeTransfer / CancelTransfer / RetryTransfer
UpdateSettings(patch, expectedRevision)
RevokeTrust(deviceId)
ExportHistory(query, format, redaction)
ExportDiagnostics(options)
```

Commands are serialized per aggregate and idempotent by `(caller, request_id)`. Queries never mutate discovery/transfer lifecycle implicitly.

## 7.8 Event taxonomy

Envelope:

```text
Event {
  cursor, event_id, occurred_at, aggregate_type, aggregate_id,
  kind, schema_version, safe_payload, coalesced
}
```

Key events:

- `AppReady`, `PermissionRequired`, `NetworkInterfacesChanged`
- `DiscoveryStarted`, `DeviceObserved`, `DeviceExpired`, `DiscoveryStopped`
- `PairingInviteCreated`, `PairingSasReady`, `TrustGranted`, `TrustRevoked`, `IdentityChanged`
- `IncomingOffer`, `OfferAccepted`, `OfferRejected`
- `TransferStateChanged`, `TransferProgress` (coalesced ≤10 Hz foreground, ≤1 Hz background)
- `ItemStateChanged`, `IntegrityRetry`, `TransferCompleted`, `TransferFailed`, `TransferCancelled`
- `SettingsChanged`, `HistoryPruned`, `DiagnosticExportReady`

An event payload includes no key, QR secret, clipboard text, full path, full filename in logs, or raw network packet.

## 7.9 Protocol APIs

Peer protobuf messages are defined in [`../proto/latticesend/v1/peer.proto`](../proto/latticesend/v1/peer.proto). Logical methods:

- `ClientHello ↔ ServerHello ↔ HandshakeFinished`
- `Capabilities`
- `Offer ↔ OfferDecision`
- `ManifestStart/Page/End ↔ ManifestResult`
- `ResumeRequest ↔ ResumePlan`
- `ChunkHeader + encrypted payload ↔ RangeAck/Credit`
- `Pause/Resume/Cancel ↔ CommandAck`
- `ItemResult`
- `TransferReceipt`
- `Ping/Pong`
- `ProtocolError`

Control messages carry sequence numbers and are replay-checked within session. All post-handshake messages are encrypted and their type/sequence/transfer ID are authenticated as AAD.

## 7.10 Rate and resource limits

Default hard/soft limits are negotiated to the lower value and transcript-bound:

| Limit | Default / hard ceiling |
|---|---|
| Control frame | 1 MiB / 4 MiB |
| Offer items summary | 10,000 / manifest paging required above |
| Manifest page | 1,000 entries and 1 MiB |
| Path UTF-8 bytes | 1,024 / 4,096 hard |
| Tree depth | 128 / 256 hard |
| Active transfer peers | 4 / 16 hard |
| Data streams per transfer | 4 / 32 hard |
| Chunk plaintext | 256 KiB adaptive / 4 MiB hard |
| Pair attempts | 5 per 10 min per source + global cap |
| Incoming offers | 20 per minute per peer; UI coalesces/blocks abuse |
| Event queue | 10,000 durable/coalesced cursor entries; resnapshot on overflow |

## 7.11 API versioning/deprecation

Local APIs use URI/protobuf package major (`v1`). Additive fields and methods require minor release notes. Removed/semantic-breaking behavior requires `v2` and parallel migration period. Peer capability IDs are never reused. Deprecations include replacement, first-deprecated version, and earliest removal version. The compatibility CI runs current ↔ previous stable and rejects contract-breaking diffs.
