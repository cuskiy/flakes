{
  lib,
  srcOnly,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "1.0.0";
in
srcOnly {
  stdenv = stdenvNoCC;
  pname = "pi-openspec-status";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/pi-openspec-status/-/pi-openspec-status-${version}.tgz";
    hash = "sha512-rQNir1KlqOI4xVVPRE0tunD+Qq3AmGDfA6iqU8sM13IeETK+2lf1gRlgjuHa7TaGpsJX75+zkvaTA9F/1xgrdg==";
  };

  patches = [ ./project.patch ];

  meta = {
    description = "Show OpenSpec changes and task progress in Pi";
    homepage = "https://github.com/mattoopie/pi-openspec-status";
    license = lib.licenses.mit;
  };
}
