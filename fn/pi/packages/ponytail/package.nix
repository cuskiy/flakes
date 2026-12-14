{
  lib,
  srcOnly,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "5.4.0";
in
srcOnly {
  stdenv = stdenvNoCC;
  pname = "ponytail";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/@dietrichgebert/ponytail/-/ponytail-${version}.tgz";
    hash = "sha512-OF8l9fZ2/Dk01nxqDhS3C2qZOILIoSBdj261tP/og7P/UnJ1+AvaDedG9swL3KoNE//C6RqOqpXfr5gYJuqfig==";
  };

  meta = {
    description = "Engineering guidance and review workflows for Pi";
    homepage = "https://github.com/DietrichGebert/ponytail";
    license = lib.licenses.mit;
  };
}
