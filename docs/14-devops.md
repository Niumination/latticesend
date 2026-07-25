# 14. DevOps

## 14.1 Operating model

Core LAN transfer is serverless and needs no Docker. DevOps concerns are reproducible developer tooling, artifact delivery, update metadata, and optional WAN coordination. Payload never enters application servers; TURN relays opaque E2EE packets transiently.

## 14.2 Development containers and Compose

Docker is used for:

- protocol/conformance/test harnesses;
- optional rendezvous service;
- coturn STUN/TURN integration tests;
- observability stack with synthetic data only;
- Linux package reproducibility.

[`../infra/docker-compose.yml`](../infra/docker-compose.yml) requires explicit image tags and a secret in `.env`; it has no production defaults. Docker Desktop networking is not a faithful mDNS/multi-interface lab, so real OS/network tests remain mandatory.

## 14.3 Optional service architecture

```mermaid
flowchart TB
  DNS[DNS / anycast optional] --> LB[Layer 4/7 load balancer]
  LB --> R1[Rendezvous replica]
  LB --> R2[Rendezvous replica]
  R1 & R2 --> REDIS[(Optional short-TTL presence/rate store)]
  CLIENTA[Client A] --> STUN[STUN]
  CLIENTB[Client B] --> STUN
  CLIENTA -. fallback ciphertext .-> TURN[TURN pool] -.-> CLIENTB
  CLIENTA & CLIENTB --> R1
```

Rendezvous stores only opaque invitation/routing IDs with TTL, candidate envelopes, abuse/rate metadata, and no transfer content. Prefer stateless signed tokens; Redis is optional for one-time/replay/rate state. TURN credentials are short-lived HMAC credentials minted after invitation authorization.

## 14.4 Service SLOs (WAN feature only)

- Rendezvous availability 99.9% monthly; p95 API latency <250 ms regionally.
- STUN availability 99.95%; TURN allocation success ≥99% excluding client policy.
- No payload-at-rest objective: verified by architecture, config, and periodic audit.
- Log retention ≤7 days by default for security operations, IP pseudonymization where legally/operationally viable.
- LAN transfer SLO is unaffected by service outage.

## 14.5 Infrastructure as code

- Terraform/OpenTofu modules for network, load balancer, compute, secrets references, DNS, monitoring.
- Helm/Kustomize only if Kubernetes materially helps; small deployments may use hardened VMs/systemd for TURN performance.
- Environments isolated by account/project/network and keys.
- Policy-as-code blocks public databases, wildcard IAM, mutable image tags, unencrypted volumes, and open admin ports.
- Images are distroless/minimal, non-root, read-only root filesystem, dropped capabilities, seccomp/AppArmor, signed and scanned.

## 14.6 Secrets

- No secrets in Git, images, Compose files, logs, or crash reports.
- Production secrets in cloud secret manager/HSM; workloads access with OIDC/workload identity.
- TURN shared secret rotates with overlap; rendezvous signing uses HSM-backed key and key IDs.
- Incident revocation is rehearsed. Developer `.env` uses generated local-only values and is ignored.

## 14.7 Observability without product tracking

Optional services collect only operational/security metrics:

- request count/status/latency, active allocations, aggregate bytes, saturation, rate-limit decisions;
- no filenames, device aliases, identity keys, clipboard, manifest, transfer IDs shared with clients, or payload samples;
- random request correlation IDs; IP handling documented, minimized, access-controlled, and retained briefly;
- logs structured, redacted, encrypted, with audit trail; metrics labels bounded to prevent cardinality/PII leaks.

No client analytics is required. Opt-in crash diagnostics go through a separate consent/redaction flow, not service logs.

## 14.8 Capacity planning

Rendezvous is request-light; TURN is network-heavy. Capacity model:

```text
relay_egress ≈ concurrent_relay_transfers × p95_transfer_rate × 2 directions/overhead
```

Set per-invitation byte/time/concurrency quotas, admission control, and egress alarms. Autoscale TURN cautiously around network bandwidth/conntrack; do not promise unlimited free public relay. Publish self-host guide.

## 14.9 Deployment

- Rendezvous: canary then blue/green; readiness checks verify key/TTL/rate store.
- TURN: rolling pool drain; existing allocations expire naturally; no in-place disruptive restart.
- Database/cache changes backward-compatible for at least two service revisions.
- Signed image digest promotion, not mutable tag rebuild.
- Region failure shifts coordination only; active direct transfers continue. Relayed transfers reconnect/resume through another allocation.

## 14.10 Backups and disaster recovery

No payload/content database exists. Back up infrastructure definitions, signed configuration, and minimal abuse/rate configuration where needed. Short-TTL rendezvous data is intentionally not backed up. Update signing root/HSM recovery uses offline threshold ceremony. Quarterly restore and region-failover exercise. RTO 4 h / RPO 24 h for non-ephemeral operational configuration; ephemeral rendezvous RPO is zero-value by design.

## 14.11 Hardening

- TLS 1.3 preferred for control services; secure WebSocket/HTTPS with HSTS.
- TURN TLS/DTLS options and UDP/TCP ports documented; admin interface private.
- DDoS edge protection, source/global token buckets, proof-of-invitation before expensive allocation.
- Egress allowlist, metadata-service blocking, patched base images, automated CVE triage.
- Regular external scan and annual service penetration test.

## 14.12 Cost controls

TURN egress dominates. Default WAN attempts direct; relay requires explicit quotas. Operators set region, maximum rate/file/session duration, and user-visible errors. No cost control may weaken E2EE or silently upload/store payload.
