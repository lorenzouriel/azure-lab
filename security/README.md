# Security — WS04

The access model, network rules and compliance artifacts (PLAN.md sections 8.4
and 13.5). Detailed requirements are **TBD (OD17)**.

| Path | Contents |
|---|---|
| [policies/](policies/) | Security standards — classification, secret handling, rotation |
| [access-control/](access-control/) | RBAC assignments, Entra ID groups, database principals |
| [network-rules/](network-rules/) | NSG rules, firewall rules, environment isolation |
| [compliance/](compliance/) | Regulatory requirements and the evidence for each |

Design rationale: [../docs/architecture/security-architecture.md](../docs/architecture/security-architecture.md).

## This directory versus `infrastructure/policies/`

They are different things and both exist:

- [../infrastructure/policies/](../infrastructure/policies/) — **Azure Policy
  as code**: the definitions and assignments deployed with the rest of the
  infrastructure. Enforcement.
- **This directory** — the *standards and access model* those policies
  enforce, plus the artifacts that have no Azure resource: the classification
  standard, the compliance mapping, the review evidence.

When in doubt: if it deploys, it belongs in `infrastructure/`. If it is a
decision, a standard or evidence, it belongs here.

## access-control/

Least privilege, separately per environment (SEC-004, ENV-005). **No identity
holds rights in both Production and Development.**

Record, as code where possible:

- Entra ID groups and what each is for, including the DBA group that gates the
  Development refresh (DEV-006).
- Role assignments per environment, per resource group.
- Database principals — notably the **read-only principal the APIs connect
  as** (API-003), which must have `SELECT` on specific views and nothing else.
- The deployment identities, which use OIDC federated credentials rather than
  secrets (SEC-006).

Resource groups are not a security boundary (PLAN.md section 5.1). The
isolation between environments is these assignments plus separate VNets.

## network-rules/

- No connectivity between the Production and Development VNets (NET-004).
- NSG rules (NET-003).
- The temporary migration connectivity: encrypted, outbound-only from
  on-premises, firewall-restricted, logged, and **removed at cutover**
  (NET-007).
- The controls that make DEV-005 true: Development holds no route, credential
  or identity able to reach Production.

Asserted in [../tests/security/](../tests/security/) — including the
negatives, which are the assertions that matter.

## policies/

Standards, not Azure Policy. The ones this project needs:

- **Data classification standard** (OD17). Which columns are confidential or
  restricted. Masking in
  [../data-engineering/data-masking/](../data-engineering/data-masking/) cannot
  be written until this exists, and every other data-protection control
  depends on it.
- **Secret handling and rotation** (SEC-005). Where secrets live, who may read
  them, how often they rotate. The S3 keys and whatever OD01 requires are the
  only secrets that should exist.
- **Audit retention.** Administrator activity, Key Vault access, RAG retrieval
  audit and refresh history. These records are themselves classified;
  retention interacts with OD14 and the OD15 budget.

## compliance/

Empty until OD17 names the regime. What belongs here: the regulatory
requirements, the control each maps to, and the evidence.

The item that cannot be deferred: **masked ERP data held in an international
region** (PLAN.md section 7.3). The compliance review has to approve that
transfer specifically — including what masking strength qualifies — before
OD04 fixes the Development region.
