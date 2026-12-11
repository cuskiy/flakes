{
  lib,
  fetchurl,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation rec {
  pname = "lxgw-zhisong-mn";
  version = "1.003";

  src = fetchurl {
    url = "https://github.com/lxgw/LxgwZhiSong/releases/download/v${version}/LXGWZhiSongMN.ttf";
    hash = "sha256-Vz51Og+5oPjRlXhHLj9kxMGDSg8i7VMaRPBmwGTLGeg=";
  };

  licenseFile = fetchurl {
    url = "https://raw.githubusercontent.com/lxgw/LxgwZhiSong/v${version}/LICENSE.md";
    hash = "sha256-GOY54dXVdcuSaUx5sq7ReBojTrW+QgDBR5psJ+Ef3cw=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 "$src" "$out/share/fonts/truetype/LXGWZhiSongMN.ttf"
    install -Dm644 "$licenseFile" "$out/share/licenses/$pname/LICENSE.md"

    runHook postInstall
  '';

  meta = {
    description = "Modern print variant of LXGW ZhiSong, a Chinese serif font";
    homepage = "https://github.com/lxgw/LxgwZhiSong";
    license = lib.licenses.ipa;
    platforms = lib.platforms.all;
  };
}
