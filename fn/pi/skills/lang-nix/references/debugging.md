# Nix diagnosis

Separate parse errors, evaluation and option merging, missing inputs,
fetch failures, builder failures and runtime behavior. Follow the first
relevant error to its importing module or failing derivation. Inspect only
the necessary log excerpt and avoid exposing secret values.

For an authorized check, choose nix_eval for a narrow output, nix_build
for the affected package or system closure, and nix_check for agreed flake
checks. Keep locks unchanged. Use background jobs for long builds and
nix_log for the failing derivation. A missing cache entry is not a source
failure. A built system is not an activated or booted system.
