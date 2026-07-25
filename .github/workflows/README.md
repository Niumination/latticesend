# Workflow status

These workflows encode the intended quality/security/release topology and validate the current specification package. Rust/Flutter jobs automatically activate once implementation manifests exist.

Before production use:

1. replace all third-party action tags with reviewed full commit SHAs;
2. add pinned tool versions and hermetic installers;
3. implement referenced scripts with artifact-level smoke tests;
4. configure CODEOWNERS, merge queue, signed tags, protected environments and OIDC;
5. add Buf/OpenAPI compatibility, SQLx migration, coverage, SBOM/SLSA, OSV and release signing gates;
6. never expose signing secrets to pull requests.
