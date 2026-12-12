# Infrastructure — WS01, WS04

Azure infrastructure as code. **Bicep**, per
[ADR-0002](../docs/architecture/architecture-decisions/0002-infrastructure-as-code-with-bicep.md)
(accepted), deployed from CI per ADR-0003 (still proposed). **Nothing here has
been written or deployed yet.**

| Path | Contents |
|---|---|
| [modules/](modules/) | One module per resource group of concerns |
| [environments/](environments/) | Parameter files — `prod/brazil-south/`, `dev/region-tbd/` |
| [policies/](policies/) | Azure Policy definitions and assignments |

Covers PLAN.md sections 5.1, 8.1–8.3 and 8.4. Network and security *design*
live in [../docs/architecture/](../docs/architecture/); this is the
implementation.

## Deployment rules

- **Development before Production, always**, including "trivial" changes.
- **Never deploy from a workstation.** Break-glass portal changes are
  permitted during an incident and must be reconciled into the templates
  before the incident is closed. An unreconciled manual change is drift and
  the next `what-if` will report it.
- **`what-if` on every pull request.** A diff on a template that did not
  change means something changed outside the templates. Investigate it; do not
  approve past it.
- **Deletion is explicit.** Removing a resource from a template does not
  remove it from Azure by default. Decide per deployment whether unmanaged
  resources are detached or deleted, and record the choice here once the
  deployment stack configuration is agreed.

## Template layout (to be written)

`main.bicep` deploys at subscription scope, creates the resource groups, then
calls modules at resource-group scope. Parameters come from the environment
file. **No `if (environment == 'prod')` branching** — a Production-only
resource is a module the Production parameter file enables, so that reading the
Development parameters tells you exactly what Development is (OPS-003).

| Module | Purpose | Requirements |
|---|---|---|
| [modules/networking/](modules/networking/) | VNet, subnets, private DNS zones, VPN gateway | NET-002, NET-005, ENV-002 |
| [modules/private-endpoints/](modules/private-endpoints/) | Private endpoints and DNS zone groups | NET-001, DB-004, APP-002 |
| [modules/key-vault/](modules/key-vault/) | Vault, access model, private endpoint | SEC-003, APP-003 |
| [modules/identity/](modules/identity/) | User-assigned managed identities, role assignments | SEC-001, SEC-002 |
| [modules/sql-database/](modules/sql-database/) | Logical server, database, backup policy, failover | DB-001–DB-003, HA-001–HA-003, DR-002 |
| [modules/storage-account/](modules/storage-account/) | Landing zone and document storage | ING-007 |
| [modules/data-factory/](modules/data-factory/) | Factory, managed VNet, managed private endpoints | ING-001 |
| [modules/ai-search/](modules/ai-search/) | Search service, private endpoint | AI-003 |
| [modules/monitoring/](modules/monitoring/) | Log Analytics, Application Insights, action groups | OBS-001 |

`sql-database` cannot be written until OD02 (tier) and OD05/OD06 (HA and DR)
are resolved — the tier determines which availability options exist.

## Gaps in this structure

Two things the platform needs that have no directory here:

1. **ERP application hosting (APP-001).** Blocked on OD01; the service is
   unknown, so there is no `app-hosting` module yet. **No application source
   lives in this repository** — the ERP application is migrated, not built —
   so this module and the deployment workflow are the whole of WS02 here.

   Five constraints are already fixed, whatever OD01 decides, and they are the
   real shortlist criteria. A hosting option that cannot do the first two is
   not a candidate regardless of what else it offers:

   | Requirement | Constraint on the hosting service |
   |---|---|
   | APP-002 | **VNet integration.** Public database access is disabled in Production, so the host must reach Azure SQL Database over a private endpoint. |
   | APP-003 | **Managed Identity**, to read secrets from Key Vault. |
   | APP-004 | Application Insights instrumentation. |
   | APP-005 | Separate Prod and Dev deployments, from CI (OPS-006). |
   | HA-004 | Reconnects after a database failover **without** manual intervention — a 30-minute RTO (HA-002) is not met by an application that needs a restart. |

   What OD01 needs before it can be decided, none of which the PRD states:
   the application's current stack and runtime; whether it can be
   containerized or must run on a VM; its session and state model, which
   determines whether it can scale out and survive a failover; and its
   connection handling — specifically whether it retries transient faults,
   since Azure SQL Database throttles and fails over in ways an on-premises
   instance does not.

   PLAN.md section 3.2 places application *redesign* out of scope. If the
   assessment finds the application cannot meet APP-002, APP-003 or HA-004
   without code changes, that is a scope conflict to raise, not an engineering
   problem to absorb.
2. **Azure Functions for AI document processing (AI-002).** PLAN.md
   section 13.4 names Functions as a likely choice; OD12 has not confirmed it.
3. **The local lab deploy script.** `database/operational-erp/rcd_erp.sqlproj`
   describes a sqlcmd-based deploy script that mirrors its `Build` order, so
   the lab can deploy without SqlPackage installed. That script does not exist
   and has no home in the current layout. It is lab tooling, not Azure
   infrastructure — decide whether it belongs here as `scripts/` or elsewhere.

## policies/

Azure Policy and RBAC — the governance PLAN.md asks for without naming:

- **Mandatory tags** (see [../docs/architecture/overview.md](../docs/architecture/overview.md)).
  Without them NFR-004 cannot be measured.
- Deny public network access on Production data services (DB-004).
- Deny resource creation outside the approved regions.
- Require private endpoints on supported services.

Least-privilege role assignments live in [../security/access-control/](../security/access-control/),
not here: this directory is the policy *as code*, that one is the access model
it enforces. Resource groups are not a security boundary (PLAN.md
section 5.1) — the isolation between Production and Development is those
assignments plus separate VNets.
