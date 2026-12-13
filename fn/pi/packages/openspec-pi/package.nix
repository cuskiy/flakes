{
  lib,
  srcOnly,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "0.2.1";
in
srcOnly {
  stdenv = stdenvNoCC;
  pname = "openspec-pi";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/openspec-pi/-/openspec-pi-${version}.tgz";
    hash = "sha512-XLfJ28YuM5UAu7Djk+nUlsTjJprqfJysczdr98TKAy5NLyfHke3xURctUH1Ul/2Qwq2qBDsrZtyg9x5bonOsrw==";
  };

  meta = {
    description = "OpenSpec context, tools, skills and prompt templates for Pi";
    homepage = "https://github.com/tobias-weiss-ai-xr/pi-openspec";
    license = lib.licenses.mit;
  };
}
