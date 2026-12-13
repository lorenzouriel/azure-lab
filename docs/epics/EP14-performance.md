# EP14 — Performance

**Workstream:** WS14
**Size:** M
**Status:** Blocked
**Blocked by:** OD02 (tier), OD09 (warehouse sizing)

## Goal

Establish performance benchmarks before Production deployment, and confirm the
platform supports projected data growth. PLAN.md sections 10.4 and 16.

**Record the numbers, the data volume and the service tier together.** A
benchmark result without its tier and volume cannot be compared to the next
one, which is the only thing a benchmark is for.

## Stories

### EP14-S01 — Source workload baseline

**Intent:** "Faster" and "slower" need a reference point that exists before
the migration.
**Requirements:** DB-002, MIG-009
**Depends on:** EP03-S04
**Size:** S

Acceptance criteria:
- [ ] Current query latency, throughput and concurrency captured from the
      on-premises instance.
- [ ] The slowest and most frequent queries identified.
- [ ] Recorded as the comparison point for EP14-S02.

### EP14-S02 — Post-migration database performance validation

**Intent:** PLAN.md section 6.1 requires database performance to be validated
after migration.
**Requirements:** DB-002, MIG-009
**Depends on:** EP14-S01, EP03-S12
**Size:** M

Acceptance criteria:
- [ ] The same workload run against Azure SQL Database and compared to the
      baseline.
- [ ] Regressions investigated, not averaged away.
- [ ] Tier adequacy confirmed, or a resize proposed with its cost.

### EP14-S03 — Test data at realistic volume

**Intent:** Benchmarking against a Development subset measures nothing useful.
**Requirements:** NFR-002, DEV-008
**Depends on:** EP05-S10
**Size:** M

Acceptance criteria:
- [ ] A dataset at projected volume, including growth, generated
      reproducibly.
- [ ] Data distribution resembles production — skew matters, and the source
      has plenty of it.
- [ ] Generation is repeatable, so a benchmark can be re-run on equivalent
      data.

### EP14-S04 — Warehouse query benchmarks

**Intent:** DW-009 makes this a gate on Production deployment.
**Requirements:** DW-009
**Depends on:** EP07-S05, EP14-S03
**Size:** M

Acceptance criteria:
- [ ] Representative analytical queries benchmarked at realistic volume.
- [ ] Results recorded **with volume and tier**.
- [ ] Targets agreed with the consumers, not set unilaterally.

### EP14-S05 — Columnstore and partitioning effectiveness

**Intent:** DW-005 and DW-006 are design choices whose benefit is measurable.
**Requirements:** DW-005, DW-006
**Depends on:** EP07-S06, EP07-S07
**Size:** M

Acceptance criteria:
- [ ] **Segment elimination demonstrated** on partition-filtered queries.
- [ ] Compression ratio measured.
- [ ] Partition pruning verified on the real query shapes, not a synthetic
      one.
- [ ] Rowstore comparison recorded, so the choice is evidenced.

### EP14-S06 — Ingestion throughput

**Intent:** The load has to finish inside its window at projected volume, not
just at today's.
**Requirements:** ING-009, NFR-002
**Depends on:** EP06-S05, EP14-S03
**Size:** M

Acceptance criteria:
- [ ] Extraction and load throughput measured against the OD10 window.
- [ ] Measured at projected growth volume, with headroom stated.
- [ ] Impact on the operational database measured during extraction.

### EP14-S07 — API load and throttling

**Intent:** API-006 is only real if it has been pushed.
**Requirements:** API-006, NFR-002
**Depends on:** EP09-S07
**Size:** M

Acceptance criteria:
- [ ] Latency percentiles under concurrent load, REST and GraphQL.
- [ ] Throttling engages as configured, and the response is correct rather
      than a timeout.
- [ ] An expensive GraphQL query is **rejected by cost analysis**, not merely
      slow.
- [ ] One heavy consumer does not degrade the warehouse for others.
