{
  lib,
  srcOnly,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "0.36.1";
in
srcOnly {
  stdenv = stdenvNoCC;
  pname = "pi-goal-x";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/pi-goal-x/-/pi-goal-x-${version}.tgz";
    hash = "sha512-5irT/s8Pj91dWlZvydcmIc5Qe0tU4XndgaWF5cw6SDhdFDk3mALz9yNAqslQrV9IUTj7xRkoNaEHXBNZmMD98w==";
  };

  meta = {
    description = "User-confirmed goals and plans for Pi";
    homepage = "https://github.com/tmonk/pi-goal-x";
    license = lib.licenses.mit;
  };
}
