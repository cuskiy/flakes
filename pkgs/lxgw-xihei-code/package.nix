{
  lib,
  fetchurl,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation rec {
  pname = "lxgw-xihei-code";
  version = "0-unstable-2026-11-10";
  rev = "7bab2d471ec8db022be937c0ea42f0461e4fb09d";

  src = fetchurl {
    url = "https://raw.githubusercontent.com/lxgw/NeoXiHei-Code/${rev}/XiHeiCode-Regular.ttf";
    hash = "sha256-/lT4bXbud+U+ZLEu3cRc5ypWqtY6bhvu3wqIb8tIuM4=";
  };

  licenseFile = fetchurl {
    url = "https://raw.githubusercontent.com/lxgw/NeoXiHei-Code/${rev}/License.txt";
    hash = "sha256-2vkThtb5pqeOTnNsDAA3XK4wIUrFwdqyR58KBfy2Pt0=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 "$src" "$out/share/fonts/truetype/XiHeiCode-Regular.ttf"
    install -Dm644 "$licenseFile" "$out/share/licenses/$pname/License.txt"

    runHook postInstall
  '';

  meta = {
    description = "Monospaced Chinese coding font with XiHei Modern glyphs";
    homepage = "https://github.com/lxgw/NeoXiHei-Code";
    license = lib.licenses.ipa;
    platforms = lib.platforms.all;
  };
}
