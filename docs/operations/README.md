# Operations

Day-two operations: the recurring work that keeps the platform healthy once it
is running. Procedures for *incidents* are in [../runbooks/](../runbooks/);
this directory is for what happens when nothing is wrong.

| Document | Covers | Status |
|---|---|---|
| `on-call.md` | Rotation, escalation, severity definitions | Not written |
| `cost-review.md` | Monthly spend by tag against budget (NFR-004, OD15) | Not written |
| `capacity-review.md` | Data growth against sizing assumptions (NFR-002) | Not written |
| `access-review.md` | Periodic recertification of RBAC and VPN access (SEC-004) | Not written |
| `dr-test-schedule.md` | When failover and restore are exercised, and the results | Not written |
| `patching.md` | The self-hosted CI runner and anything else self-managed | Not written |

## Why these exist

**Cost review** — PLAN.md section 16 requires costs to be measured and
controlled, and section 20 makes it a success metric. Measurement depends on
the tagging standard in
[../architecture/overview.md](../architecture/overview.md); without consistent
tags there is nothing to review. Log Analytics ingestion and retention are a
real recurring cost and are easy to overlook (OD14).

**DR test schedule** — DR-003 and DR-004 require procedures to be *tested*,
not just written. A schedule with recorded results is the evidence; a runbook
with no last-executed date is not.

**Access review** — least privilege (SEC-004) decays. Standing access granted
for a migration and never revoked is the usual way a least-privilege model
stops being one.

**Patching** — mostly empty by design, because PLAN.md section 16 prefers
managed services. The exception is the self-hosted CI runner that private
networking forces (ADR-0003): it sits inside the Production VNet and is the
one machine in this architecture somebody has to own.
