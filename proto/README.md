# Protobuf contracts

- `common.proto`: local API shared types.
- `events.proto`: typed event stream.
- `daemon.proto`: private local gRPC API.
- `peer.proto`: logical peer control messages carried by LatticeSend framing.

`peer.proto` is not exposed as a public gRPC service. Generated decoders must enforce protocol limits before allocating, and post-handshake bodies are application-E2EE. Protobuf unknown fields are tolerated within one protocol major; capability IDs and enum numbers are never reused.
