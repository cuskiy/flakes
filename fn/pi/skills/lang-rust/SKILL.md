---
name: lang-rust
description: Work on Rust crates, Cargo workspaces, features, ownership, async behavior and Rust diagnostics.
---

Read Cargo.toml at the workspace and crate roots, Cargo.lock, rust-toolchain,
.cargo/config.toml and the task runner. Identify the package, target, edition,
minimum Rust version, default features and CI feature sets. Respect the
project shell and workspace dependency inheritance.

Trace the public API through lib.rs and the relevant binary or integration
test. Prefer borrowing to unnecessary allocation, but do not extend borrows
across an await to avoid a cheap copy. Keep locks out of suspension points.
Make error types meaningful at the API boundary and attach context where
an error becomes actionable. Avoid panics on external input.

Before adding a crate check existing features and workspace dependencies.
Do not widen defaults, replace a pinned toolchain or refresh the lockfile
incidentally. For trait errors inspect concrete types, enabled features
and duplicate crate versions before adding bounds.

With verification permission, prefer the project's recipe or a focused
`cargo test -p PACKAGE FILTER` with the intended features. Use `--locked`
where the project tracks its lock. Distinguish cargo check from a linked
build and tests. Do not assume all features can coexist.

References: [Cargo workspaces](https://doc.rust-lang.org/cargo/reference/workspaces.html),
[features](https://doc.rust-lang.org/cargo/reference/features.html).
