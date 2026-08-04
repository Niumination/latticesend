# 4. Architecture

## 4.1 Architectural style

LatticeSend combines **hexagonal architecture** at system boundaries, **DDD** for identity/discovery/transfer domains, **clean dependency direction**, **feature-first MVVM** in Flutter, repository abstractions for persistence, and CQRS only where read models (history/statistics) materially differ from write behavior. It does not apply patterns mechanically.

### Quality attribute priorities

1. Integrity and authenticated privacy
2. Resumability and crash consistency
3. Interoperability and compatibility
4. Performance and bounded resources
5. Accessibility and usability
6. Evolvability and contributor experience

## 4.2 System context

```mermaid
C4Context
  title LatticeSend system context
  Person(sender, "Sender", "Selects files/folders or clipboard content")
  Person(receiver, "Receiver", "Authenticates sender and accepts content")
  System(ls1, "LatticeSend device A", "Discovers, encrypts, streams, and records locally")
  System(ls2, "LatticeSend device B", "Authenticates, receives, verifies, and commits locally")
  System_Ext(os1, "Operating system services", "Filesystem, key store, notifications, networking")
  System_Ext(coord, "Optional self-hosted coordination", "Rendezvous/STUN/TURN; no plaintext or stored payload")
  Rel(sender, ls1, "Uses")
  Rel(receiver, ls2, "Uses")
  Rel(ls1, ls2, "E2EE P2P transfer", "QUIC/WebRTC/TLS-TCP")
  Rel(ls1, os1, "Uses local capabilities")
  Rel(ls2, os1, "Uses local capabilities")
  Rel(ls1, coord, "Opt-in WAN metadata/ciphertext")
  Rel(ls2, coord, "Opt-in WAN metadata/ciphertext")
```

## 4.3 Container diagram

```mermaid
flowchart TB
  subgraph Device[One native device]
    UI[Flutter client\nMaterial 3 / MVVM]
    BIND[Generated FRB bindings\nDTO + event stream]
    APP[Rust application layer\nuse cases / orchestration]
    DOMAIN[Domain core\nentities · policies · state machines]
    NET[Networking adapters\nQUIC · WebRTC · TCP/TLS]
    DISC[Discovery adapters\nmDNS · UDP · QR · manual]
    STORE[Persistence adapters\nSQLx · SQLite]
    PLAT[Platform adapters\nfilesystem · key store · notifications]
    IPC[Optional daemon IPC\ngRPC over UDS/named pipe]
    UI --> BIND --> APP --> DOMAIN
    APP --> NET
    APP --> DISC
    APP --> STORE
    APP --> PLAT
    UI -. desktop background .-> IPC --> APP
  end
  NET <--> PEER[Peer device]
  NET -. optional WAN .-> COORD[Rendezvous/STUN/TURN]
```

## 4.4 Rust component diagram

```mermaid
flowchart LR
  FACADE[core_facade]
  ID[identity]
  TRUST[trust]
  XFER[transfer]
  MAN[manifest]
  SCHED[scheduler]
  PROTO[protocol]
  CRYPTO[crypto]
  DISC[discovery]
  TRANS[transport]
  DB[persistence_sqlite]
  FS[platform_fs]
  OS[platform_services]

  FACADE --> ID
  FACADE --> TRUST
  FACADE --> XFER
  XFER --> MAN
  XFER --> SCHED
  XFER --> PROTO
  XFER --> CRYPTO
  XFER -. ports .-> TRANS
  FACADE -. ports .-> DISC
  FACADE -. repositories .-> DB
  MAN -. ports .-> FS
  ID -. ports .-> OS
  TRUST -. repositories .-> DB
  PROTO --> CRYPTO
```

## 4.5 Flutter component diagram

```mermaid
flowchart TB
  ROUTER[GoRouter shell]
  HOME[Home / Discover]
  COMPOSE[Transfer composer]
  DETAIL[Transfer detail]
  HISTORY[History]
  SETTINGS[Settings / Logs / About]
  PAIR[Pairing]
  DESIGN[Shared design system]
  VM[Riverpod Notifiers / ViewModels]
  REPO[UI repositories]
  FFI[Generated core client]

  ROUTER --> HOME & COMPOSE & DETAIL & HISTORY & SETTINGS & PAIR
  HOME & COMPOSE & DETAIL & HISTORY & SETTINGS & PAIR --> DESIGN
  HOME & COMPOSE & DETAIL & HISTORY & SETTINGS & PAIR --> VM
  VM --> REPO --> FFI
```

## 4.6 Deployment diagrams

### Native LAN

```mermaid
flowchart LR
  subgraph A[Windows/macOS/Linux/Android A]
    AUI[Flutter UI]
    AC[Rust core]
    ADB[(SQLite)]
    AK[OS key store]
    AUI <--> AC
    AC --> ADB & AK
  end
  subgraph LAN[Private LAN / hotspot / Ethernet]
    MDNS[mDNS + UDP presence]
    PIPE[QUIC/TLS 1.3\napp E2EE streams]
  end
  subgraph B[Device B]
    BC[Rust core]
    BUI[Flutter UI]
    BDB[(SQLite)]
    BK[OS key store]
    BC <--> BUI
    BC --> BDB & BK
  end
  AC <--> MDNS <--> BC
  AC <--> PIPE <--> BC
```

### Optional WAN/browser

```mermaid
flowchart LR
  NATIVE[Native LatticeSend\nRust core]
  SIGNAL[Rendezvous/signaling\nshort-lived metadata]
  STUN[STUN]
  TURN[TURN / relay\nciphertext only]
  WEB[Future browser client\nWebRTC + Web Crypto]
  NATIVE <-->|WSS authenticated invite| SIGNAL
  WEB <-->|WSS authenticated invite| SIGNAL
  NATIVE --> STUN
  WEB --> STUN
  NATIVE <-->|preferred direct WebRTC| WEB
  NATIVE -. fallback app-E2EE .-> TURN -.-> WEB
```

## 4.7 Device discovery flow

```mermaid
sequenceDiagram
  participant A as Device A
  participant LAN as LAN multicast/broadcast
  participant B as Device B
  participant UI as User
  A->>LAN: DNS-SD presence (rotating adv ID, port, capability summary)
  B->>LAN: Browse/query
  LAN-->>B: Presence record
  B->>A: QUIC ClientHello (ALPN latticesend/1)
  A-->>B: QUIC TLS response
  B->>A: ClientHello protocol frame + ephemeral key + nonce
  A-->>B: ServerHello + ephemeral key + signed transcript
  B->>UI: Show alias + SAS / trust state
  UI-->>B: Confirm or reject
  B->>A: Finished / pairing proof
  Note over A,B: Discovery identity is not trusted until handshake completes
```

## 4.8 New-device QR pairing

```mermaid
sequenceDiagram
  participant A as Inviting device
  participant U as User/camera
  participant B as Joining device
  A->>A: Create 256-bit one-time secret, expiry, replay nonce
  A-->>U: QR(invite version, endpoints, identity fingerprint, secret)
  U->>B: Scan QR
  B->>A: Connect + encrypted ClientHello with invite proof
  A->>B: Signed ephemeral X25519 transcript
  B->>A: Signed ephemeral X25519 transcript
  A->>A: Verify one-time secret, signature, expiry, replay cache
  B->>B: Verify expected identity fingerprint
  A-->>U: Show matching SAS and peer alias
  B-->>U: Show matching SAS and peer alias
  U->>A: Confirm
  U->>B: Confirm
  A->>B: TrustGranted(scope, policy revision)
  Note over A,B: Invitation is consumed after one successful handshake
```

## 4.9 Transfer sequence

```mermaid
sequenceDiagram
  autonumber
  participant SUI as Sender UI
  participant SC as Sender Core
  participant RC as Receiver Core
  participant RUI as Receiver UI
  participant FS as Receiver Filesystem
  SUI->>SC: createOffer(selection, peer, options)
  SC->>SC: Scan + canonical manifest digest
  SC->>RC: Encrypted Offer(summary, manifest digest)
  RC->>RUI: Incoming request
  RUI->>RC: Accept(destination, collision policy)
  RC->>SC: Accept + receiver limits
  SC->>RC: Manifest pages
  RC->>RC: Validate paths + capacity + resume ledger
  RC->>SC: NeedRanges(items, ranges)
  loop Bounded parallel data streams
    SC->>RC: Chunk(item, offset, len, ciphertext, tag)
    RC->>FS: Write staging at offset
    FS-->>RC: persisted/checkpointable
    RC-->>SC: Ack verified range / credit
  end
  RC->>FS: Full SHA-256 + fsync + atomic commit
  FS-->>RC: committed
  RC-->>SC: CompletionReceipt(verified digest)
  SC-->>SUI: Completed
  RC-->>RUI: Completed + actions
```

## 4.10 Pause, disconnect, resume

```mermaid
sequenceDiagram
  participant U as User/Network
  participant S as Sender
  participant R as Receiver
  participant DB as Receiver SQLite
  U->>S: Pause or connection lost
  S->>R: Pause request (if link exists)
  R->>DB: Coalesce + persist verified ranges and state
  R-->>S: PauseAck(last durable checkpoint)
  Note over S,R: No new chunks scheduled; bounded in-flight chunks drain/discard safely
  U->>S: Resume/reconnect
  S->>R: Authenticate new session + ResumeRequest(transfer ID, manifest digest)
  R->>DB: Load peer-bound transfer and verified ranges
  R-->>S: ResumePlan(missing ranges, current policy)
  S->>R: Send only missing chunks
```

## 4.11 Transfer state machine

```mermaid
stateDiagram-v2
  [*] --> Idle
  Idle --> Searching: discovery/start
  Searching --> Connecting: peer selected/found
  Connecting --> Authenticating: transport established
  Authenticating --> Preparing: trust accepted
  Authenticating --> Failed: auth/version/policy failure
  Preparing --> Transferring: offer accepted + plan ready
  Preparing --> Cancelled: reject/cancel
  Transferring --> Paused: user/policy/backpressure
  Paused --> Transferring: resume link healthy
  Transferring --> Retrying: recoverable network/integrity error
  Retrying --> Connecting: retry timer
  Retrying --> Failed: budget exhausted
  Connecting --> Retrying: recoverable failure
  Transferring --> Completed: all items verified + committed
  Transferring --> Failed: terminal I/O/security error
  Transferring --> Cancelled: cancel acknowledged
  Paused --> Cancelled: cancel
  Failed --> Retrying: user retry + retryable
  Completed --> Idle: dismiss/archive
  Failed --> Idle: dismiss
  Cancelled --> Idle: cleanup/dismiss
```

### State invariants

- `Completed` requires all accepted items verified and committed or an explicit documented partial-success terminal variant.
- `Cancelled`, `Completed`, and terminal `Failed` are idempotent.
- `Retrying` never suppresses authentication or checksum failures; integrity retry has a strict count and security logging.
- UI derives controls from allowed transitions supplied by core, not duplicated logic.

## 4.12 Trust boundaries

```mermaid
flowchart TB
  subgraph TrustedUI[Local user boundary]
    UI[Flutter UI]
  end
  subgraph CoreBoundary[Process / device trusted computing base]
    CORE[Rust core]
    KEY[OS key store]
    DB[(Encrypted sensitive DB fields)]
  end
  subgraph UntrustedLocal[Untrusted inputs]
    FS[Filesystem names/content]
    DISC[LAN discovery packets]
    CLIP[Clipboard]
  end
  subgraph UntrustedNetwork[Network boundary]
    PEER[Peer]
    RELAY[Optional relay]
  end
  UI --> CORE
  CORE <--> KEY & DB
  FS & DISC & CLIP --> CORE
  PEER & RELAY <--> CORE
```

Every arrow from an untrusted boundary is parsed with explicit length/count/depth limits before allocation or side effects.

## 4.13 Key architecture decisions

| ADR | Decision | Rationale |
|---|---|---|
| ADR-001 | Rust shared native core | Bounded memory, safe concurrency, reusable protocol implementation |
| ADR-002 | Flutter latest qualified stable, not hypothetical 4.0 | Production stability and verifiable toolchain |
| ADR-003 | Custom narrow peer protocol over QUIC; libp2p optional | Smaller attack surface and exact transfer/resume semantics |
| ADR-004 | TLS 1.3 plus app-layer E2EE | Secure transport and ciphertext remains protected through optional relays |
| ADR-005 | SQLite range checkpoints | Crash-safe resume without per-chunk row explosion |
| ADR-006 | Embedded core first, daemon boundary ready | Reduce MVP lifecycle complexity while preserving background evolution |
| ADR-007 | No global dedupe in MVP | Privacy oracle and complexity outweigh initial benefit |
| ADR-008 | Discovery privacy aliases | Reduce passive tracking on shared LANs |

## 4.14 CQRS and event model

Transfer commands execute through one authoritative aggregate per transfer. Domain events (`OfferCreated`, `PeerAuthenticated`, `ChunkRangeVerified`, `TransferPaused`, `ItemCommitted`, `TransferCompleted`) update persistence and UI. High-frequency byte progress is coalesced and not durably event-sourced. History/statistics are read projections; the database is not a full immutable event store.

## 4.15 Scalability

Device-to-device throughput scales horizontally because payload does not traverse a project server. A single client bounds concurrent peers/transfers by resources. Optional coordination is stateless where possible, sharded by invitation/rendezvous key, rate-limited, and independently deployable. TURN capacity is bandwidth-bound; operators publish quotas and relay-only mode impact. Protocol manifests are paged so millions of entries do not require a whole-tree allocation.
