# Security architecture

PLAN.md sections 8.4 and 13.5. Detailed requirements are **TBD (OD17)** — this
page records what the PRD already fixes and the decisions OD17 must make.

Implementation artifacts live in [../../security/](../../security/);
the Azure resources that back them are in
[../../infrastructure/modules/](../../infrastructure/modules/).

## Identity

Microsoft Entra ID is the identity provider (SEC-001). **Managed Identities
wherever supported** (SEC-002) — the goal is that no component holds a
credential it could leak.

Where a secret is unavoidable it lives in Key Vault (SEC-003) with rotation
and access auditing (SEC-005). Two cases in this project genuinely need one:

- **Amazon S3**, which has no Managed Identity equivalent. Narrowest possible
  IAM policy: read, on named prefixes, nothing else.
- **The ERP application**, depending on what OD01 settles.

CI authenticates with **OIDC federated credentials**, not a stored secret
(SEC-006, ADR-0003). A workflow that needs a client secret is a workflow to
redesign.

## Authorization

Least privilege, separately per environment (SEC-004, ENV-005). No identity
holds rights in both Production and Development.

Two places where authorization must be enforced below the application, because
application-level checks are one refactor away from being bypassed:

- **The APIs** connect as a principal with `SELECT` on specific views and
  nothing else — no table access, no write permission, no `EXECUTE` beyond
  what is deliberately granted (API-003).
- **RAG retrieval** filters by the caller's identity **inside** the search
  query, not after results return (AI-006). A post-filter has already loaded
  unauthorized content into the process that builds the prompt, and from there
  it leaks through a citation, a log line or an error message.

The ERP schema already has row-level security on expenses
(`database/operational-erp/Security/security.expense_access_policy.sql`). It
depends on the session principal, so it must be re-tested with the identities
the migrated application actually connects as — Entra ID principals rather
than SQL logins.

## Data protection

The strongest control in the project is the masking boundary. Development sits
in a different country (PLAN.md section 7.3), so static masking is what makes
the transfer permissible at all, and PLAN.md section 7.1 requires unmasked
Production data to be **incapable** of reaching Development (DEV-005).

"Incapable" is a design constraint, not a target: masking runs inside the
Production region, and Development holds no credential, route or identity that
can read Production. A pipeline that copies first and masks second satisfies
neither DEV-004 nor DEV-005 even if the result looks identical. **The order is
the control.** See
[../../data-engineering/data-masking/README.md](../../data-engineering/data-masking/README.md).

Build it so the failure mode is "the refresh fails", never "unmasked data
arrived".

## What OD17 must decide

1. **The classification standard.** Which columns are confidential or
   restricted. Masking cannot be written against a guess, and every other
   data-protection control depends on this list.
2. **Cross-border transfer approval** for masked ERP data in the Development
   region, including what masking strength is required to qualify.
3. **Audit retention.** Administrator activity, Key Vault access, RAG
   retrieval audit (AI-007) and refresh history all produce records that are
   themselves classified. Retention interacts with OD14 and the OD15 budget.
4. **Separation of duties**, if any. If the people who may change masking
   rules must differ from those who may deploy, that is an argument for
   splitting this repository and revisiting ADR-0004.
5. **Compliance regime.** Named, with the controls it imposes, in
   [../../security/compliance/](../../security/compliance/).
