# ADR-0004: Keep the whole platform in one repository

- **Status:** Accepted
- **Date:** 2026-12-12
- **Open decision:** —
- **Requirements:** OPS-001, OPS-003

## Context

The project spans fourteen workstreams (PLAN.md section 17): infrastructure,
two database projects, migration tooling, ingestion pipelines, a warehouse,
two APIs, an AI platform, observability configuration and CI/CD.

These are not independent. A change to the ERP source schema invalidates the
extraction pipeline, the warehouse load and the API contract above it. The
PRD's acceptance criteria (section 18) are mostly cross-cutting — "unmasked
Production data prevented from reaching Development" is simultaneously a
networking, pipeline and masking requirement.

## Decision

One repository, with top-level directories per concern as listed in
[../../../README.md](../../../README.md).

Tests live with the component they test — `database/*/Tests/`,
`data-engineering/tests/`, `apis/tests/`, `ai-engineering/tests/`. Only tests
that span components live in the top-level `tests/`.

## Alternatives considered

| Option | Why not |
|---|---|
| A repository per workstream | A schema change would need fourteen coordinated pull requests, and the traceability matrix would have nowhere to live. The workstreams share a release cadence; they do not share nothing. |
| One repository, one SQL project for ERP and warehouse | Different grains, different indexing strategies, different deployment lifecycles, and the warehouse must be deployable without touching the operational database. Merging them couples the riskiest deployment in the project to the most frequent one. See ADR-0005. |
| Split infrastructure from application code | The usual argument is a different review audience. Here the same small team owns both, and `what-if` on a pull request is more useful when the template and the code depending on it move together. |

## Consequences

Pull requests can span concerns, so CI must be path-filtered — a change to
`docs/` should not run the warehouse benchmarks.

Access control is repository-wide. If a workstream later needs restricted
access — for example if OD17 imposes separation of duties on who may change
masking rules — that is an argument for extracting that directory, and this
ADR should be revisited rather than worked around.

The repository holds several languages and build systems. Each top-level
directory carries a README stating what it is and how it is built, so nobody
has to infer the toolchain from file extensions.

## Validation

A schema change to the ERP database, its extraction pipeline and the warehouse
model lands as a single reviewable pull request, and CI runs only the affected
workflows.
