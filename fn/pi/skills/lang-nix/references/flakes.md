# Flakes

Follow each output from its consumer back to the input and the lock node.
Check follows edges, overlays, system selection and any specialArgs before
adding another package set. A change to a shared input can affect consumers
that did not change source. Update only the requested input when authorized.

Git-backed flakes generally omit untracked files. When adding a relative
path, tell the user which new files must be included before building. Do
not stage them yourself. Keep local state, credentials and generated artifacts
out of the source tree that Nix copies. Do not use impure evaluation to hide
a missing declared input.
