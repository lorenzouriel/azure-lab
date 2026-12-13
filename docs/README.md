# Documentation

| Path | Contents |
|---|---|
| [prd/](prd/) | Requirement IDs, acceptance criteria, workstream status |
| [epics/](epics/) | Delivery breakdown — 15 epics, 141 stories, traced to requirements |
| [architecture/](architecture/) | Target architecture, by domain |
| [architecture/architecture-decisions/](architecture/architecture-decisions/) | ADRs, one per decision |
| [diagrams/](diagrams/) | Diagram sources and exports |
| [runbooks/](runbooks/) | Operational procedures — failover, restore, refresh, cutover |
| [deployment/](deployment/) | Deployment procedures and the ERP migration assessment |
| [operations/](operations/) | Day-two operations — on-call, cost review, capacity |

[PLAN.md](../PLAN.md) is the requirements baseline and is not edited here.
When a requirement changes, raise it in the PRD and record the consequence in
an ADR — do not let the two drift.

Runbooks are a deliverable, not an afterthought: PLAN.md section 20 makes
"documented operational procedures" a success criterion, and section 18
requires DR procedures to be documented *and* tested.
