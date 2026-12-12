---
name: project-adoption
description: Investigate an existing project and propose a minimal knowledge structure without assuming the implementation is the desired design.
---

Start read-only with local instructions and existing progress. Follow
links for the requested area to the relevant manifests, docs, examples,
entry points and representative tests as text.
Trace one real operation from input to observable output, including failures
and persistence. Look for conflicting behavior in another consumer or test.

Return a short table: behavior or boundary, evidence path and symbol,
classification (observed, documented, approved, contradictory or unknown),
and the decision needed. Distinguish implemented behavior from intent.
Never turn a bug, a default value or a test fixture into a requirement.

Propose only missing documents. After authorization, use the relevant files
in `~/.pi/agent/templates/` as starting points. Keep the project AGENTS.md
a map of tools, boundaries and links. Describe component ownership and data
flow in architecture.md; record lasting choices separately. Follow existing
conventions rather than renaming documents. Do not add empty directories.

For new OpenSpec adoption, get permission before initialization and use
`openspec init --tools none` so Pi's installed resources are not duplicated.
After initialization, suggest `/reload` from the project root. Use
`Ctrl+Alt+O` for the OpenSpec overview without a model call.
Draft uncertain behavior in a proposal with scenarios and open questions.
Only confirmed requirements belong in formal specs. Do not modify the
implementation as part of adoption.
