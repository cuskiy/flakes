---
name: lang-typescript
description: Work on TypeScript and JavaScript projects, Pi extensions, runtime module resolution and typed interfaces.
---

Read package.json, packageManager, lockfile, workspace definitions, tsconfig
inheritance and scripts. Identify the actual loader, runtime version, ESM
or CommonJS boundary, export map and build targets. For Pi extensions read
the installed version's documentation and examples before editing.

Follow data from runtime input through validation to the public type.
Narrow unknown values rather than asserting external data is valid.
Distinguish missing properties from undefined where the API does. Await
promises that own side effects and propagate cancellation. Dispose of
subscriptions and timers with their owning session.

Reuse the declared manager, dependencies and project scripts. Do not invoke
an auto-installing runner, mix lockfiles or assume a host-provided module
is an npm dependency. Check type-only imports, resolution mode, package
exports and runtime aliases before changing compiler settings.

When authorized, run the relevant package's type check and focused tests.
A successful transpile need not imply type safety, and a type check does
not demonstrate the runtime loader can resolve imports.

References: [Module resolution](https://www.typescriptlang.org/docs/handbook/modules/reference.html),
[Node packages](https://nodejs.org/api/packages.html).
