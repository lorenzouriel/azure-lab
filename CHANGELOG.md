# Changelog

Notable changes to the platform. Infrastructure, schema and pipeline changes
belong here; documentation-only changes do not.

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
This project does not yet version releases — entries are grouped under
`Unreleased` until a release process is defined with WS12.

## Unreleased

### Added

- Repository structure for all fourteen workstreams, with per-directory
  documentation stating scope, requirements and blocking open decisions.
- Requirements traceability: 113 requirement IDs derived from PLAN.md, each
  mapped to a workstream, an implementing path and a verifying test.
- Architecture decision records, including the five below.
- `database/data-warehouse/` — empty project structure for the analytical
  model (WS07).

### Changed

- ERP SQL project moved from `database/` to `database/operational-erp/`,
  keeping its SSDT folder layout (`Tables/`, `Indexes/`, `Storage/`, `Views/`,
  `Functions/`, `StoredProcedures/`, `Security/`, `PostDeployment/`) and
  gaining a `Tests/` folder. All 37 `Build`/`PostDeploy` paths unchanged; no
  SQL file content changed.
- `database/data-warehouse/` mirrors the same layout, with `Tables/` split
  into `Dimensions/` and `Facts/`.
- `rcd_erp.sln` → `database/rcd.sln`, and its project type GUID corrected from
  the classic SSDT value to the SDK-style `Microsoft.Build.Sql` value
  (`42EA0DBD-9CF1-443E-919E-BE9C484E4577`).
- `rcd_erp.sqlproj` `DSP` is now overridable from the command line, so the
  project can be built against Azure SQL Database as a compatibility gate.

### Known issues

- **The data generator is missing.** `rcd_erp.sqlproj` references five
  `generator.*` files that were never committed and are not in git history:
  `Security/generator.sql`, `Functions/generator.fn_rand.sql`,
  `Functions/generator.fn_id.sql`,
  `StoredProcedures/generator.usp_seed.sql`,
  `StoredProcedures/generator.usp_tick.sql`. Their `Build` items are
  commented out, which removed five of the six build errors; the sixth remains
  because `Security/roles.sql` still grants `EXECUTE ON SCHEMA::[generator]`.
  There is currently no data loader.

