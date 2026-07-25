# Infrastructure

LatticeSend LAN mode requires no server. This directory is only for optional WAN rendezvous/STUN/TURN and test infrastructure.

The Compose file intentionally has no runnable default image/secret. Set a reviewed immutable coturn image and a random local secret. Production requires TLS, public relay address configuration, immutable digests, managed secrets, quotas, hardened host networking/firewall, privacy review, and monitoring documented in `docs/14-devops.md`.
