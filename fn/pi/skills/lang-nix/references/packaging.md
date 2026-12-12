# Packaging

Start from a nearby derivation using the same builder. Let callPackage
supply dependencies from the intended package set. Keep build-time tools
in nativeBuildInputs and linked target libraries in buildInputs; distinguish
the build and host platforms when cross compiling.

Pin external sources and dependency fetches separately. Never invent a
checksum or silently accept a changed release archive. Use an authorized
fetch or build to obtain evidence for a new pin. Check patch paths against
the pinned tree and make substitutions fail on upstream drift.

Expose runtime executables and resources explicitly. A wrapper's PATH
order changes which compiler or CLI wins. Keep credentials in runtime files,
not derivation arguments, substitutions, generated configuration or logs.
