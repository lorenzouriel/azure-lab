# EP12 — DevOps

**Workstream:** WS12
**Size:** L
**Status:** Blocked
**Blocked by:** **OD13 CI/CD half** — ADR-0003 is still proposed

## Goal

Infrastructure as code and automated deployment for every artifact, with
approvals and rollback. PLAN.md section 15.

IaC tooling is settled: **Bicep**, per
[ADR-0002](../architecture/architecture-decisions/0002-infrastructure-as-code-with-bicep.md)
(accepted). The CI/CD platform is not.

Four deployable artifacts with different mechanics — Bicep templates, the ERP
SQL project, the warehouse SQL project, and Data Factory — which is why there
is no single pipeline.

## Stories

### EP12-S01 — CI/CD foundation

**Intent:** The authentication and approval model everything else builds on.
**Requirements:** OPS-002, OPS-007, SEC-006
**Depends on:** EP00-S09
**Size:** M

Acceptance criteria:
- [ ] **OIDC federated credentials** per environment — no stored Azure secret
      anywhere.
- [ ] Environments named `development` and `production`, with required
      reviewers on Production.
- [ ] Production deploys only from the default branch.
- [ ] Path filtering, so a docs change does not run the warehouse benchmarks.

### EP12-S02 — Bicep CI

**Intent:** `what-if` on every pull request is what replaces Terraform's
plan/apply discipline, since Bicep has no state file.
**Requirements:** OPS-001, OPS-003
**Depends on:** EP12-S01
**Size:** M

Acceptance criteria:
- [ ] Lint and build on every PR touching `infrastructure/`.
- [ ] **`what-if` output posted as a PR comment.**
- [ ] A diff on an unchanged template is treated as **drift to investigate**,
      not noise to approve.
- [ ] No environment-specific branching in templates — a Production-only
      resource is a module the Production parameter file enables.

### EP12-S03 — Infrastructure deployment with deletion semantics

**Intent:** Removing a resource from a Bicep template does **not** delete it
from Azure by default. That surprises people, and the choice must be explicit.
**Requirements:** OPS-001, OPS-007
**Depends on:** EP12-S02
**Size:** M

Acceptance criteria:
- [ ] Development deploys automatically; Production after a recorded
      approval.
- [ ] Deployment stacks configured, with `actionOnUnmanage` decided and
      documented in `infrastructure/README.md`.
- [ ] `denySettings` block out-of-band changes to managed resources.
- [ ] Production cannot be deployed from a commit Development never saw.

### EP12-S04 — Database CI with the compatibility gate

**Intent:** The Azure SQL compatibility build is the cheapest part of the
migration assessment and the only part that stays enforced.
**Requirements:** OPS-004, MIG-002
**Depends on:** EP12-S01
**Size:** M

Acceptance criteria:
- [ ] Both SQL projects build on every PR touching `database/`.
- [ ] The ERP project builds **twice** — once against its source platform,
      once against `SqlAzureV12` as a **separate required check**, so a
      compatibility failure is distinguishable from an ordinary build break.
- [ ] Publishes to an ephemeral database and runs `database/*/Tests/`.
- [ ] A clean build is forced; an incremental rebuild can silently reuse a
      cached dacpac and report a false pass.

### EP12-S05 — Database deployment

**Intent:** Needs the in-VNet runner, because Production's database has no
public endpoint.
**Requirements:** OPS-004
**Depends on:** EP12-S04, EP01-S09
**Size:** M

Acceptance criteria:
- [ ] Runs on the self-hosted runner inside the Production VNet.
- [ ] Development before Production, same SHA.
- [ ] The warehouse deploys independently of the ERP project.

### EP12-S06 — Data Factory deployment

**Intent:** ADF publishes from its collaboration branch as an ARM template,
which resembles none of the other three artifacts.
**Requirements:** OPS-005, ING-005
**Depends on:** EP06-S02, EP12-S01
**Size:** M

Acceptance criteria:
- [ ] The published ARM template deploys to the Production factory.
- [ ] **The Production factory is never authored in directly** — a portal
      change there is invisible to the repository and will be overwritten by
      the next publish.
- [ ] Environment-specific values come from parameters.

### EP12-S07 — Application and services deployment

**Intent:** OPS-006.
**Requirements:** OPS-006, APP-005
**Depends on:** EP12-S01
**Size:** M

Acceptance criteria:
- [ ] Workflows for the APIs and AI services, path-filtered.
- [ ] **`apis-prod` and `ai-engineering-prod` counterparts exist** — the
      current workflow list has `-dev` for both but no Production
      counterpart, unlike infrastructure, database and data-engineering.
      Either the asymmetry is deliberate and documented, or two files are
      missing.

### EP12-S08 — Development refresh workflow

**Intent:** It moves ERP data across a border, so it does not belong inside a
deployment workflow.
**Requirements:** DEV-006, OPS-002
**Depends on:** EP05-S07, EP12-S01
**Size:** S

Acceptance criteria:
- [ ] A dedicated workflow, **manual dispatch only, with no schedule
      trigger**.
- [ ] Authorized by an Entra ID group, not by a convention about who may run
      it.
- [ ] Each run recorded with its initiating identity.

### EP12-S09 — Automated testing in the pipeline

**Intent:** OPS-008.
**Requirements:** OPS-008
**Depends on:** EP12-S04
**Size:** M

Acceptance criteria:
- [ ] Component tests run on PR; integration and security tests before
      Production.
- [ ] **A deliberate test failure blocks the deployment**, demonstrated.
- [ ] Test results are visible without opening the log.

### EP12-S10 — Rollback procedures

**Intent:** Rollback is not uniform across the four artifacts, and treating it
as uniform is how a database gets "rolled back" into data loss.
**Requirements:** OPS-009
**Depends on:** EP12-S03, EP12-S05
**Size:** M

Acceptance criteria:
- [ ] Infrastructure rollback by redeploying a previous template, exercised.
- [ ] **Database rollback is a restore procedure, not a redeployment** — a
      dropped column is not restored by publishing an older dacpac. Documented
      in `docs/runbooks/deployment-rollback.md`.
- [ ] ADF rollback by republishing a previous ARM template.
- [ ] Each rollback path exercised at least once.
