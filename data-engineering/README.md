# Data engineering — WS05, WS06, WS08

Orchestration, ingestion, transformation, quality and data protection.
Covers PLAN.md sections 7, 11 and parts of 10.

| Path | Workstream | Contents |
|---|---|---|
| [data-factory/](data-factory/) | WS06 | Pipelines, datasets, linked services, triggers, IRs |
| [ingestion/](ingestion/) | WS08 | Source-specific ingestion configuration |
| [transformations/](transformations/) | WS06 | Transformation logic between landing and warehouse |
| [data-quality/](data-quality/) | WS06, WS07 | Quality rules and validation |
| [data-masking/](data-masking/) | WS05 | Classification, masking rules, the refresh pipeline |
| [synthetic-data/](synthetic-data/) | WS05 | Subsetting rules and synthetic generation |
| [tests/](tests/) | WS06 | Pipeline and ingestion tests |

The warehouse schema itself is **not** here — it is a SQL project at
[../database/data-warehouse/](../database/data-warehouse/) (ADR-0005). This
directory moves data into it.

Architecture: [../docs/architecture/data-architecture.md](../docs/architecture/data-architecture.md).

## Structured and unstructured paths are separate

PLAN.md section 11.3 requires it. Structured ERP data goes to the star schema;
documents go to the AI platform. They share nothing past the orchestrator —
different failure modes, schedules, validation and consumers. One pipeline
serving both produces something nobody can reason about.

## Blocked on

- **OD10** — ingestion frequency and latency. Until agreed, trigger schedules
  and the choice between batch and incremental extraction cannot be fixed.
  Pipelines written before this will be rewritten.
- **OD08** — refresh and masking implementation.
- **OD17** — the classification standard that decides which columns are
  sensitive. Masking cannot be written against a guess.
