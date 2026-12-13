# EP13 — Reliability

**Workstream:** WS13
**Size:** L
**Status:** Blocked
**Blocked by:** **OD05, OD06** (HA/DR architecture), OD16 (retention)

## Goal

Meet RPO 0 and RTO 30 minutes for in-region failures, and a documented, tested
recovery path for regional disaster. PLAN.md section 9.

> PLAN.md section 9.3 contradicts section 9.1 on whether zero data loss
> applies regionally. **EP00-S01 resolves that before anything here starts** —
> this epic cannot be designed against a contradiction.

A target nobody measures is a hope. Every criterion below is measured.

## Stories

### EP13-S01 — Zone redundancy

**Intent:** The in-region availability mechanism.
**Requirements:** HA-003, HA-001
**Depends on:** EP00-S04, EP03-S05
**Size:** M

Acceptance criteria:
- [ ] Zone redundancy enabled where the chosen tier supports it, or its
      absence justified against HA-001.
- [ ] Availability-zone failure behaviour documented.
- [ ] Cost delta recorded against OD15.

### EP13-S02 — Failover group or geo-replication

**Intent:** The regional recovery mechanism.
**Requirements:** DR-002, DR-001
**Depends on:** EP00-S04, EP13-S01
**Size:** M

Acceptance criteria:
- [ ] Secondary region deployed with the mechanism OD06 chose.
- [ ] Replication lag monitored, and alerting when it exceeds the regional
      RPO.
- [ ] Connection-string and DNS behaviour on failover documented — what the
      application sees, and whether it needs to do anything.

### EP13-S03 — In-region failover test

**Intent:** HA-002 asks for a 30-minute RTO. This story produces the number.
**Requirements:** HA-001, HA-002
**Depends on:** EP13-S01
**Size:** M

Acceptance criteria:
- [ ] A failover is deliberately triggered for each in-scope in-region
      scenario from EP00-S02.
- [ ] **Recovery time measured**, including detection, and compared against
      30 minutes.
- [ ] **Data loss measured and confirmed zero.**
- [ ] `in-region-failover.md` runbook written, with its decision point: who
      declares it, on what signal, and the abort criteria.

### EP13-S04 — Application failover resilience

**Intent:** A 30-minute RTO is not met by an application that needs a manual
restart.
**Requirements:** HA-004
**Depends on:** EP13-S03, EP02-S02
**Size:** M

Acceptance criteria:
- [ ] The application reconnects with no human intervention.
- [ ] Connection retry and throttling behaviour verified.
- [ ] Measured end-to-end recovery, application included, under 30 minutes.

### EP13-S05 — Regional failover test

**Intent:** DR-003 requires the procedure to be tested, not just written.
**Requirements:** DR-001, DR-003
**Depends on:** EP13-S02
**Size:** L

Acceptance criteria:
- [ ] A regional failover is exercised in a non-Production environment at
      minimum.
- [ ] Measured RTO and actual data loss compared against the OD05 targets.
- [ ] Failback path tested too — failing over is half the procedure.
- [ ] `regional-failover.md` runbook written.

### EP13-S06 — Backup retention and long-term retention

**Intent:** OD16.
**Requirements:** DR-005, DB-003
**Depends on:** EP03-S06
**Size:** S

Acceptance criteria:
- [ ] Point-in-time retention window set.
- [ ] Long-term retention policy set, with the regulatory basis from OD17.
- [ ] Cost included in OD15.
- [ ] ADR accepted.

### EP13-S07 — Restore testing

**Intent:** A restore procedure that has never been run does not satisfy
DR-004.
**Requirements:** DR-004
**Depends on:** EP03-S06
**Size:** M

Acceptance criteria:
- [ ] A point-in-time restore is performed to a new database.
- [ ] Data integrity verified against a known point.
- [ ] **Elapsed time measured** against the RTO.
- [ ] `point-in-time-restore.md` runbook written, **recording when it was last
      executed** — not just last edited.

### EP13-S08 — Warehouse and storage recovery

**Intent:** The warehouse is rebuildable from the source, which is a different
recovery story from the ERP database — and cheaper, if the rebuild time is
known.
**Requirements:** DR-004, DW-008
**Depends on:** EP07-S08
**Size:** M

Acceptance criteria:
- [ ] A decision recorded: restore the warehouse from backup, or rebuild it
      from the source.
- [ ] If rebuild: the full reload is timed, and that time is its RTO.
- [ ] Landing zone and document storage redundancy configured — the raw
      documents are the only copy some of them have.

### EP13-S09 — DR test schedule

**Intent:** DR tested once at go-live is DR that worked once, a year ago.
**Requirements:** DR-003, DR-004
**Depends on:** EP13-S05, EP13-S07
**Size:** S

Acceptance criteria:
- [ ] `dr-test-schedule.md` in [../operations/](../operations/) with a
      cadence, an owner, and recorded results per run.
- [ ] Every runbook carries a last-executed date.

### EP13-S10 — Operational readiness

**Intent:** PLAN.md section 20 makes documented operational procedures a
success criterion.
**Requirements:** OPS-009, DR-003
**Depends on:** EP13-S03, EP13-S05, EP13-S07
**Size:** M

Acceptance criteria:
- [ ] All ten required runbooks in [../runbooks/](../runbooks/) written.
- [ ] `on-call.md` defines rotation, escalation and severity.
- [ ] Each runbook has been followed at least once by somebody who did not
      write it — the real test of whether it is followable.
