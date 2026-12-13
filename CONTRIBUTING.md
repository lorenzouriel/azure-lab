# Contributing

## Before you start

1. Read [PLAN.md](PLAN.md) for the requirement your change serves, and find
   its ID in [docs/prd/requirements.md](docs/prd/requirements.md).
2. Check whether the work is blocked by an open decision —
   [docs/prd/workstreams.md](docs/prd/workstreams.md) lists them per
   workstream. If it is, the decision comes first, as an ADR.
3. A change with no requirement behind it needs a reason in the pull request.

## Decisions

Anything architecturally significant gets an ADR in
[docs/architecture/architecture-decisions/](docs/architecture/architecture-decisions/),
using its `template.md`. Do not build on a `Proposed` ADR — get it accepted
first. ADRs are immutable once accepted: reverse one by writing a new ADR and
marking the old one superseded.

## Pull requests

- One concern per pull request. The repository holds several toolchains
  (ADR-0004), and CI is path-filtered — keep a change inside the paths it
  needs.
- Fill in [the template](.github/pull_request_template.md). The requirement ID
  and the Development-before-Production checkbox are not optional.
- Infrastructure changes must show their `what-if` output. An unexpected diff
  on an unchanged template means drift — investigate it, do not approve past
  it.
- Database changes state their rollback. Redeploying an earlier dacpac does
  not restore a dropped column; database rollback is a restore procedure.

## Hard rules

**No secrets, ever.** Not in code, config, templates, pipeline definitions,
test fixtures or commit messages. Secrets live in Key Vault and are read
through Managed Identity or OIDC. If you need a credential in CI, you need a
different design.

**No production data, ever.** No extracts, backups, `.csv` dumps or masked
samples. `.gitignore` blocks the common cases; it is not a safety net you
should be testing.

**Development before Production.** Always, including changes that look
trivial.

**Masking before transfer.** Any change touching
[data-engineering/data-masking/](data-engineering/data-masking/) is a data
protection change. It needs a reviewer who knows the classification standard,
and the masking assertions in `database/operational-erp/Tests/` must pass.

## Conventions

- Azure resource names and tags: [docs/architecture/overview.md](docs/architecture/overview.md).
- SQL: `schema.object`, `usp_` procedures, `fn_` functions, `pf_` partition
  functions. The warehouse adds `dim_` and `fact_`.
- Folder names are lower case and hyphenated **outside** `database/`. The two
  SQL projects keep the SSDT convention — `Tables/`, `Views/`,
  `StoredProcedures/` — because inside a SQL project you follow the SQL
  project convention. See
  [ADR-0005](docs/architecture/architecture-decisions/0005-sql-project-layout.md).
- Markdown: one sentence per line is not required, but keep lines under ~80
  characters so diffs stay readable.
