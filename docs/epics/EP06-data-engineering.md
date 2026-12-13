# EP06 — Data Engineering

**Workstream:** WS06
**Size:** L
**Status:** Blocked
**Blocked by:** **OD10** — ingestion frequency and latency

## Goal

Azure Data Factory as the orchestrator, and incremental extraction from the
ERP database into the warehouse. PLAN.md section 11.1.

Pipelines written before OD10 closes will be rewritten: the latency target
determines whether extraction is nightly batch, intra-day incremental or
change-tracking based, and therefore what the source database must expose.

## Stories

### EP06-S01 — Provision Data Factory with a managed VNet

**Intent:** Production's database has no public endpoint, so the managed VNet
and a managed private endpoint are not optional.
**Requirements:** ING-001, ING-005
**Depends on:** EP01-S04
**Size:** M

Acceptance criteria:
- [ ] One factory per environment, deployed from Bicep.
- [ ] Managed VNet enabled, with a managed private endpoint to SQL, storage
      and Key Vault.
- [ ] A pipeline successfully reads the database over the private path.

### EP06-S02 — Resolve the Git integration folder-naming conflict

**Intent:** ADF Git integration writes its own folder names —
`linkedService/`, `dataset/`, `pipeline/`, `trigger/` — and will not use the
plural hyphenated names currently in the repository. Authoring in the portal
against the current layout will not survive.
**Requirements:** ING-001, OPS-005
**Depends on:** EP06-S01
**Size:** S

Acceptance criteria:
- [ ] A decision recorded: either ADF Git integration owns the directory and
      the folder names become ADF's, or the directory is hand-maintained ARM
      fragments and portal authoring is given up.
- [ ] `data-engineering/data-factory/README.md` updated to match reality.
- [ ] The collaboration branch is configured and the Development factory is
      the authoring factory.

> Resolve this **before** anyone authors a pipeline, not after.

### EP06-S03 — Linked services with Managed Identity

**Intent:** No connection string in a linked service definition.
**Requirements:** SEC-002, SEC-003, ING-001
**Depends on:** EP06-S01, EP04-S03
**Size:** M

Acceptance criteria:
- [ ] Every linked service uses a Managed Identity where the target supports
      it.
- [ ] Remaining secrets — S3 only — are referenced from Key Vault, never
      inline.
- [ ] Everything environment-specific is a parameter: no server name, bucket
      name or path hardcoded.

### EP06-S04 — Agree the extraction mechanism (OD10)

**Intent:** Full extraction of a 100–500 GB database is not a daily operation.
The mechanism has to be agreed with whoever owns the source.
**Requirements:** ING-002, ING-009
**Depends on:** EP03-S12
**Size:** M

Acceptance criteria:
- [ ] Latency target agreed per table group, and recorded.
- [ ] Mechanism chosen — watermark column, change tracking or CDC — and the
      source confirmed able to support it.
- [ ] Impact on the operational database measured, not assumed.
- [ ] ADR accepted.

### EP06-S05 — Incremental ERP extraction pipelines

**Intent:** The pipelines that move ERP data.
**Requirements:** ING-002
**Depends on:** EP06-S04, EP06-S03
**Size:** L

Acceptance criteria:
- [ ] Incremental by default, using the agreed mechanism.
- [ ] **Idempotent** — a re-run after partial failure produces the same
      result, not duplicate rows. This is a property of the load procedure;
      retries do not provide it.
- [ ] Parameterized per table, not copy-pasted per table.
- [ ] Partition-aware for the monthly-partitioned tables.

### EP06-S06 — Error handling and retry policy

**Intent:** Retrying the wrong class of failure wastes the window and hides
the cause.
**Requirements:** ING-003
**Depends on:** EP06-S05
**Size:** M

Acceptance criteria:
- [ ] Transient failures — Azure SQL throttling, connection drops — are
      retried with backoff.
- [ ] Constraint violations and schema mismatches **fail immediately**.
- [ ] A pipeline that loads zero rows fails rather than succeeding quietly.
- [ ] Partial failure leaves the target in a known state.

### EP06-S07 — Execution logging

**Intent:** `pipeline-failure-triage.md` will depend entirely on this.
**Requirements:** ING-003, ING-004
**Depends on:** EP06-S05, EP01-S08
**Size:** S

Acceptance criteria:
- [ ] Every execution records run ID, pipeline, parameters, rows read, rows
      written, duration and outcome.
- [ ] Logs land in Log Analytics and are queryable across runs.
- [ ] `pipeline-failure-triage.md` runbook written.

### EP06-S08 — Triggers and schedules

**Intent:** Schedules follow the agreed latency, not the other way round.
**Requirements:** ING-002, ING-009
**Depends on:** EP06-S04, EP06-S05
**Size:** S

Acceptance criteria:
- [ ] Schedules derived from the OD10 targets.
- [ ] Dependencies between pipelines expressed as dependencies, not as
      hopeful timing gaps.
- [ ] **Freshness alerting exists** — a pipeline that never ran raises
      nothing on its own.

### EP06-S09 — Pipeline tests

**Intent:** Component tests for the orchestration layer.
**Requirements:** ING-002, ING-003
**Depends on:** EP06-S05
**Size:** M

Acceptance criteria:
- [ ] Tests in `data-engineering/tests/` cover incremental correctness,
      idempotency on re-run, and retry behaviour.
- [ ] A deliberately injected transient failure is retried; a deliberate
      constraint violation is not.
