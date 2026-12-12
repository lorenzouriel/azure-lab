# ADR-0003: Use GitHub Actions for CI/CD

- **Status:** **Proposed** — needs confirmation before WS12 begins
- **Date:** 2026-12-12
- **Open decision:** OD13 (the CI/CD half)
- **Requirements:** OPS-002, OPS-004–OPS-008, OPS-010, SEC-006
- **Deciders:** TBD

## Context

PLAN.md section 15 requires CI/CD pipelines, environment-specific
configuration, automated database and Data Factory deployments, deployment
approvals, automated testing and rollback, and leaves the platform TBD (OD13).

**This decision depends on where the repository is hosted, which has not been
stated.** If the organization already runs Azure DevOps, that is likely the
better answer and this ADR should be rejected in its favour — the two are
close enough in capability that the deciding factor is which one the team
already operates and audits.

## Decision

Run CI/CD in GitHub Actions, with workflows in `.github/workflows/`.

Authenticate to Azure with **OIDC federated credentials** against a
per-environment Entra ID application. No client secrets, no long-lived service
principal passwords, no credentials in the repository (SEC-006).

Use GitHub **environments** named `development` and `production` to hold
environment-scoped variables and the required-reviewer gate that satisfies
OPS-007. Production deploys only from the default branch.

## Alternatives considered

| Option | Why not |
|---|---|
| Azure DevOps Pipelines | Genuinely competitive; better native fit if the organization already uses Azure DevOps for work tracking, and its approval gates and release model are more mature. Rejected here only on the assumption that the code lives in GitHub. **Revisit before WS12 starts.** |
| Deployment from a workstation | Fails PLAN.md section 15. Not auditable, not repeatable, and the deploying identity would need standing Production rights. |
| A self-hosted scheduler (Jenkins or similar) | Another system to patch, secure and keep available, for no capability this project needs. |

## Consequences

**Private networking makes some steps unreachable from a hosted runner.**
Production has public database access disabled (DB-004), so database
deployments and integration tests that need a data-plane connection cannot run
from a GitHub-hosted runner. A self-hosted runner inside the Production VNet
is required — plan for it in WS01 rather than discovering it during WS12, and
note that it then becomes a production-network component with its own
patching, access control and monitoring obligations.

**Four deployable artifacts, four sets of mechanics**, hence separate
workflows: Bicep templates, the ERP SQL project, the warehouse SQL project,
and Data Factory. ADF in particular publishes from its collaboration branch
via an ARM template, which resembles none of the other three.

**Rollback is not uniform.** Infrastructure rolls back by redeploying a
previous template; a database does not — a dropped column is not restored by
redeploying an older dacpac. Database rollback is a restore procedure in
`docs/runbooks/`, and OPS-009 must be read that way.

**The Development refresh workflow is special.** It moves ERP data across a
border, so it is manual-trigger only, has no schedule, and its authorization
is an Entra ID group rather than a convention (DEV-006).

## Validation

Development deploys end to end from a pull request with no manual step;
Production requires a recorded approval; no workflow references a stored Azure
secret; and a deliberate test failure blocks the deployment.
