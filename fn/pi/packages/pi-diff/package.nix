{ lib, fetchFromGitHub }:
let
  version = "0.1.4";
in
fetchFromGitHub {
  pname = "pi-diff";
  inherit version;
  owner = "phongndo";
  repo = "pi-diff";
  tag = "v${version}";
  hash = "sha256-EqL2fZKaCEPk2ReJe7l6SW0iWVFPI/JJeuzomDeOmt0=";

  meta = {
    description = "Review session and Git diffs in Pi";
    homepage = "https://github.com/phongndo/pi-diff";
    license = lib.licenses.mit;
  };
}
