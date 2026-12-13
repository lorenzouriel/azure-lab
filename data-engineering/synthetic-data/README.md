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

**There is no generator to build on.** The ERP project once declared a
`generator` schema — a seeded PRNG, an identifier function, and seed and tick
procedures — but those files were never committed and have been removed from
the project. Nothing in the repository can produce a dataset today.

So DEV-008 is build-from-scratch work, and the property worth preserving from
the old design is the one its comments singled out: **reproducibility**. A
seeded generator means the same seed yields the same dataset, which is what
makes a Development bug reproducible and tells a data problem apart from a
code problem. Decide early whether generation lives in the database — where it
cannot drift from the schema it fills — or outside it.
