# CI/CD workflows — WS12

PLAN.md section 15. GitHub Actions per
[ADR-0003](../../docs/architecture/architecture-decisions/0003-cicd-with-github-actions.md)
(**proposed**) — if the organization standardizes on Azure DevOps, this
directory moves and the ADR is rejected in its favour.

**Every workflow here is an inert stub:** `workflow_dispatch` only, with the
intended design in comments. None of them does anything yet, and none can
trigger on a push. Fill them in when WS12 starts and its blocking decisions
close.

| Workflow | Deploys | Requirements |
|---|---|---|
| `infrastructure-dev.yml` | Bicep → Development | OPS-001, OPS-003 |
| `infrastructure-prod.yml` | Bicep → Production, gated | OPS-001, OPS-007 |
| `database-dev.yml` | Both SQL projects → Development | OPS-004, MIG-002 |
| `database-prod.yml` | Both SQL projects → Production, gated | OPS-004, OPS-007 |
| `data-engineering-dev.yml` | ADF → Development factory | OPS-005, ING-005 |
| `data-engineering-prod.yml` | ADF → Production factory, gated | OPS-005, OPS-007 |
| `apis-dev.yml` | REST and GraphQL → Development | OPS-006 |
| `ai-engineering-dev.yml` | AI services → Development | OPS-006 |
| `monitoring.yml` | Dashboards, alerts, queries | OBS-003, OBS-004 |

## Rules

**Path filtering.** One repository holds several toolchains (ADR-0004). A
documentation change must not run the warehouse benchmarks.

**Development before Production.** The `-dev` and `-prod` split here means the
promotion gate has to be explicit — a Production workflow must not be
triggerable from a commit that the Development workflow never ran against.
Enforce it by requiring the Development run to have succeeded on the same SHA,
not by convention.

**Production requires a recorded approval.** GitHub environments with required
reviewers (OPS-007).

**OIDC federated credentials only.** No stored Azure secret anywhere in this
directory (SEC-006, ADR-0003). A workflow that needs a client secret is a
workflow to redesign.

**Database deployments are not symmetric with infrastructure deployments.**
Infrastructure rolls back by redeploying an earlier template. A database does
not — a dropped column is not restored by publishing an older dacpac. Database
rollback is the restore procedure in [../../docs/runbooks/](../../docs/runbooks/),
and OPS-009 must be read that way.

**`database-*.yml` builds the ERP project twice.** Once against its source
platform, once against `SqlAzureV12` as a separate required check, so that an
Azure SQL Database compatibility failure is distinguishable from an ordinary
build break (MIG-002, OD03). See
[ADR-0005](../../docs/architecture/architecture-decisions/0005-sql-project-layout.md).

## The runner problem

Production has public database access disabled (DB-004) and private endpoints
only (NET-001), so a GitHub-hosted runner **cannot reach the Production
database**. `database-prod.yml` and the integration tests need a self-hosted
runner inside the VNet.

Provision it in WS01, not WS12 — and note that it then becomes a
production-network component with its own patching, access control and
monitoring obligations.

## Three workflows this list is missing

1. **Secret scanning / dependency review** (SEC-006). There is no workflow for
   it. "No credential in the repository" is a `MUST`, and `.gitignore` is not
   enforcement — it only helps for files someone remembered to name.
2. **The Development data refresh** (DEV-006, DEV-007). It moves ERP data
   across a border, so it needs its own workflow that is **manual-dispatch
   only, with no schedule trigger**, authorized by an Entra ID group rather
   than a convention. It does not fit inside `data-engineering-*.yml`, whose
   purpose is deployment.
3. **`apis-prod.yml` and `ai-engineering-prod.yml`.** The list has `-dev` for
   both but no Production counterpart, while infrastructure, database and
   data-engineering have both. Either the asymmetry is deliberate — those
   services reach Production by some other route — or two files are missing.
