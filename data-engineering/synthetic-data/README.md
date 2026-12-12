# Subsetting and synthetic data — WS05

Selection of a representative subset of ERP data, and generation of data that
does not exist in Production (DEV-001, DEV-002, DEV-008).

This directory covers **both** subsetting and synthetic generation. The
structure has no separate `subsetting/`, and the two are closely related: the
subset establishes what is real, synthetic data fills what the subset cannot
provide.

## Why a subset

PLAN.md section 7.1 forbids unrestricted copies of Production. A subset is
also cheaper to store, faster to refresh and faster to mask — but the stated
reason is data protection, so the subset rules are a control, not an
optimization.

## Representative, not random

A random sample breaks referential integrity and loses exactly the cases
developers need. Select by **business scenario**, then follow the
relationships:

1. Choose anchor entities — a set of plants, cost centres and time periods.
2. Include all rows related to the anchors, following foreign keys
   transitively. `production_runs` → `quality_checks` is the one enforced
   parent/child relationship in the ERP (composite key `(id, started_at)`); a
   quality check without its run is not a usable test case.
3. Include every reference and lookup row in full. They are small, and a
   missing lookup produces failures that look like application bugs.
4. **Include the awkward cases deliberately:** declined card transactions,
   maintenance events that disagree with their machine's factory prefix,
   overtime outliers, yield above 100%, rows at partition boundaries, and the
   non-ASCII `MCH-SÃO-NNN` machine identifiers. The reporting views in
   `../../database/operational-erp/Views/reporting.*` indicate which edge
   cases the business actually looks at.

Record the selection rules here as the subset's definition. **The subset must
be reproducible** — the same rules against the same source produce the same
subset, or a bug appearing after a refresh cannot be told apart from a bug in
the code.

## Referential integrity

Verified after loading, not assumed from the selection logic (DEV-002). Every
foreign key in the Development database must resolve. Asserted in
[../../database/operational-erp/Tests/](../../database/operational-erp/Tests/);
the check is cheap and catches both selection errors and masking that broke a
key.

## Synthetic data (DEV-008)

Needed where the subset is insufficient: volume for performance testing,
scenarios that have not occurred in Production yet, and replacements for free
text that cannot be masked (see [../data-masking/](../data-masking/)).

**There was a generator for this, and it is missing.**
`../../database/operational-erp/rcd_erp.sqlproj` declares a `generator` schema
with `fn_rand`, `fn_id`, `usp_seed` and `usp_tick`, whose comments describe a
reproducible in-database generator that replaced an earlier CSV-and-BULK-INSERT
approach so the dataset definition could not drift from the schema it fills.
None of those five files were ever committed.

If a copy exists outside the repository, it is the natural basis for DEV-008 —
`fn_rand` is specifically what made a load reproducible, which is the property
this requirement needs. See
[../../database/operational-erp/README.md](../../database/operational-erp/README.md).
