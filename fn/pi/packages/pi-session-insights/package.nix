{
  lib,
  srcOnly,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "0.2.0";
in
srcOnly {
  stdenv = stdenvNoCC;
  pname = "pi-session-insights";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/@thinkrail/pi-session-insights/-/pi-session-insights-${version}.tgz";
    hash = "sha512-n54P9dsEbE/yz24k7Br+MK1Yr8MgidowMy1u5rHP/mYWmVAJixy/cf3+XhzgwuU69GN8ix79wLB/ktP88WxVPA==";
  };

  meta = {
    description = "Analyze Pi sessions locally with /insights";
    homepage = "https://github.com/JetBrains/thinkrail/tree/main/pi-extensions/session-insights";
    license = lib.licenses.asl20;
  };
}
