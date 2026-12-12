---
name: design-alignment
description: Recover an OpenSpec change, review design drift or decide whether a proposal or ADR is needed.
---

## Find the right record

For a review or scope decision without a selected change, go straight to
the applicable requirements. Don't require a change just to review code.

For an OpenSpec change, keep the selected store on applicable commands
(`--store <id>`). Use `openspec list --json` only when you need to locate
the change. If a named change is missing, report it; never substitute another.

Use the known change directory or get `changeRoot` from
`openspec status --change <name> --json`. Read `progress.md` if present,
then the relevant part of `tasks.md`. Missing notes do not imply no work.
For custom tracking or uncertain task locations, use
`openspec instructions apply --change <name> --json`. Follow the returned
task paths and prerequisites, not the widget or a guessed local path.

## Reconcile only what matters

- Intent: identify the current contract and what must stay unchanged.
  Compare any proposed delta separately; a proposal is not approval.
- Rationale: follow links to current decisions, including superseding ADRs.
- Implementation: inspect relevant code and staged, unstaged and untracked
  changes. Distinguish existing drift from new edits. Cite both sides of
  a conflict and resolve it before editing.

## Match the scope

Fix defects within existing contracts directly when authorized. In projects
using OpenSpec, propose changes to behavior, APIs, dependencies or storage
before applying them. Seek an explicit decision for lasting architectural
changes. Use the upstream apply workflow for approved implementation.
Verification, acceptance, sync and archive are separate decisions.
