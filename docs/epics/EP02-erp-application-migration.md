# EP02 — ERP Application Migration

**Workstream:** WS02
**Size:** L
**Status:** Blocked
**Blocked by:** **OD01** — the application's technology stack and hosting
service are unknown

## Goal

Host the existing ERP application in Azure with private connectivity to Azure
SQL Database. PLAN.md section 5.3.

**No application source lives in this repository.** The application is
migrated, not built, so this epic is a hosting module plus a deployment
pipeline. The constraints any hosting choice must meet are in
[../../infrastructure/README.md](../../infrastructure/README.md).

Only EP02-S01 can start before OD01 — and it is what OD01 needs in order to be
decided at all.

## Stories

### EP02-S01 — Assess the existing application

**Intent:** OD01 cannot be decided without facts the PRD does not state. This
story produces them.
**Requirements:** APP-001
**Depends on:** —
**Size:** M

Acceptance criteria:
- [ ] Current stack, runtime and OS documented.
- [ ] Containerizable, or VM-only, with the reason.
- [ ] **Session and state model** documented — it determines whether the
      application can scale out and survive a failover.
- [ ] **Connection handling** documented — specifically whether it retries
      transient faults. Azure SQL Database throttles and fails over in ways an
      on-premises instance does not, and an application without a retry policy
      will appear to break at random.
- [ ] Integration points and outbound dependencies listed.
- [ ] Each of the five fixed constraints assessed as met, met-with-change, or
      not met.

> Any "met-with-change" is a scope conflict against PLAN.md section 3.2, which
> places application redesign out of scope. Raise it; do not absorb it.

### EP02-S02 — Provision the application hosting

**Intent:** The compute the application runs on.
**Requirements:** APP-001
**Depends on:** EP00-S05, EP01-S04
**Size:** M

Acceptance criteria:
- [ ] Deployed from Bicep, per environment.
- [ ] VNet integrated.
- [ ] A user-assigned managed identity attached.

### EP02-S03 — Private connectivity to Azure SQL Database

**Intent:** Production's database has no public endpoint; the application must
reach it over the private path or not at all.
**Requirements:** APP-002
**Depends on:** EP02-S02, EP03-S08
**Size:** S

Acceptance criteria:
- [ ] The application connects over the private endpoint.
- [ ] A test asserts it cannot connect over a public endpoint.
- [ ] Connection string resolves via the private DNS zone.

### EP02-S04 — Application secrets in Key Vault

**Intent:** No credential in configuration, per PLAN.md section 8.4.
**Requirements:** APP-003
**Depends on:** EP02-S02, EP04-S03
**Size:** S

Acceptance criteria:
- [ ] Secrets read from Key Vault via the managed identity at runtime.
- [ ] No secret in app settings, config files or the repository.
- [ ] Database authentication uses an Entra ID identity where the application
      supports it.

### EP02-S05 — Application Insights instrumentation

**Intent:** APM is a PRD requirement, not an optional extra.
**Requirements:** APP-004, API-008
**Depends on:** EP02-S02, EP01-S08
**Size:** S

Acceptance criteria:
- [ ] Request rate, latency distribution, error rate and dependency failures
      visible.
- [ ] Database calls appear as tracked dependencies.
- [ ] Both environments instrumented.

### EP02-S06 — Failover resilience

**Intent:** A 30-minute RTO is not met by an application that needs a manual
restart after the database fails over.
**Requirements:** HA-004
**Depends on:** EP02-S03, EP13-S04
**Size:** M

Acceptance criteria:
- [ ] A deliberate failover is triggered and the application reconnects with
      no human intervention.
- [ ] Recovery time measured and recorded against HA-002.
- [ ] Transient-fault retry behaviour confirmed under throttling, not only
      under failover.

### EP02-S07 — Application deployment pipeline

**Intent:** PLAN.md section 15 requires automated deployment; manual
deployment also means standing Production rights for a human.
**Requirements:** APP-005, OPS-006
**Depends on:** EP02-S02, EP12-S01
**Size:** M

Acceptance criteria:
- [ ] Development deploys from CI with no manual step.
- [ ] Production requires a recorded approval.
- [ ] Rollback procedure documented and exercised once.
