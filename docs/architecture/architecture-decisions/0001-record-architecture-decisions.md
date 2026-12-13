# ADR-0001: Record architecture decisions as ADRs

- **Status:** Accepted
- **Date:** 2026-12-12
- **Open decision:** —
- **Requirements:** —

## Context

PLAN.md defers seventeen decisions (section 19) and states (section 21) that
each requirement must eventually carry a technical implementation approach,
dependencies, an owner and a validation method. The PRD is a baseline and will
not be rewritten each time something is settled.

Without a durable record, the reasoning behind each choice lives in meeting
notes and in the people who attended. That reasoning is what a future reader
needs most — not what was chosen, which the code shows, but what was rejected
and why.

## Decision

Record every architecturally significant decision as a numbered ADR in this
directory, using [template.md](template.md). Each open decision OD01–OD17 gets
at least one ADR before the work it blocks begins.

## Alternatives considered

| Option | Why not |
|---|---|
| Amend PLAN.md in place | Destroys the baseline; loses the reasoning and the alternatives |
| Decisions in a wiki | Drifts from the code, not versioned with it, not reviewable in a pull request |
| Decisions only in commit messages | Not discoverable; a decision spans many commits |

## Consequences

Starting a workstream requires its blocking ADRs to be `Accepted`. This is
deliberate friction — it surfaces decisions that have been assumed rather than
made.

ADRs are immutable once accepted. Reversing one means a new ADR and marking
the old one superseded, so the history of the architecture stays readable.

## Validation

Every high-priority open decision in PLAN.md section 19 has an accepted ADR
before its workstream is declared complete.
