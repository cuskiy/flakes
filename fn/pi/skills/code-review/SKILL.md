---
name: code-review
description: Review a patch or working tree for concrete correctness, compatibility and design regressions without editing it.
---

Establish the comparison target. For a working tree include staged, unstaged
and relevant untracked files. Distinguish changes introduced here from
pre-existing issues. Do not reset, stash or silently switch branches.

Read the surrounding code and callers, not only changed lines. Trace the
normal path and at least one relevant failure path. Consider changed defaults,
ordering, cancellation, partial writes, resource lifetime, version support
and compatibility with existing data. Check missing scenarios and whether a
test or spec was weakened to match the implementation. For design review,
compare each material change with a cited requirement or decision, including
features removed or brought back without approval.

Lead with actionable findings in order of impact. Give a path and line or
symbol, triggering condition, observable consequence and minimal remedy.
Separate open questions and unverified risks from demonstrated defects.
If there are no findings, say so and identify coverage gaps. Do not run
checks, edit, or mark tasks complete as part of a read-only review.
