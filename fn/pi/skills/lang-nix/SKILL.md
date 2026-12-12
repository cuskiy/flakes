---
name: lang-nix
description: Work on Nix expressions, flakes, packages, NixOS modules and their development environments.
---

Read the nearest AGENTS.md, flake.nix, README, task runner and relevant
imports. Identify the locked input, host, target system and package set.
In a multi-host flake do not assume two hosts share nixpkgs or overlays.
Use NixOS MCP for package, option, channel and store lookups.

Prefer project commands. Run tools and language servers in the project's
`nix develop .#NAME -c COMMAND` or default `nix develop -c COMMAND`
environment. Use `nix shell nixpkgs#PACKAGE -c COMMAND` only for independent
one-off tools. Do not mask a missing project dependency, install into a
profile, scan the store or change a lock just to run a check.

Read only the relevant reference below, relative to this skill:

- [Inputs, outputs and source inclusion](references/flakes.md)
- [Module evaluation and host boundaries](references/modules.md)
- [Packages, dependencies and wrappers](references/packaging.md)
- [Failure diagnosis and authorized checks](references/debugging.md)

An edit is not permission to evaluate, format, build or activate. Use the
verification skill for evidence and the dedicated Nix tools when authorized.
