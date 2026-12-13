{
  lib,
  srcOnly,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "0.10.0";
in
srcOnly {
  stdenv = stdenvNoCC;
  pname = "pi-btw";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/pi-btw/-/pi-btw-${version}.tgz";
    hash = "sha512-Zqm5Fy72BP4nY/WBnA6LmnCQchegHf8nClBN357JuIVMEajyGYziTB+0UHENNbzWD9m7zG4C8tkb/ONPPE5Yjw==";
  };

  meta = {
    description = "Parallel side conversations in a Pi overlay";
    homepage = "https://github.com/dbachelder/pi-btw";
    license = lib.licenses.mit;
  };
}
