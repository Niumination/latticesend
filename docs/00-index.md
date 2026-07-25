# LatticeSend Documentation Index

**Baseline:** 22 July 2026 · **status:** Approved for implementation planning · **license:** MIT

## Ordered deliverables

| # | Deliverable | Canonical document | Primary approval |
|---:|---|---|---|
| 1 | Product Vision | [01-product-vision.md](01-product-vision.md) | Product |
| 2 | PRD | [02-prd.md](02-prd.md) | Product + Engineering + QA |
| 3 | Technical Specification | [03-technical-specification.md](03-technical-specification.md) | Architecture |
| 4 | Architecture | [04-architecture.md](04-architecture.md) | Architecture + Security |
| 5 | Folder Structure | [05-folder-structure.md](05-folder-structure.md) | Engineering |
| 6 | Database Design | [06-database-design.md](06-database-design.md) | Engineering + Security |
| 7 | API Specification | [07-api-specification.md](07-api-specification.md) | Engineering |
| 8 | Protocol Design | [08-protocol-design.md](08-protocol-design.md) | Protocol + Security |
| 9 | UI Design | [09-ui-design.md](09-ui-design.md) and [../ui/wireframes.html](../ui/wireframes.html) | Design + Accessibility |
| 10 | Component Design | [10-component-design.md](10-component-design.md) | Design + Engineering |
| 11 | Security Design | [11-security-design.md](11-security-design.md) | Security |
| 12 | Testing Strategy | [12-testing-strategy.md](12-testing-strategy.md) | QA |
| 13 | CI/CD | [13-cicd.md](13-cicd.md) | DevOps + Security |
| 14 | DevOps | [14-devops.md](14-devops.md) | DevOps |
| 15 | Documentation | [15-documentation.md](15-documentation.md) | Docs |
| 16 | Milestone Planning | [16-milestones.md](16-milestones.md) | Product + Engineering |
| 17 | Sprint Planning | [17-sprints.md](17-sprints.md) | Delivery team |
| 18 | GitHub Issues | [18-github-issues.md](18-github-issues.md) | Maintainers |
| 19 | Development Roadmap | [19-roadmap.md](19-roadmap.md) | Steering committee |
| 20 | Complete Implementation Plan | [20-implementation-plan.md](20-implementation-plan.md) | All leads |

The same sequence is assembled in [`../SPECIFICATION.md`](../SPECIFICATION.md).

## Operational documentation

- [Installation](INSTALLATION.md)
- [API reference](API.md)
- [Developer guide](DEVELOPER_GUIDE.md)
- [User guide](USER_GUIDE.md)
- [FAQ](FAQ.md)
- [Troubleshooting](TROUBLESHOOTING.md)
- [Architecture reference](ARCHITECTURE.md)
- [Security policy](../SECURITY.md)
- [Contributing](../CONTRIBUTING.md)

## Machine-readable contracts

- OpenAPI: [`../api/openapi.yaml`](../api/openapi.yaml)
- Protobuf/gRPC: [`../proto/latticesend/v1/`](../proto/latticesend/v1/)
- Initial SQLite migration: [`../database/migrations/0001_initial.sql`](../database/migrations/0001_initial.sql)
- Optional self-hosted infrastructure: [`../infra/docker-compose.yml`](../infra/docker-compose.yml)
- CI workflows: [`../.github/workflows/`](../.github/workflows/)

## Document states

`Draft → In review → Approved → Implemented → Verified → Superseded`

A protocol or crypto document cannot become Approved without two maintainers, including one security owner. An incompatible protocol decision requires an ADR, a major protocol version, and a migration/interoperability plan.
