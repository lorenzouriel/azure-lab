# Data masking and the Development refresh — WS05

Column classification, static masking rules, and the controlled pipeline that
populates the Development database. Covers PLAN.md section 7
(DEV-003 … DEV-007).

## The requirement that shapes everything here

> Apply static masking **before** data is transferred to the international
> Development environment. (PLAN.md section 7.2)

Development sits in a different country from Production (PLAN.md section 7.3).
Masking is therefore not a convenience — it is the control that makes the
cross-border transfer permissible at all. And PLAN.md section 7.1 requires
unmasked Production data to be **incapable** of reaching Development
(DEV-005), not merely unlikely to.

"Incapable" is a design constraint: masking runs inside the Production region,
and Development holds no credential, route or identity that can read
Production. A pipeline that copies first and masks second satisfies neither
DEV-004 nor DEV-005, even if the masked result looks identical. **The order is
the control.**

Build it so the failure mode is "the refresh fails", never "unmasked data
arrived".

## Static, not dynamic

PLAN.md section 7.1 specifies **static** masking, and the distinction is the
point: static masking rewrites the stored values, so the Development database
never contains the real data. Dynamic masking hides values at query time while
the real data stays in the table, one permission change away from being
readable.

For a database that leaves the country, only static masking is a control. Do
not substitute Azure SQL Database's Dynamic Data Masking for this requirement
— it is a complement in Production, not a replacement here.

## Classification comes first

Every column in the nine ERP tables gets a classification before any masking
rule is written. The standard comes from **OD17**; masking cannot be written
against a guess at what is sensitive.

| Class | Treatment |
|---|---|
| Public | Copy unchanged |
| Internal | Copy unchanged unless it identifies a person indirectly |
| Confidential | Mask |
| Restricted | Mask, or exclude the column entirely |

Columns needing attention on a first read of the schema: employee identifiers
and attendance records, performance review text and ratings, RCD Card
transaction data, and expense records subject to the row-level security policy
in `../../database/operational-erp/Security/security.expense_access_policy.sql`.

**Performance review free text deserves specific thought.** Unstructured text
cannot be masked by substitution without destroying its usefulness, and it is
the field most likely to contain something that should never leave the
country. Replacing it with synthetic text, or excluding the column, is usually
the right answer.

## Properties a masking rule must have

- **Deterministic where a join depends on it.** The same input must produce the
  same output in every table, or referential integrity breaks (DEV-002). Where
  a value is both a key and sensitive, mask it consistently everywhere.
- **Format-preserving where the application validates format.** A masked
  document number that fails the application's own validation makes
  Development untestable.
- **Irreversible.** No key held anywhere mapping masked values back. If the
  mapping exists, the masked data is still Production data.
- **Distribution-preserving where it matters.** Masked amounts and dates should
  keep a realistic shape, or performance testing against Development data
  misleads — DEV-001 asks for *representative*.

**A new column defaults to masked, not copied.** The failure mode of a missed
classification must be an unusable Development value, not a leak.

## The refresh pipeline

    Production (Brazil South)                    │  Development (international)
    ─────────────────────────────────────────────┼───────────────────────────────
    1. DBA requests refresh (authorized only)    │
    2. Restore / snapshot in-region              │
    3. Subset, preserving referential integrity  │
    4. Apply static masking  ◄── the boundary    │
    5. Validate: masked, complete, consistent    │
                                                 │  6. Transfer masked extract
                                                 │  7. Load
                                                 │  8. Validate integrity
                                                 │  9. Record history

Step 5 is a **gate, not a report**. If any classified column still holds a
Production value, the refresh stops and nothing leaves the region.

Pipeline artifacts live in [../data-factory/pipelines/](../data-factory/pipelines/);
subsetting rules in [../synthetic-data/](../synthetic-data/); the operational
procedure is `dev-data-refresh.md` in [../../docs/runbooks/](../../docs/runbooks/).

### Authorization (DEV-006)

**On demand only.** No schedule — a scheduled refresh is a standing automated
export of Production data across a border, and nobody reviews it the day it
goes wrong.

Only authorized DBAs may initiate one. Enforced by an Entra ID group and an
RBAC assignment, not by a convention about who runs the script. The initiating
identity is recorded in the refresh history. The workflow that triggers it is
manual-dispatch only — see [../../.github/workflows/README.md](../../.github/workflows/README.md).

### Intermediates

Every intermediate artifact — the in-region restore, the subset, the
pre-masking extract — is deleted when the refresh completes, and its deletion
is part of the success criteria. A forgotten unmasked extract in a storage
account is the same exposure as an unmasked Development database.

### Execution record (DEV-007)

Each run records: run ID, initiating identity, start and end time, source
point in time, **subset rule version, masking rule version**, row counts per
table, every validation result, outcome, and the deletion of intermediates.

The rule versions matter. When a Development bug turns out to be a masking
artifact, the question is which rules produced that database — unanswerable
without the version.

### Failure handling and rollback (DEV-007)

Refresh is destructive to the Development database. A failure part-way through
leaves it neither the old data nor the new, which is worse than either.

Keep the previous Development state recoverable until the new load passes
validation, then promote. Rollback restores the previous state; it does not
re-run the refresh, because whatever failed will fail again.

Validate after loading, not only against the extract: row counts match what
was transferred, every foreign key resolves, and the masking assertions still
pass against the **loaded** database.

## Verification

The masking rules are not trusted; they are checked. The assertions live in
[../../database/operational-erp/Tests/](../../database/operational-erp/Tests/)
so that adding a sensitive column to the schema fails the test suite rather
than silently shipping unmasked, and the cross-border controls are asserted in
[../../tests/security/](../../tests/security/).

Any change to this directory is a data protection change. It needs a reviewer
who knows the classification standard.
