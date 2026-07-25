# Contributing to LatticeSend

Thank you for helping build private, interoperable file transfer.

## Ground rules

- Follow the Code of Conduct and MIT license.
- Use Conventional Commits: `type(scope): summary`.
- Add `Signed-off-by:` (Developer Certificate of Origin) to every commit.
- Never include secrets, personal transfer data, packet captures from third parties, or proprietary fixtures.
- Protocol, cryptography, parser, updater, and trust-policy changes require CODEOWNERS review.

## Workflow

1. Discuss substantial work in an issue or RFC.
2. Branch from `main`: `feat/123-resume-ranges`.
3. Run `just fmt lint test` and relevant platform tests.
4. Add tests and documentation with behavior changes.
5. Open a focused pull request using the template; link the issue and threat-model impact.
6. Address review, CI, accessibility, and benchmark regressions.

## Definition of done

- Acceptance criteria pass.
- New domain/core code has branch and mutation-test evidence where critical.
- No new high/critical security findings; no unexplained dependency advisories.
- Public APIs/protocols are documented and versioned.
- UI is keyboard navigable and tested with semantics; strings are localized, not hard-coded.
- Logs are structured and redacted.
- Benchmark changes are within budget or explicitly approved.

## Architecture boundaries

Domain crates do not import UI, SQL, network, or OS adapters. No cryptographic primitive is implemented from scratch. Unsafe Rust is denied by default and requires a written exception, tests, Miri where applicable, and security review.

## Reporting security issues

Do not open a public issue. Follow [SECURITY.md](SECURITY.md).
