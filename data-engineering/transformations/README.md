# Transformations — WS06

Transformation logic between the landing zone and the warehouse (PLAN.md
section 11.1).

Empty. What goes here depends on a decision nobody has made yet: whether
transformation happens **in** Data Factory (mapping data flows) or **in** the
warehouse (ELT — land raw, transform with SQL load procedures in
[../../database/data-warehouse/StoredProcedures/](../../database/data-warehouse/StoredProcedures/)).

The question is worth settling early because it determines where the business
logic lives, and therefore what is reviewable, testable and version
controlled. Two observations:

- SQL load procedures live in a SQL project that builds, diffs and deploys
  like the rest of the schema, and can be unit tested. Mapping data flows are
  JSON authored in a portal.
- ADF is already required as the orchestrator (ING-001), so using it for
  movement and the warehouse for transformation does not add a technology —
  it keeps each one doing what it is good at.

Record the decision as an ADR before writing either. If transformation ends up
entirely in the warehouse, this directory should be deleted rather than left
as a place where logic might also live.
