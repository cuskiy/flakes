---
name: research
description: Research version-specific behavior or compare existing solutions before designing or adding dependencies.
---

Identify the decision, platform and pinned version. Start with the matching
manual or tagged source. For a known URL, use `fetch_content` directly.

- Otherwise use `web_search` with public identifiers and the exact API or
  symptom. For broad questions, vary the angle: documentation, release
  notes, maintained implementations and their tests. Omit the provider to
  keep automatic fallback.
- Read primary sources, not snippets. Reuse stored passages with
  `get_search_content` instead of fetching the same page again.
- For weak results, narrow the query to an upstream domain. If the route
  times out before trying the alternative, retry that provider directly.
  If evidence is unavailable, say what remains unknown.

Cite the relevant version and section or file. Distinguish released behavior
from proposals and unreleased code. For alternatives, explain the trade-off
that determines whether any local implementation is needed.
