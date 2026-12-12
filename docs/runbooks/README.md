# Runbooks

Operational procedures. PLAN.md section 20 makes "documented operational
procedures" a success criterion, and section 18 requires DR procedures to be
documented **and** tested — an untested runbook is a guess.

A runbook here is written to be followed under pressure by someone who did not
write it: numbered steps, the exact command, the expected output, and what to
do when the output differs.

## Required runbooks

| Runbook | Workstream | Requirements | Status |
|---|---|---|---|
| `migration-cutover.md` | WS03 | MIG-006, MIG-008 | Not written |
| `migration-rollback.md` | WS03 | MIG-007 | Not written |
| `in-region-failover.md` | WS13 | HA-001, HA-002 | Not written |
| `regional-failover.md` | WS13 | DR-001, DR-003 | Not written |
| `point-in-time-restore.md` | WS13 | DR-004 | Not written |
| `dev-data-refresh.md` | WS05 | DEV-004, DEV-006, DEV-007 | Not written |
| `deployment-rollback.md` | WS12 | OPS-009 | Not written |
| `vpn-administrator-access.md` | WS04 | NET-005 | Not written |
| `pipeline-failure-triage.md` | WS06 | ING-003 | Not written |
| `secret-rotation.md` | WS04 | SEC-005 | Not written |

## Rules

**Every runbook records when it was last executed**, not just last edited. A
restore procedure that has never been run does not satisfy DR-004.

**Cutover and failover runbooks state their decision point.** Who declares the
failover, on what signal, and what the abort criteria are. In a 4–8 hour
cutover window (PLAN.md section 6.2) the go/no-go checkpoint matters more than
the steps after it.

**Rollback is a first-class runbook, not an appendix.** Database rollback is a
restore, not a redeployment — see
[../architecture/architecture-decisions/0003-cicd-with-github-actions.md](../architecture/architecture-decisions/0003-cicd-with-github-actions.md).

**Every alert links to the runbook that answers it.** An alert with no
documented response is a notification, and notifications get muted.
