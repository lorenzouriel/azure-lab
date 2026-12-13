# EP04 — Security

**Workstream:** WS04
**Size:** L
**Status:** Blocked
**Blocked by:** **OD17** — the classification standard and compliance regime

## Goal

Identity, secrets, access control and the enforcement that makes environment
isolation real. PLAN.md sections 8.4 and 13.5.

Resource groups are not a security boundary (PLAN.md section 5.1). The
isolation between Production and Development is the work in this epic plus the
networks in EP01 — not the resource group split.

## Stories

### EP04-S01 — Entra ID groups and the access model

**Intent:** Least privilege needs a model before it needs assignments.
**Requirements:** SEC-001, SEC-004, ENV-005
**Depends on:** EP00-S11
**Size:** M

Acceptance criteria:
- [ ] One group per role, per environment. **No group holds rights in both.**
- [ ] The DBA group that gates the Development refresh exists and is
      separately controlled (DEV-006).
- [ ] Every assignment recorded in `security/access-control/`, as code where
      possible.
- [ ] Rights justified against a named requirement — no "just in case" access.

### EP04-S02 — Managed identities for every component

**Intent:** PLAN.md section 8.4 requires Managed Identities wherever
supported; the goal is that no component holds a credential it could leak.
**Requirements:** SEC-002
**Depends on:** EP01-S01
**Size:** M

Acceptance criteria:
- [ ] User-assigned identity per component, per environment.
- [ ] Database access via Entra ID identity, not SQL login.
- [ ] A written list of the only places a secret still exists, with the reason
      each is unavoidable.

### EP04-S03 — Key Vault per environment

**Intent:** The two genuinely unavoidable secrets — S3 keys, and whatever OD01
requires — need somewhere auditable to live.
**Requirements:** SEC-003, APP-003
**Depends on:** EP01-S04, EP04-S02
**Size:** S

Acceptance criteria:
- [ ] One vault per environment, behind a private endpoint.
- [ ] RBAC-based access, scoped per identity to the secrets it needs.
- [ ] Soft delete and purge protection enabled.
- [ ] Access logged to Log Analytics.

### EP04-S04 — Secret rotation

**Intent:** A secret that never rotates is a secret whose exposure window is
the life of the project.
**Requirements:** SEC-005
**Depends on:** EP04-S03
**Size:** M

Acceptance criteria:
- [ ] Rotation schedule per secret, recorded in `security/policies/`.
- [ ] `secret-rotation.md` runbook written.
- [ ] Rotation exercised once without an outage.
- [ ] An alert fires when a secret approaches expiry.

### EP04-S05 — Database roles and principals

**Intent:** The ERP already ships five roles; they need mapping onto the new
identity model, and the warehouse needs its own read-only principal.
**Requirements:** SEC-004, API-003
**Depends on:** EP03-S02, EP04-S01
**Size:** M

Acceptance criteria:
- [ ] Each existing role (`rcd_reader`, `rcd_analyst`, `rcd_loader`,
      `rcd_finance_admin`, `rcd_maintenance`) mapped to an Entra ID group or
      retired.
- [ ] The API principal has `SELECT` on named views and nothing else — no
      table access, no write permission.
- [ ] A test asserts the API principal cannot write, asked directly at the
      database.

### EP04-S06 — No credentials in the repository

**Intent:** `.gitignore` helps only for files someone remembered to name. This
is a `MUST` with no enforcement today.
**Requirements:** SEC-006
**Depends on:** EP00-S09
**Size:** S

Acceptance criteria:
- [ ] Secret scanning runs on every pull request and on a schedule.
- [ ] Dependency review enabled.
- [ ] CI authenticates to Azure with OIDC federated credentials — **no stored
      Azure secret anywhere in the workflows**.
- [ ] A deliberately committed test credential is caught and blocks the PR.

### EP04-S07 — Administrator activity auditing

**Intent:** PLAN.md section 8.2 requires administrative activity to be
audited, not only connections logged.
**Requirements:** NET-006
**Depends on:** EP01-S06, EP01-S08
**Size:** M

Acceptance criteria:
- [ ] VPN connections, database logins and privileged operations all land in
      Log Analytics.
- [ ] Queries saved in `monitoring/queries/` for "who connected", "who changed
      what" and "what ran as an administrator".
- [ ] Retention set per OD17, and its cost included in OD15.

### EP04-S08 — Environment isolation enforcement

**Intent:** DEV-005 says unmasked Production data must be *incapable* of
reaching Development. That is a property to assert, not a policy to write down.
**Requirements:** NET-004, DEV-005, ENV-005
**Depends on:** EP01-S05, EP04-S01
**Size:** M

Acceptance criteria:
- [ ] No Development identity holds any Production permission.
- [ ] No Development credential or route can reach Production.
- [ ] `tests/security/` asserts all of the above as **negatives**.
- [ ] An alert fires on any attempt to reach Production from a Development
      identity or address range.

### EP04-S09 — Compliance evidence

**Intent:** OD17 names the regime; this story produces the evidence it
demands.
**Requirements:** SEC-007
**Depends on:** EP00-S11
**Size:** M

Acceptance criteria:
- [ ] Each regulatory requirement mapped to the control that satisfies it and
      the evidence for it, in `security/compliance/`.
- [ ] The cross-border transfer of masked ERP data has documented approval.
- [ ] Gaps listed explicitly rather than left blank.

### EP04-S10 — Periodic access review

**Intent:** Least privilege decays. Access granted for a migration and never
revoked is the usual way it stops being least privilege.
**Requirements:** SEC-004, SEC-005
**Depends on:** EP04-S01
**Size:** S

Acceptance criteria:
- [ ] `access-review.md` in [../operations/](../operations/) with a cadence
      and an owner.
- [ ] First review completed, with removals actually made.
- [ ] Migration-era temporary access explicitly checked.
