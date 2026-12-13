# EP00 — Architecture and Decisions

**Workstream:** — (prerequisite to all)
**Size:** L
**Status:** Not started
**Blocked by:** nothing

## Goal

Resolve the seventeen decisions PLAN.md section 19 defers, and produce the
detailed Azure solution architecture that PLAN.md section 21 names as the next
deliverable.

This epic exists because the PRD is explicitly a requirements baseline and not
an architecture. Eight of the open decisions are high priority and each one
changes the shape of the solution — starting WS01 without them means building
infrastructure that gets rebuilt.

Two decisions are already closed:
[ADR-0002](../architecture/architecture-decisions/0002-infrastructure-as-code-with-bicep.md)
(Bicep) and
[ADR-0005](../architecture/architecture-decisions/0005-sql-project-layout.md)
(SQL project layout).

## Standing constraint on every story here

**Requirements:** NFR-001

PLAN.md section 16 states a preference for managed Azure services over
self-managed ones. That is not a story — it is a constraint every ADR in this
epic must satisfy, so each decision below records whether the option chosen is
managed, and justifies any self-managed component.

Only one self-managed component is currently anticipated: the self-hosted CI
runner that private networking forces (EP01-S09). If a second appears, it
needs an explicit justification against NFR-001 rather than arriving by
default.

## Stories

### EP00-S01 — Resolve the RPO/RTO contradiction in the PRD

**Intent:** PLAN.md section 9.3 asks the architecture to demonstrate "the
30-minute RTO and zero-data-loss **regional** availability requirement", but
section 9.1 scopes zero data loss to in-region failures and leaves regional
RPO/RTO as TBD. One of the two is wrong, and HA/DR cannot be designed against
a contradiction.
**Requirements:** HA-001, HA-002, DR-001
**Depends on:** —
**Size:** S

Acceptance criteria:
- [ ] The business has confirmed, in writing, whether zero data loss applies
      to regional disaster or only to in-region failure.
- [ ] Regional RPO and RTO have numbers (OD05).
- [ ] The resolution is recorded in an ADR, and the acceptance criteria in
      [../prd/acceptance-criteria.md](../prd/acceptance-criteria.md) are
      reworded to match.

> This is first because it is the cheapest story in the programme and it
> gates the most expensive one. Getting it wrong sets the database tier.

### EP00-S02 — Enumerate the failure scenarios HA/DR must survive

**Intent:** "RPO/RTO validated against agreed failure scenarios" is an
acceptance criterion, but the scenarios are not listed anywhere in the PRD.
Zero data loss means different things for a node failure, an availability zone
loss and a storage fault.
**Requirements:** HA-001, HA-002, HA-003, DR-001
**Depends on:** EP00-S01
**Size:** S

Acceptance criteria:
- [ ] Each scenario is named, with its required RPO, RTO and detection method.
- [ ] Each is marked in-scope or out-of-scope for the initial architecture.
- [ ] Every in-scope scenario has a corresponding test or rehearsal story in
      EP13.

### EP00-S03 — Decide the Azure SQL Database tier and sizing (OD02)

**Intent:** The tier drives cost, which zone-redundancy and failover options
exist at all, and whether a 100–500 GB database fits a single database or
needs Hyperscale.
**Requirements:** DB-002
**Depends on:** EP00-S02, EP03-S01
**Size:** M

Acceptance criteria:
- [ ] Tier, compute model and storage sized against the measured source size
      and workload, not an estimate.
- [ ] The choice is checked against the HA options EP00-S02 requires — a tier
      that cannot meet them is not a candidate.
- [ ] Monthly cost recorded, feeding OD15.
- [ ] ADR accepted.

### EP00-S04 — Decide the HA and DR architecture (OD05, OD06)

**Intent:** PLAN.md section 9.3 requires the architecture to *demonstrate* how
the objectives are met, not merely to list services.
**Requirements:** HA-003, DR-001, DR-002
**Depends on:** EP00-S02, EP00-S03
**Size:** M

Acceptance criteria:
- [ ] Zone redundancy decided, with the availability-zone failure behaviour
      stated.
- [ ] Failover groups or geo-replication decided, with the secondary region
      named.
- [ ] A written walkthrough of each in-scope failure scenario showing how the
      RPO and RTO are met, including detection and failover time.
- [ ] ADR accepted.

### EP00-S05 — Decide the ERP application hosting service (OD01)

**Intent:** Until this is known there is no hosting module and no application
pipeline, and WS02 cannot start.
**Requirements:** APP-001
**Depends on:** EP02-S01
**Size:** M

Acceptance criteria:
- [ ] The service meets all five fixed constraints in
      [../../infrastructure/README.md](../../infrastructure/README.md) —
      VNet integration and Managed Identity are hard filters.
- [ ] Cost recorded, feeding OD15.
- [ ] Any required application change is raised as a scope conflict against
      PLAN.md section 3.2, which places redesign out of scope.
- [ ] ADR accepted.

### EP00-S06 — Decide the migration tooling and method (OD07)

**Intent:** The method has to fit a 4–8 hour downtime window for a
100–500 GB database.
**Requirements:** MIG-005
**Depends on:** EP03-S01, EP03-S02
**Size:** M

Acceptance criteria:
- [ ] Azure Database Migration Service and at least two alternatives
      evaluated against the window.
- [ ] The choice accounts for the temporary outbound-only connectivity
      constraint in PLAN.md section 8.3.
- [ ] ADR accepted.

### EP00-S07 — Decide the Development region (OD04)

**Intent:** PLAN.md section 7.3 permits international hosting for masked data,
but the region has to satisfy service availability and regulatory review, not
just price.
**Requirements:** ENV-004
**Depends on:** EP00-S11, EP05-S02
**Size:** S

Acceptance criteria:
- [ ] Candidate regions compared on all six criteria from PLAN.md section 7.3.
- [ ] Every service the platform uses is confirmed available there — a region
      missing one is not cheaper, it is a different environment.
- [ ] Compliance has approved the cross-border transfer of masked ERP data to
      that specific region.
- [ ] `infrastructure/environments/dev/region-tbd/` renamed.
- [ ] ADR accepted.

### EP00-S08 — Decide the warehouse sizing and storage architecture (OD09)

**Intent:** PLAN.md section 10.2 says "Azure SQL-based analytical database",
which is a family rather than a product. The choice changes partitioning,
columnstore behaviour and the cost model.
**Requirements:** DW-010
**Depends on:** EP00-S03, EP07-S01
**Size:** M

Acceptance criteria:
- [ ] Product and tier chosen against projected data volume including growth.
- [ ] Partitioning and columnstore implications stated.
- [ ] Cost recorded, feeding OD15.
- [ ] ADR accepted.

### EP00-S09 — Decide the CI/CD platform (OD13, CI/CD half)

**Intent:** ADR-0003 proposes GitHub Actions but depends on where the
repository is hosted, which has not been stated. If the organization runs
Azure DevOps, that is likely the better answer.
**Requirements:** OPS-010
**Depends on:** —
**Size:** S

Acceptance criteria:
- [ ] Repository hosting confirmed.
- [ ] ADR-0003 accepted, or rejected and replaced.
- [ ] The self-hosted runner requirement is acknowledged and assigned to
      EP01-S09 — private networking makes it unavoidable.

### EP00-S10 — Produce the cost estimate and operating budget (OD15)

**Intent:** PLAN.md section 20 makes controlled infrastructure cost a success
metric. It cannot be controlled against no number.
**Requirements:** NFR-004, NFR-003
**Depends on:** EP00-S03, EP00-S05, EP00-S08
**Size:** M

Acceptance criteria:
- [ ] Monthly run cost per environment, itemized by service.
- [ ] Includes the costs that are easy to miss: Log Analytics ingestion and
      retention, S3 egress billed by AWS, cross-region data transfer, and the
      self-hosted runner.
- [ ] A budget and an alert threshold agreed.
- [ ] Development optimization levers listed with their savings.

### EP00-S11 — Define the security and compliance requirements (OD17)

**Intent:** The highest-priority open decision that nothing else can proxy
for. The data classification standard it produces is what masking, RBAC and
RAG access control are all written against.
**Requirements:** SEC-007, DEV-003, SEC-004, AI-006
**Depends on:** —
**Size:** L

Acceptance criteria:
- [ ] Compliance regime named, with the controls it imposes.
- [ ] **Data classification standard published**, covering every column in the
      nine ERP tables.
- [ ] Cross-border transfer of masked ERP data assessed, including what
      masking strength qualifies.
- [ ] Audit retention decided for administrator activity, Key Vault access,
      RAG retrieval and refresh history.
- [ ] Separation of duties stated — if the people who may change masking rules
      must differ from those who may deploy, that is an argument for splitting
      the repository and revisiting ADR-0004.
- [ ] ADR accepted.

## Out of this epic

OD08 (masking implementation), OD10 (ingestion latency), OD11 (API
technology), OD12 (AI architecture), OD14 (monitoring retention) and OD16
(backup retention) are decided inside the epic that implements them — they are
design choices rather than prerequisites, and deciding them early without the
implementation context produces worse answers.
