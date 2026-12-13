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

### Removed

- **The data generator.** `rcd_erp.sqlproj` declared a `generator` schema with
  `fn_rand`, `fn_id`, `usp_seed` and `usp_tick`, but none of those five files
  was ever committed and none is in git history. The `Build` items, the
  schema reference and the `GRANT EXECUTE ON SCHEMA::[generator]` in
  `Security/roles.sql` have all been removed, which clears the last build
  error. There is no data loader; DEV-008 is now build-from-scratch work.
