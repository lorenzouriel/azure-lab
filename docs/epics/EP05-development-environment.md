# EP05 — Development Environment

**Workstream:** WS05
**Size:** L
**Status:** Blocked
**Blocked by:** **OD17** (classification standard), OD04 (region), OD08
(implementation)

## Goal

A Development environment holding a masked, representative subset of ERP data
in an international region, which unmasked Production data cannot reach.
PLAN.md section 7.

The requirement that shapes the whole epic:

> Apply static masking **before** data is transferred to the international
> Development environment. (PLAN.md section 7.2)

Masking is not a convenience here — it is the control that makes the
cross-border transfer permissible at all. **The order is the control.** Build
it so the failure mode is "the refresh fails", never "unmasked data arrived".

## Stories

### EP05-S01 — Deploy the Development environment

**Intent:** The environment itself, cost-optimized but not functionally
different from Production.
**Requirements:** ENV-004, NFR-003
**Depends on:** EP00-S07, EP01-S02
**Size:** M

Acceptance criteria:
- [ ] Resource group, VNet, Key Vault, identities and monitoring deployed to
      the region OD04 chose.
- [ ] Smaller SQL tier, shorter retention, no zone redundancy — acceptable
      because the data is masked and reproducible.
- [ ] **Every service Production uses is present.** A cheaper region missing
      one is a different environment, not a cheaper one.
- [ ] Cost recorded against the OD15 budget.

### EP05-S02 — Classify every column in the nine ERP tables

**Intent:** Masking cannot be written against a guess at what is sensitive,
and every other data-protection control depends on this list.
**Requirements:** DEV-003, SEC-007
**Depends on:** EP00-S11
**Size:** M

Acceptance criteria:
- [ ] Every column classified Public, Internal, Confidential or Restricted.
- [ ] Particular attention to: employee identifiers and attendance, the RCD
      Card transaction data, expense records under the RLS policy, and
      **performance review free text** — unstructured text cannot be masked by
      substitution without destroying its usefulness, and it is the field most
      likely to contain something that should never leave the country.
- [ ] Published in `security/policies/`.
- [ ] **A new column defaults to Confidential**, so a missed classification
      produces an unusable Development value rather than a leak.

### EP05-S03 — Define the subset selection rules

**Intent:** A random sample breaks referential integrity and loses exactly the
cases developers need.
**Requirements:** DEV-001, DEV-002
**Depends on:** EP03-S02
**Size:** M

Acceptance criteria:
- [ ] Selection is by business scenario from named anchor entities, then
      follows foreign keys transitively.
- [ ] `production_runs` → `quality_checks` is preserved intact — it is the one
      enforced parent/child relationship, on composite key `(id, started_at)`.
- [ ] Reference and lookup rows included in full.
- [ ] **Awkward cases included deliberately:** declined card transactions,
      maintenance events whose `factory` disagrees with the machine's own
      prefix, yield above 100%, rows at partition boundaries, and the
      non-ASCII `MCH-SÃO-NNN` machine identifiers.
- [ ] **Reproducible:** the same rules against the same source produce the
      same subset, or a bug appearing after a refresh cannot be told apart
      from a bug in the code.

### EP05-S04 — Implement static masking rules

**Intent:** Static masking rewrites stored values, so the Development database
never contains the real data. Dynamic masking leaves it in the table.
**Requirements:** DEV-003
**Depends on:** EP05-S02
**Size:** L

Acceptance criteria:
- [ ] Every Confidential and Restricted column has a rule.
- [ ] **Deterministic** where a join depends on the value — the same input
      gives the same output in every table, or referential integrity breaks.
- [ ] **Format-preserving** where the application validates format.
- [ ] **Irreversible** — no key held anywhere mapping masked values back.
- [ ] Distribution-preserving where realism matters for performance testing.
- [ ] Azure SQL Dynamic Data Masking is **not** used as a substitute.

### EP05-S05 — Masking verification gate

**Intent:** Step 5 of the pipeline is a gate, not a report. This is the
single control standing between Production data and another country.
**Requirements:** DEV-004, DEV-005
**Depends on:** EP05-S04
**Size:** M

Acceptance criteria:
- [ ] An automated check asserts no classified column retains a Production
      value.
- [ ] If it fails, **the refresh aborts and nothing leaves the region**.
- [ ] The same assertions live in `database/operational-erp/Tests/`, so adding
      a sensitive column to the schema fails the test suite rather than
      silently shipping unmasked.
- [ ] Verified against the **loaded** Development database, not only the
      extract.

### EP05-S06 — Build the refresh pipeline

**Intent:** Masking must run inside the Production region and push outward.
**Requirements:** DEV-004, DEV-007
**Depends on:** EP05-S03, EP05-S05, EP06-S01
**Size:** L

Acceptance criteria:
- [ ] Restore, subset, mask and verify all happen **in-region**; only the
      verified masked extract crosses the border.
- [ ] Development holds no credential, route or identity that can read
      Production.
- [ ] Every intermediate — in-region restore, subset, pre-masking extract — is
      **deleted on completion, as a success criterion**. A forgotten unmasked
      extract in a storage account is the same exposure as an unmasked
      database.

### EP05-S07 — Refresh authorization

**Intent:** On demand only. A scheduled refresh is a standing automated export
of Production data across a border, and nobody reviews it the day it goes
wrong.
**Requirements:** DEV-006
**Depends on:** EP05-S06, EP04-S01
**Size:** S

Acceptance criteria:
- [ ] Manual trigger only — **no schedule trigger exists**.
- [ ] Restricted to an Entra ID DBA group, enforced by RBAC rather than by
      convention about who runs the script.
- [ ] The initiating identity is recorded.
- [ ] An unauthorized attempt is refused, and the refusal is visible in the
      audit log.

### EP05-S08 — Refresh history and failure handling

**Intent:** Refresh is destructive to Development. A failure part-way through
leaves it neither the old data nor the new, which is worse than either.
**Requirements:** DEV-007
**Depends on:** EP05-S06
**Size:** M

Acceptance criteria:
- [ ] Each run records: run ID, initiating identity, timings, source point in
      time, **subset rule version, masking rule version**, row counts per
      table, every validation result, outcome, and intermediate deletion.
- [ ] The previous Development state stays recoverable until the new load
      passes validation, then is promoted.
- [ ] Rollback restores the previous state; it does not re-run the refresh,
      because whatever failed will fail again.
- [ ] `dev-data-refresh.md` runbook written.

### EP05-S09 — Post-load integrity validation

**Intent:** Verified after loading, not assumed from the selection logic.
**Requirements:** DEV-002, DEV-007
**Depends on:** EP05-S06
**Size:** S

Acceptance criteria:
- [ ] Every foreign key in the Development database resolves.
- [ ] Row counts match what was transferred.
- [ ] Representative business scenarios confirmed present.

### EP05-S10 — Synthetic data generation

**Intent:** The ERP project once declared a `generator` schema, but those
files were never committed and have been removed. This is build-from-scratch
work, not recovery.
**Requirements:** DEV-008
**Depends on:** EP05-S03
**Size:** L

Acceptance criteria:
- [ ] Generates volume for performance testing, scenarios Production has not
      produced, and replacements for free text that cannot be masked.
- [ ] **Reproducible from a seed** — the same seed yields the same dataset.
      This is the property the old design singled out, and it is what lets a
      data problem be told apart from a code problem.
- [ ] A decision recorded on whether generation lives in the database, where
      it cannot drift from the schema it fills, or outside it.
- [ ] Generated data is recognizable as synthetic — it must never be mistaken
      for real ERP data.
