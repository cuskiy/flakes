# Modules

Trace imports before option values. Imports are resolved before the merged
configuration; selecting them using config can cause infinite recursion.
Prefer static imports with lib.mkIf around definitions when the option is
available. Keep host-specific imports at the host boundary.

Check the pinned option type, declarations and all definitions before changing
merge priorities. List options often merge rather than replace. mkDefault
is appropriate for a genuine fallback; mkForce can silently discard another
module's settings. Preserve intentional ordering and existing enable flags.
A NixOS option and a Home Manager option with a similar name are not interchangeable.
