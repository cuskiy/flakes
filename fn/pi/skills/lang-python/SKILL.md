---
name: lang-python
description: Work on Python packages, scripts, interpreter selection, imports, typing and tests.
---

Find pyproject.toml, lockfiles, project shell, package roots, entry points
and test configuration. Follow the declared Python range and existing
manager. Do not mix virtual environments, install globally or regenerate
a lock to compensate for a missing dependency.

Trace imports from the real entry point. Distinguish a src layout from
a flat package. Check module shadowing, interpreter selection and editable
installs before changing import paths. Do not add sys.path workarounds.
Use annotations compatible with the oldest supported interpreter. Avoid
mutable defaults and import-time side effects. Use context managers for
resources and keep blocking operations out of async request handlers.

For authorized checks, use the configured runner with a focused test node,
for example `python -m pytest tests/test_api.py::test_case` when pytest
is already provided. Read fixture setup before collection: imports and
fixtures can touch databases and networks. Use the project's configured
type checker and linter, not new dependencies.

References: [Import system](https://docs.python.org/3/reference/import.html),
[packaging guide](https://packaging.python.org/en/latest/).
