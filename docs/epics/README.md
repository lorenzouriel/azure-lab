# Epics and stories

A delivery breakdown of [PLAN.md](../../PLAN.md). Fifteen epics, one per
workstream (PLAN.md section 17) plus EP00 for the decisions the PRD defers.

Every story traces to at least one requirement ID in
[../prd/requirements.md](../prd/requirements.md). That mapping is the point of
this breakdown: a story with no requirement is scope creep, and a requirement
with no story will not get built.

**Nothing here is estimated or scheduled.** Sizes are relative (S/M/L/XL), not
points, and no sprint, team or date is assumed — PLAN.md section 19 leaves
OD15 (budget) open, so capacity is unknown.

## Epics

| ID | Epic | WS | Size | Blocked by | Stories |
|---|---|---|---|---|---|
| [EP00](EP00-architecture-and-decisions.md) | Architecture and Decisions | — | L | — | 11 |
| [EP01](EP01-azure-foundation.md) | Azure Foundation | WS01 | L | EP00 | 9 |
| [EP02](EP02-erp-application-migration.md) | ERP Application Migration | WS02 | L | OD01 | 7 |
| [EP03](EP03-erp-database-migration.md) | ERP Database Migration | WS03 | XL | OD02, OD03, OD07 | 12 |
| [EP04](EP04-security.md) | Security | WS04 | L | OD17 | 10 |
| [EP05](EP05-development-environment.md) | Development Environment | WS05 | L | OD04, OD08, OD17 | 10 |
| [EP06](EP06-data-engineering.md) | Data Engineering | WS06 | L | OD10 | 9 |
| [EP07](EP07-data-warehouse.md) | Data Warehouse | WS07 | XL | OD09 | 11 |
| [EP08](EP08-data-integration.md) | Data Integration | WS08 | M | OD10, ING-006 gap | 7 |
| [EP09](EP09-data-apis.md) | Data APIs | WS09 | L | OD11 | 9 |
| [EP10](EP10-ai-engineering.md) | AI Engineering | WS10 | XL | OD12 | 11 |
| [EP11](EP11-observability.md) | Observability | WS11 | M | OD14 | 8 |
| [EP12](EP12-devops.md) | DevOps | WS12 | L | OD13 (CI/CD half) | 10 |
| [EP13](EP13-reliability.md) | Reliability | WS13 | L | OD05, OD06, OD16 | 10 |
| [EP14](EP14-performance.md) | Performance | WS14 | M | OD02, OD09 | 7 |

141 stories.

## Story format

    ### EP01-S03 — Short imperative title

    **Intent:** why this exists, in one sentence.
    **Requirements:** NET-002
    **Depends on:** EP01-S01
    **Size:** S

    Acceptance criteria:
    - [ ] Something a reviewer can check or re-run.

No "As a user I want…" boilerplate. Most of this platform has no end user —
it has a DBA, a pipeline and an on-call engineer — and forcing the form onto
an enabler story buries the intent in ceremony. Where a story does have a real
actor, **Intent** names them.

Acceptance criteria are written so that a reviewer can **check** them. "Private
endpoint configured" is not a criterion; "connecting to the public endpoint is
refused" is.

## Sequencing

    EP00 ──┬── EP01 ──┬── EP04 ──┬── EP05
           │          │          ├── EP03 ──┬── EP06 ──┬── EP07 ──┬── EP09
           │          │          │          │          │          └── EP14
           │          │          └── EP02   └── EP08 ──┴── EP10
           │          └── EP12
           └────────────── EP11 ─── (spans everything)
                          EP13 ─── (spans EP01, EP03)

**The critical path runs EP00 → EP01 → EP03 → EP06 → EP07.** Everything that
produces business value sits behind the database migration, and the migration
sits behind the foundation.

**One thing can start today, with no Azure resource and no decision:**
EP03-S01, the compatibility assessment. Part of it is already automated and
passing — see EP03.

EP11 (Observability) and EP13 (Reliability) are drawn as spanning because they
are not phases. Monitoring added after a workstream ships is monitoring nobody
designed for, and DR tested after cutover is DR nobody has rehearsed.

## Definition of Ready

A story may be started when:

1. Its blocking open decisions are resolved and the ADR is **Accepted** — not
   Proposed (see [../architecture/architecture-decisions/](../architecture/architecture-decisions/)).
2. Its requirement IDs are real and listed in the traceability matrix.
3. Its acceptance criteria are checkable, not aspirational.
4. Its dependencies are done, or explicitly waived in writing.

## Definition of Done

1. Acceptance criteria met and demonstrated, not asserted.
2. Deployed to **Development before Production**, with no manual portal steps.
3. Tests added in the path named by the traceability matrix's "Verified by"
   column, and they would fail without the change.
4. The traceability matrix row moved to `Built`, or `Verified` where a test
   proves it.
5. Documentation updated — the README of any directory whose purpose changed.
6. For anything touching data protection: a reviewer who knows the
   classification standard has approved it.

## Status legend

`Not started` · `Blocked` (on a decision or dependency) · `In progress` ·
`Done`

All 141 stories are `Not started`. Where a story is additionally `Blocked`,
the epic says what on.
