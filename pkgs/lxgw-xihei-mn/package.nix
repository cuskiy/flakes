{
  lib,
  fetchurl,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation rec {
  pname = "lxgw-xihei-mn";
  version = "1.003";

  src = fetchurl {
    url = "https://github.com/lxgw/LxgwXiHei/releases/download/v${version}/LXGWXiHeiMN.ttf";
    hash = "sha256-GC8/FmkSaDNLZohTnhkI888XGuDd3Yh5CDNXBZp1Hxg=";
  };

  licenseFile = fetchurl {
    url = "https://raw.githubusercontent.com/lxgw/LxgwXiHei/v${version}/LICENSE.md";
    hash = "sha256-oYax861LjVakPclmN85V9apPREYCXWJHZB1O8TxLsps=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 "$src" "$out/share/fonts/truetype/LXGWXiHeiMN.ttf"
    install -Dm644 "$licenseFile" "$out/share/licenses/$pname/LICENSE.md"

    runHook postInstall
  '';

  meta = {
    description = "Modern print variant of LXGW XiHei, a Chinese sans-serif font";
    homepage = "https://github.com/lxgw/LxgwXiHei";
    license = lib.licenses.ipa;
    platforms = lib.platforms.all;
  };
}
