{ lib, fetchFromGitHub }:
let
  version = "4.0.16";
in
fetchFromGitHub {
  pname = "pi-copy-message";
  inherit version;
  owner = "fitchmultz";
  repo = "pi-copy-message";
  tag = "v${version}";
  hash = "sha256-ZMmROFXDMqjvQXDk+IwlHmCHbvMhuvb/X83ZPLL47F4=";

  meta = {
    description = "Search and copy messages from a Pi session";
    homepage = "https://github.com/fitchmultz/pi-copy-message";
    license = lib.licenses.mit;
  };
}
