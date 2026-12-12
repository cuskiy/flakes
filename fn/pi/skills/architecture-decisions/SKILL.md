---
name: architecture-decisions
description: Compare lasting architectural choices, draft an ADR or trace and supersede an earlier decision.
---

Read related decisions, architecture, requirements and the actual integration
points. Separate external constraints from assumptions. Link to the evidence.
Prefer an ordinary change note for reversible implementation details.

Compare the status quo and viable alternatives under the same criteria:
ownership, failure behavior, compatibility, migration, reversibility and
maintenance. Recommend one and name a condition that would change the choice.

Use the existing ADR convention or `~/.pi/agent/templates/decision.md`.
Draft in chat by default. When writing is authorized, choose an unused
number under docs/decisions and a descriptive slug. Replace placeholders.
Use one explicit Status line: Proposed, Accepted, Rejected or Superseded.

Only record acceptance or rejection after Cuskiy decides. To replace an
accepted decision, link the new one back to it. Once the replacement is
accepted, mark the old one Superseded and link forward without erasing the
original reasoning. Reconcile the architecture and behavior specs through
the approved change, not as a side effect of drafting.
