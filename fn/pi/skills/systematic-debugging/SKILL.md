---
name: systematic-debugging
description: Investigate a failure, regression or intermittent symptom and identify the smallest fix supported by evidence.
---

State the expected and observed outcomes and what is still uncertain. Record
the relevant version, invocation, inputs, environment and last known working
revision if known. Read the first causal error rather than the final wrapper
failure. Do not discard the user's changes to obtain a clean comparison.

Trace the failing value or event backwards across component boundaries.
Compare one working path with the broken one. Pick the leading hypothesis
and state what observation would disprove it. Use existing evidence first.
If a reproducer, instrumentation or command is needed, specify its effects
and obtain appropriate edit and verification grants before using it.

Vary one condition at a time. If the observation contradicts the hypothesis,
revise it rather than layering workarounds. Distinguish a workaround that
clears a symptom from a demonstrated cause.

When asked to fix it, change the responsible boundary. Propose the smallest
regression case and a nearby unaffected case. Report the likely cause,
the fix, why it helps and any remaining uncertainty.
