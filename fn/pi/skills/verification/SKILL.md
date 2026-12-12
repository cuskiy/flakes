---
name: verification
description: Select project-specific checks, run only explicitly authorized verification and report evidence and coverage gaps.
---

Map each acceptance condition to the narrowest meaningful check. Select
commands in this order: Cuskiy's explicit command, applicable AGENTS.md,
project task runner or CI, project environment, language conventions.
Read the recipe before using it. Flag anything that activates a system,
changes source, updates locks, deploys, uses live data or contacts a service.

Permission to implement, review or plan is not permission to run checks,
formatters, builds or tests. Without a grant, list proposed commands and
stop. Keep checks inside the agreed environment and data scope. Never use
real user data for destructive scenarios. Do not widen a failing run or
install missing dependencies without agreement.

For each material check report the exact command or observation, working
directory, relevant revision or working-tree state, outcome and key evidence.
Do not print secrets. Wait for the actual final status of background jobs.

| State | Evidence |
| --- | --- |
| PASS | Ran successfully and demonstrated the stated condition. |
| FAIL | Ran and revealed a failure or unmet condition. |
| SKIP | Did not run, including when not authorized. |
| BLOCKED | Attempted but an environmental obstacle prevented a result. |

A prior success does not verify later edits. A build does not demonstrate
runtime behavior. Report untested criteria separately; leave acceptance to
Cuskiy and do not archive work based on partial evidence.
