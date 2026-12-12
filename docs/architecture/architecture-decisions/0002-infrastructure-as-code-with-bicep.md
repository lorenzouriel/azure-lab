# ADR-0002: Use Bicep for Infrastructure as Code

- **Status:** Accepted
- **Date:** 2026-12-12
- **Open decision:** OD13 (the IaC half)
- **Requirements:** OPS-001, OPS-003, OPS-010
- **Deciders:** Project owner

## Context

PLAN.md section 15 requires all infrastructure to be defined as code and left
the tooling TBD (OD13). This ADR resolves the IaC half of OD13; the CI/CD half
is ADR-0003, still proposed.

The decision was taken before any IaC was written, which is the cheapest point
to take it — no `.bicep` or `.tf` file existed, so neither option carried
migration cost.

Constraints:

- The target is Azure only (PLAN.md section 5). No second cloud is in scope;
  the only non-Azure dependency is reading from Amazon S3, which is a data
  source, not infrastructure to provision.
- PLAN.md section 16 prefers managed Azure services.
- The team already works in the Microsoft toolchain — the ERP database is an
  MSBuild SQL project.
- Deployments are infrequent and reviewed, not continuous. This is an ERP
  platform, not a fleet.

## Decision

Define all Azure infrastructure in Bicep under `infrastructure/`, with one
parameter file per environment under `infrastructure/environments/` and no
environment-specific template logic.

Prefer Azure Verified Modules from the public Bicep registry over hand-written
modules; write a local module only where no AVM module fits, or where one
would hide a requirement the reviewer needs to see.

## Alternatives considered

| Option | Why not |
|---|---|
| Terraform | A strong tool, and the better choice for multi-cloud or for a team already running it. Here it adds state management — a storage account, locking, and a backup and recovery story for the state itself — to solve a portability problem this project does not have. AVM covers Terraform too, so the decision is reversible. |
| ARM JSON templates | Bicep compiles to ARM and is strictly easier to read and review. No reason to write the output by hand. |
| Azure CLI scripts | Not declarative. No preview of changes, no drift detection, and the result depends on execution order and on what already exists. |
| Azure portal | Fails PLAN.md section 15 outright. Permitted only for reading state and for break-glass operations, which must then be reconciled into code. |

## Consequences

Bicep has no state file, so the deployed configuration **is** the state. That
removes a class of operational risk and also removes Terraform's plan/apply
discipline. Recover it with `what-if` on every pull request, and with
deployment stacks, whose `denySettings` can block out-of-band changes to
managed resources. Treat an unexpected `what-if` diff on an unchanged template
as drift to investigate, not noise to approve.

**Removing a resource from a template is not the same as decommissioning it.**
Bicep does not delete resources a template stops declaring unless the
deployment is in complete mode, or managed by a deployment stack with an
`actionOnUnmanage` that detaches or deletes. Make the choice explicit per
deployment and record it in `infrastructure/README.md`.

Choosing Bicep binds the project further to Azure. Given that ERP migration to
Azure is the project's premise, this is not a new constraint.

If the organization later standardizes on Terraform, the Bicep is replaceable
module by module; the naming conventions, parameter split and pipeline shape
carry over unchanged.

## Validation

WS01 deploys the Development environment from `infrastructure/` with no manual
portal steps, a pull request shows a readable `what-if` diff, and a second
deployment of the unchanged template reports no changes.
