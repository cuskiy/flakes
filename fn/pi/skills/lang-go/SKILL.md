---
name: lang-go
description: Work on Go modules, workspaces, packages, goroutines, context propagation and Go tests.
---

Locate go.work, the owning go.mod, go.sum, toolchain directives, build tags,
vendor rules and CI environment. Determine which module owns a nested
package. Match the project's Go version; do not trigger a toolchain upgrade
or change module resolution to make a command pass.

Follow the entry point into internal packages. Define small interfaces
where consumed. Preserve error identity with wrapping when callers depend
on errors.Is or errors.As. Trace context cancellation, goroutine termination
and channel ownership on both success and failure. Keep cleanup near the
resource acquisition and avoid unbounded work.

Check replace directives, generated files and platform suffixes before
diagnosing missing packages. Respect vendoring and private module policy.
Do not run go get, go mod tidy or generators as incidental checks.

After verification approval, prefer the project recipe or
`go test ./path/to/package -run '^TestName$'` from the owning module.
Distinguish cached results from a fresh run. Use race detection only when
agreed and supported by the target.

References: [Modules](https://go.dev/ref/mod), [Go testing](https://pkg.go.dev/testing).
