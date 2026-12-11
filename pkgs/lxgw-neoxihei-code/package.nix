{
  lib,
  fetchurl,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation rec {
  pname = "lxgw-neoxihei-code";
  version = "0-unstable-2026-11-10";
  rev = "7bab2d471ec8db022be937c0ea42f0461e4fb09d";

  src = fetchurl {
    url = "https://raw.githubusercontent.com/lxgw/NeoXiHei-Code/${rev}/NeoXiHeiCode-Regular.ttf";
    hash = "sha256-bsD3xvR6tQ9Jw89bpB2yjpSRZvLmnWiW5vlIW+9RrRo=";
  };

  licenseFile = fetchurl {
    url = "https://raw.githubusercontent.com/lxgw/NeoXiHei-Code/${rev}/License.txt";
    hash = "sha256-2vkThtb5pqeOTnNsDAA3XK4wIUrFwdqyR58KBfy2Pt0=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 "$src" "$out/share/fonts/truetype/NeoXiHeiCode-Regular.ttf"
    install -Dm644 "$licenseFile" "$out/share/licenses/$pname/License.txt"

    runHook postInstall
  '';

  meta = {
    description = "Monospaced Chinese coding font with Neo XiHei glyphs";
    homepage = "https://github.com/lxgw/NeoXiHei-Code";
    license = lib.licenses.ipa;
    platforms = lib.platforms.all;
  };
}
