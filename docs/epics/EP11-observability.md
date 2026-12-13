# EP11 — Observability

**Workstream:** WS11
**Size:** M
**Status:** Blocked
**Blocked by:** OD14 — retention and alert thresholds

## Goal

Centralized monitoring across infrastructure, database, application, APIs, ADF
and AI, in both environments. PLAN.md section 14.

**This epic is not a phase.** Monitoring added after a workstream ships is
monitoring nobody designed for. Each story here lands alongside the workstream
it observes.

## Stories

### EP11-S01 — Decide retention and alert thresholds (OD14)

**Intent:** Log Analytics ingestion and retention are a real recurring cost
and belong in the OD15 budget — decide them together rather than discovering
the bill.
**Requirements:** OBS-006
**Depends on:** EP00-S11
**Size:** S

Acceptance criteria:
- [ ] Retention per data type, satisfying the OD17 audit requirements.
- [ ] Ingestion volume estimated and costed.
- [ ] Alert thresholds agreed **with their reasoning**.
- [ ] ADR accepted.

### EP11-S02 — Centralized log collection

**Intent:** OBS-002.
**Requirements:** OBS-002, OBS-005
**Depends on:** EP01-S08
**Size:** M

Acceptance criteria:
- [ ] Diagnostic settings on every resource, in both environments.
- [ ] Logs queryable across workloads from one workspace per environment.
- [ ] A new resource without diagnostics is caught by policy, not by review.

### EP11-S03 — Database monitoring

**Intent:** DB-005.
**Requirements:** DB-005
**Depends on:** EP03-S05, EP11-S02
**Size:** M

Acceptance criteria:
- [ ] vCore/DTU utilization, blocking, deadlocks, failed connections, query
      duration and storage growth visible.
- [ ] Query Store enabled and retained.
- [ ] Saved queries in `monitoring/queries/`.

### EP11-S04 — Pipeline and data quality monitoring

**Intent:** A pipeline that fails raises an error; a pipeline that never ran
raises nothing. The second case is the one that goes unnoticed for days.
**Requirements:** ING-004, DW-007
**Depends on:** EP06-S07, EP07-S09
**Size:** M

Acceptance criteria:
- [ ] Pipeline outcome, duration against its window, rows moved and retry
      counts visible.
- [ ] Failed quality checks visible **by rule**.
- [ ] **Freshness alerting** catches a pipeline that did not run at all.

### EP11-S05 — Security and access monitoring

**Intent:** NET-006, and the controls that EP04 and EP05 depend on.
**Requirements:** NET-006, AI-007, DEV-007
**Depends on:** EP04-S07, EP11-S02
**Size:** M

Acceptance criteria:
- [ ] Failed authentications, VPN connections, Key Vault access and policy
      violations visible.
- [ ] **Every Development refresh and its masking-gate result** is visible. A
      refresh that aborted at the gate is a security event worth a look, not
      just a failed job.
- [ ] Alert on any attempt to reach Production from a Development identity or
      address range.

### EP11-S06 — Dashboards

**Intent:** OBS-003. In version control, because a portal-built dashboard is
lost the next time the environment is rebuilt.
**Requirements:** OBS-003
**Depends on:** EP11-S03, EP11-S04
**Size:** M

Acceptance criteria:
- [ ] Dashboards per audience: platform health, data pipeline, API consumers,
      cost.
- [ ] Definitions committed to `monitoring/dashboards/` and deployed from CI.

### EP11-S07 — Alert rules and action groups

**Intent:** An alert with no documented response is a notification, and
notifications get muted.
**Requirements:** OBS-004
**Depends on:** EP11-S01, EP11-S06
**Size:** M

Acceptance criteria:
- [ ] **Alerts on symptoms, not causes** — "the nightly load did not finish by
      06:00", not "CPU above 80%".
- [ ] **Every rule names its runbook.**
- [ ] Severity levels mean something, with the highest reserved for things
      that wake someone, and few enough to stay credible.
- [ ] A test alert is delivered end to end.

### EP11-S08 — Cost monitoring

**Intent:** PLAN.md section 20 makes controlled cost a success metric.
**Requirements:** NFR-004, NFR-003
**Depends on:** EP01-S07, EP00-S10
**Size:** S

Acceptance criteria:
- [ ] Spend reported **by tag** — which is why the tagging policy is enforced.
- [ ] Budget alerts configured per environment.
- [ ] `cost-review.md` in [../operations/](../operations/) with a cadence and
      an owner.
- [ ] The easily-missed costs appear: Log Analytics ingestion, S3 egress,
      cross-region transfer, the self-hosted runner.
