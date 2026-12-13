{
  lib,
  srcOnly,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "4.0.19";
in
srcOnly {
  stdenv = stdenvNoCC;
  pname = "pi-copy-message";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/pi-copy-message/-/pi-copy-message-${version}.tgz";
    hash = "sha512-5STS1nV2foaHq+FegLfgIyqNZWry5+IT0cuG+mRVhaE2lWK/aNTYhowEu748fAMRJFWlD1ZaahMNShaBgeoKPw==";
  };

  meta = {
    description = "Search and copy messages from a Pi session";
    homepage = "https://github.com/fitchmultz/pi-copy-message";
    license = lib.licenses.mit;
  };
}
