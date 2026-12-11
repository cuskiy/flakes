{
  lib,
  fetchurl,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation rec {
  pname = "lxgw-neozhisong";
  version = "1.071";

  src = fetchurl {
    url = "https://github.com/lxgw/LxgwNeoZhiSong/releases/download/v${version}/LXGWNeoZhiSong.ttf";
    hash = "sha256-/VhW+eQ1E6se1uUKvQV7N7UPFfquH/KSwCgEnxaMtE8=";
  };

  licenseFile = fetchurl {
    url = "https://raw.githubusercontent.com/lxgw/LxgwNeoZhiSong/v${version}/LICENSE.md";
    hash = "sha256-FIPH3gLc+LnFSzsarKv31r3zLUEspnJMApLqaOhi2M8=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 "$src" "$out/share/fonts/truetype/LXGWNeoZhiSong.ttf"
    install -Dm644 "$licenseFile" "$out/share/licenses/$pname/LICENSE.md"

    runHook postInstall
  '';

  meta = {
    description = "Simplified Chinese serif font derived from IPAex Mincho and IPAmj Mincho";
    homepage = "https://github.com/lxgw/LxgwNeoZhiSong";
    license = lib.licenses.ipa;
    platforms = lib.platforms.all;
  };
}
