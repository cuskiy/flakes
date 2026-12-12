{ lib, fetchFromGitHub }:
let
  version = "0.9.0";
in
fetchFromGitHub {
  pname = "pi-context-view";
  inherit version;
  owner = "dimk90";
  repo = "pi-context-view";
  tag = "v${version}";
  hash = "sha256-Wu9iTP+JRMZKQXqLb4ToEcb3kd9JegJE6BkP6Ss7dwU=";

  meta = {
    description = "Inspect Pi context usage and prompt contents";
    homepage = "https://github.com/dimk90/pi-context-view";
    license = lib.licenses.mit;
  };
}
