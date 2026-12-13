# EP03 — ERP Database Migration

**Workstream:** WS03
**Size:** XL
**Status:** Not started — **S01 can start today**
**Blocked by:** OD02 (tier), OD03 (assessment), OD07 (method) — for everything
after S02

## Goal

Migrate the ERP database from SQL Server 2019 on Ubuntu 22.04 to Azure SQL
Database, preserving schema and data integrity, within a 4–8 hour downtime
window. PLAN.md section 6.

This is the critical path. Everything that produces business value sits behind
it.

## Stories

### EP03-S01 — Schema compatibility assessment

**Intent:** PLAN.md section 6.1 requires unsupported features to be identified
before migration. This needs no Azure resource and no decision, which makes it
the one piece of work available immediately.
**Requirements:** MIG-001, MIG-002
**Depends on:** —
**Size:** S

Acceptance criteria:
- [x] The schema builds against the Azure SQL Database target platform:
      `dotnet build database/rcd.sln -p:DSP=…SqlAzureV12DatabaseSchemaProvider`
      — **currently passes, 0 errors, 0 warnings**.
- [ ] That build is a separate required check in CI, so a compatibility
      failure is distinguishable from an ordinary build break.
- [ ] The result is recorded in [../deployment/](../deployment/).

> Partly done already. The nine tables, their indexes, both partition
> functions, the six views (including the two DMV-backed ones), the RLS
> predicate and the three maintenance procedures are all accepted at the Azure
> SQL Database schema level.

### EP03-S02 — Runtime and instance-level dependency assessment

**Intent:** The build sees none of this, and it is where most of the risk
lives. S01 passing is not the assessment.
**Requirements:** MIG-001, MIG-002
**Depends on:** EP03-S01
**Size:** M

Acceptance criteria:
- [ ] SQL Server Agent jobs, extended procedures, CLR assemblies, FILESTREAM,
      Service Broker, linked servers, database mail and trace flags all
      checked and listed.
- [ ] **Server-level logins enumerated.** Database roles migrate with the
      database; server logins do not. Each principal has a disposition:
      Entra ID identity, contained database user, or retired.
- [ ] DMV availability and required permissions confirmed for the two
      `maintenance.*` views.
- [ ] Partition filegroup model assessed — partitioning is supported, but the
      filegroup model behind the schemes is not the same.
- [ ] Every finding has a disposition: remediate in source, remediate in
      target, change the application, or accept.

### EP03-S03 — Row-level security re-validation plan

**Intent:** The expense policy depends on the session principal. After
migration those principals are Entra ID identities rather than SQL logins, so
the policy's behaviour is not guaranteed to carry over.
**Requirements:** MIG-004, SEC-004
**Depends on:** EP03-S02
**Size:** S

Acceptance criteria:
- [ ] Behaviour documented for each role under the new identity model.
- [ ] The policy's current **disabled** state is confirmed as intended, or
      changed deliberately.
- [ ] Tests cover each role's visible row set.

### EP03-S04 — Measure the source and establish the baseline

**Intent:** The PRD gives a 100–500 GB range — a factor of five. The rehearsal
and the tier both need the real number.
**Requirements:** DB-002, MIG-006
**Depends on:** —
**Size:** S

Acceptance criteria:
- [ ] Actual database size, row counts per table and growth rate recorded.
- [ ] Current workload profile captured: peak concurrency, read/write mix,
      slowest queries.
- [ ] The baseline is the comparison point for EP14.

### EP03-S05 — Provision the target Azure SQL Database

**Intent:** The database itself, at the tier OD02 sets.
**Requirements:** DB-001, DB-002
**Depends on:** EP00-S03, EP01-S04
**Size:** M

Acceptance criteria:
- [ ] Deployed from Bicep, per environment.
- [ ] Tier and compute as decided, with zone redundancy per EP00-S04.
- [ ] Entra ID administrator configured; SQL authentication disabled or
      justified.

### EP03-S06 — Configure automated backups and retention

**Intent:** The target's backup strategy is defined independently of the
source's existing schedule (PLAN.md section 9.4).
**Requirements:** DB-003, DR-005
**Depends on:** EP03-S05
**Size:** S

Acceptance criteria:
- [ ] Point-in-time restore window configured.
- [ ] Long-term retention assessed and set per OD16.
- [ ] Retention cost included in the OD15 budget.

### EP03-S07 — Temporary migration connectivity

**Intent:** PLAN.md section 8.3 permits an outbound-only, temporary,
encrypted connection — and no permanent Site-to-Site VPN.
**Requirements:** NET-007
**Depends on:** EP01-S05
**Size:** S

Acceptance criteria:
- [ ] Encrypted, outbound from on-premises only.
- [ ] Firewall rules restricted to the migration endpoints.
- [ ] All migration activity logged.
- [ ] **Removal is a cutover checklist item**, not a cleanup task.

### EP03-S08 — Migrate the database to Development

**Intent:** Prove the method end to end where failure is cheap.
**Requirements:** MIG-003, MIG-005
**Depends on:** EP00-S06, EP03-S05, EP03-S07
**Size:** M

Acceptance criteria:
- [ ] Schema and data migrated using the chosen method.
- [ ] Integrity validation passes (EP03-S10).
- [ ] Elapsed time recorded as an input to the rehearsal.

### EP03-S09 — Full-scale cutover rehearsal

**Intent:** PLAN.md section 6.2 requires a rehearsal to *demonstrate* the
window can be met. Measure it; do not estimate it.
**Requirements:** MIG-006
**Depends on:** EP03-S08
**Size:** L

Acceptance criteria:
- [ ] Rehearsed at the **upper end** of the size range, not a subset.
- [ ] Total elapsed time measured and under the 4–8 hour window, with the
      margin stated.
- [ ] Every step timed individually, so the longest pole is known.
- [ ] `migration-cutover.md` runbook written from the rehearsal, including
      the **go/no-go decision point**: who declares it, on what signal, and
      the abort criteria.

### EP03-S10 — Automated integrity validation

**Intent:** A manual spot check is not a data integrity check at this size.
**Requirements:** MIG-003, MIG-004
**Depends on:** EP03-S08
**Size:** M

Acceptance criteria:
- [ ] Row counts per table, source versus target.
- [ ] Aggregate checksums on every fact-bearing table.
- [ ] Object-by-object inventory with nothing missing: tables, indexes, views,
      functions, procedures, roles, partition schemes.
- [ ] Every procedure, view and function executes against the target.
- [ ] Runs as a repeatable suite in `database/operational-erp/Tests/`, not a
      one-off script.

### EP03-S11 — Rollback procedure

**Intent:** The on-premises backup chain is the rollback path, and it stops
being one the moment someone turns it off early.
**Requirements:** MIG-007, MIG-008
**Depends on:** EP03-S09
**Size:** M

Acceptance criteria:
- [ ] `migration-rollback.md` written, with its own decision point and time
      budget inside the outage window.
- [ ] The existing weekly-full / daily-differential / 15-30-minute-log chain
      confirmed operational and **explicitly retained until the new
      environment is validated**.
- [ ] Rollback rehearsed at least once, not only written.

### EP03-S12 — Production cutover and post-migration validation

**Intent:** The migration itself.
**Requirements:** MIG-003, MIG-006, MIG-009
**Depends on:** EP03-S09, EP03-S10, EP03-S11, EP02-S03
**Size:** L

Acceptance criteria:
- [ ] Cutover completed inside the agreed window.
- [ ] Integrity validation passes against Production.
- [ ] ERP business functionality validated (`tests/end-to-end/`).
- [ ] Application compatibility confirmed against the migrated database.
- [ ] Temporary migration connectivity removed.
- [ ] On-premises backup chain retired only after validation sign-off.
