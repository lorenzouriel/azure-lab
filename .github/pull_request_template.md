## What and why

<!-- One or two sentences. What changes, and what it is for. -->

**Requirement:** <!-- ID from docs/prd/requirements.md, or "none" with a reason -->
**Workstream:** <!-- WSnn -->

## Checklist

- [ ] The requirement ID above is real, or I have explained why there is none.
- [ ] No blocking open decision — or the ADR for it is **Accepted**, not Proposed.
- [ ] **No secrets.** Not in code, config, templates, fixtures or commit messages.
- [ ] **No production data.** No extracts, dumps or masked samples.
- [ ] Tests updated, and they would fail without this change.
- [ ] Documentation updated — the README of any directory whose purpose changed.

## If this touches infrastructure

- [ ] `what-if` output pasted below.
- [ ] Applied to Development first.
- [ ] Any resource removed from a template: I have said whether it should be
      detached or deleted, and the deployment does what I said.

<details><summary>what-if output</summary>

```
```

</details>

## If this touches a database project

- [ ] Both builds pass, including the `SqlAzureV12` compatibility build.
- [ ] Rollback stated below. *(Redeploying an older dacpac does not restore a
      dropped column — if this change is destructive, say which restore
      procedure applies.)*

**Rollback:**

## If this touches masking, subsetting or the refresh pipeline

- [ ] Reviewer assigned who knows the data classification standard.
- [ ] Masking assertions in `database/operational-erp/Tests/` pass.
- [ ] Masking still happens **before** any transfer out of the Production
      region (DEV-004).
