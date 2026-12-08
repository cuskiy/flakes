# Default to a read-only check. System activation requires an explicit recipe.
check:
  nix flake check --no-update-lock-file

switch:
  nh os switch .#mac

boot:
  nh os boot .#mac

build host="mac":
  nh os build '.#{{host}}'

ow:
  nh os switch .#mac --offline

fmt:
  nix fmt

lint:
  nix run .#lint -- --check

fix:
  nix run .#lint -- --fix

clean:
  nh clean all

