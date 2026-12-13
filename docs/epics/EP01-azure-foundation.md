# EP01 — Azure Foundation

**Workstream:** WS01
**Size:** L
**Status:** Not started
**Blocked by:** EP00 (OD15 for budget approval, OD17 for the security model)

## Goal

The subscription, resource groups, networks and governance that everything
else deploys into. PLAN.md sections 5.1 and 8.1.

Nothing else in the programme can be deployed until this exists, which makes
it the first build epic and the one where a wrong decision is most expensive
to unpick.

## Stories

### EP01-S01 — Subscription, resource groups and tagging

**Intent:** The lifecycle boundary for each environment, and the tags without
which cost cannot be measured.
**Requirements:** ENV-001, ENV-003, NFR-004
**Depends on:** —
**Size:** S

Acceptance criteria:
- [ ] Separate resource groups per environment, named per
      [../architecture/overview.md](../architecture/overview.md).
- [ ] Production in Brazil South.
- [ ] All seven mandatory tags applied, including `dataClassification`.
- [ ] Deployed from Bicep with no portal steps.
- [ ] A second deployment of the unchanged template reports no changes.

### EP01-S02 — Virtual networks and address plan

**Intent:** Independent address spaces that will not need re-addressing if the
environments are ever peered or routed through a hub.
**Requirements:** ENV-002
**Depends on:** EP01-S01
**Size:** M

Acceptance criteria:
- [ ] Address plan documented, covering both VNets, the subnets, and a
      reserved range for the Point-to-Site VPN client pool.
- [ ] No overlap between the two VNets, between either VNet and on-premises,
      or with the VPN pool.
- [ ] Subnets sized with headroom for the services in
      [../../infrastructure/README.md](../../infrastructure/README.md).

### EP01-S03 — Private DNS zones

**Intent:** Private endpoints are useless without name resolution; this is
the step most often discovered missing when a connection silently resolves to
a public address.
**Requirements:** NET-002
**Depends on:** EP01-S02
**Size:** S

Acceptance criteria:
- [ ] Zones created for every private-endpoint-enabled service in use.
- [ ] Zone groups link each private endpoint to its zone automatically.
- [ ] **Separate zones per environment** — no zone shared between Production
      and Development.
- [ ] A client inside the VNet resolves the service name to a private address.

### EP01-S04 — Private endpoints

**Intent:** The control behind DB-004: Production data services are reachable
only from inside the network.
**Requirements:** NET-001, DB-004
**Depends on:** EP01-S03
**Size:** M

Acceptance criteria:
- [ ] Private endpoints for SQL, Key Vault, storage and search.
- [ ] Public network access **disabled** on Production data services.
- [ ] A test asserts the negative: connecting to the public endpoint is
      refused, not merely unused.

### EP01-S05 — Network security groups and environment isolation

**Intent:** PLAN.md section 8.1 forbids unrestricted connectivity between
environments; this is where that becomes enforceable rather than incidental.
**Requirements:** NET-003, NET-004
**Depends on:** EP01-S02
**Size:** M

Acceptance criteria:
- [ ] NSGs on every subnet, default-deny inbound.
- [ ] No peering, no shared DNS zone, no route between the two VNets.
- [ ] A test asserts that a host in the Development VNet cannot reach the
      Production VNet.

### EP01-S06 — Point-to-Site VPN gateway

**Intent:** Production administrators have no other route in, since public
access is disabled.
**Requirements:** NET-005
**Depends on:** EP01-S02, EP04-S01
**Size:** M

Acceptance criteria:
- [ ] Entra ID authentication with **MFA enforced**.
- [ ] Individual administrator identities — no shared certificate or
      credential.
- [ ] Routing restricted to the subnets an administrator needs.
- [ ] Connections logged.
- [ ] `vpn-administrator-access.md` runbook written.

### EP01-S07 — Azure Policy for governance

**Intent:** Tagging, region and private-endpoint rules that hold without
anyone remembering them.
**Requirements:** ENV-006, NFR-004, DB-004
**Depends on:** EP01-S01
**Size:** M

Acceptance criteria:
- [ ] Deny resource creation without the mandatory tags.
- [ ] Deny public network access on Production data services.
- [ ] Deny resource creation outside approved regions.
- [ ] Policies deployed as code from `infrastructure/policies/`.
- [ ] A deliberate violation is actually blocked.

### EP01-S08 — Log Analytics workspace and Application Insights

**Intent:** Deployed early, because telemetry added after a workstream ships
is telemetry nobody designed for.
**Requirements:** OBS-001, OBS-005
**Depends on:** EP01-S01
**Size:** S

Acceptance criteria:
- [ ] Workspace per environment, with retention set per OD14 — or an explicit
      interim value recorded as such.
- [ ] Application Insights resources created and wired to the workspace.
- [ ] Diagnostic settings enabled on every resource as it is created, not
      retrofitted.

### EP01-S09 — Self-hosted CI runner inside the Production VNet

**Intent:** Public database access is disabled, so a GitHub-hosted runner
cannot reach Production. This is discovered late if it is not planned here.
**Requirements:** OPS-002, OPS-004
**Depends on:** EP01-S05, EP00-S09
**Size:** M

Acceptance criteria:
- [ ] Runner deployed inside the Production VNet, reaching SQL over the
      private endpoint.
- [ ] Treated as a production-network component: patching owner named,
      access controlled, monitored.
- [ ] Its identity has only the rights deployment needs.
- [ ] `patching.md` in [../operations/](../operations/) covers it.

> This story is the one most likely to be cut for looking like plumbing. It is
> not optional: without it, EP12's database and integration-test workflows
> cannot run against Production at all.
