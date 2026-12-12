# Network architecture

PLAN.md sections 5.1, 7.3, 8.1, 8.2 and 8.3.

## Topology

One Azure subscription. Two environments, each with its own resource group,
VNet, Key Vault, identities, monitoring configuration and deployment
permissions.

Resource groups give an organizational and lifecycle boundary. They are **not**
a security boundary (PLAN.md section 5.1) — isolation comes from separate
VNets, separate Entra ID groups, separate RBAC assignments and separate Key
Vaults.

| | Production | Development |
|---|---|---|
| Region | Brazil South | International — **TBD (OD04)** |
| Resource group | `rg-erp-prod-brs-01` | `rg-erp-dev-<region>-01` |
| VNet | `vnet-erp-prod-brs-01` | `vnet-erp-dev-<region>-01` |
| Address space | TBD — must not overlap | TBD — must not overlap |
| Database | Azure SQL Database | Azure SQL Database, smaller tier |
| Data | Live ERP data | Masked representative subset |
| Public network access | Disabled | Restricted |
| Private Endpoints | Required | Required |
| Admin access | Point-to-Site VPN, MFA enforced | Per-developer, least privilege |

**No connectivity between the two VNets.** No peering, no shared private DNS
zone, no identity with rights in both (PLAN.md section 8.1). Asserted in
`tests/security/`, not assumed.

## Address space

Both VNets need non-overlapping ranges even though they are not peered — a
future need to peer, or to route both through a hub, should not force
re-addressing. Allocate from one plan and record it here once agreed.

Reserve a separate range for the Point-to-Site VPN client pool. It must not
overlap either VNet or the on-premises network.

## Private connectivity

Production has public network access **disabled** on data services (DB-004).
Everything reaches the database through a Private Endpoint with a Private DNS
zone resolving the logical server name to the private address.

This has a consequence that is easy to discover too late: a GitHub-hosted CI
runner cannot reach the Production database. Database deployments and
integration tests need a runner inside the VNet. Provision it in WS01 — and
note that it then becomes a production-network component with its own
patching, access control and monitoring obligations. See
[architecture-decisions/0003-cicd-with-github-actions.md](architecture-decisions/0003-cicd-with-github-actions.md).

Azure Data Factory reaches the database through a **managed** private endpoint
in its managed VNet, so the managed VNet is not optional.

## Administrator connectivity

Production administrators use Point-to-Site VPN (PLAN.md section 8.2):
individual authentication, MFA enforced, least-privilege access, restricted
routing, connection logging and activity auditing. Site-to-Site VPN is not in
the initial design.

## Migration connectivity

During migration only, the on-premises environment establishes a temporary
encrypted **outbound** connection to Azure (PLAN.md section 8.3). Encrypted,
firewall-restricted, logged. No permanent Site-to-Site VPN.

Removing it is a cutover checklist item, not a cleanup task.

## Development region selection (OD04)

PLAN.md section 7.3 lists the criteria: Azure SQL pricing, service
availability, data transfer cost, developer connectivity, regulatory
requirements, service compatibility. Two deserve attention before the cost
comparison:

- **Service availability.** Development must run the same services as
  Production — Azure SQL Database, Data Factory, AI Search, Functions,
  Foundry. A cheaper region missing one of them is not cheaper; it is a
  different environment, and the value of Development is that what works
  there works in Production.
- **Regulatory requirements.** Masked data is still derived from Production.
  The masking standard (WS05) and the compliance review (OD17) must approve
  the cross-border transfer before the region is fixed.
