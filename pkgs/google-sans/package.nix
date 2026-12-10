{
  lib,
  stdenvNoCC,
  fetchurl,
}:
let
  source = "https://raw.githubusercontent.com/google/fonts/5026800714d07231937d92eb4cceabf06e05d74e/ofl/googlesans";
  upright = fetchurl {
    url = "${source}/GoogleSans%5BGRAD,opsz,wght%5D.ttf";
    hash = "sha256-0Kh9g1qUS4tA0OgqVlG7WauXuTairu1ZRutX57KjqQo=";
  };
  italic = fetchurl {
    url = "${source}/GoogleSans-Italic%5BGRAD,opsz,wght%5D.ttf";
    hash = "sha256-tmYqvSExytGySHUBSafytkT4cevMmvf+TNETXNKQttE=";
  };
  license = fetchurl {
    url = "${source}/OFL.txt";
    hash = "sha256-K3XvIPE9g6dRSu5FLEeCwgzcn/Le4XYA9E03oG1PuVg=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "google-sans";
  version = "14.000";
  dontUnpack = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 ${upright} "$out/share/fonts/truetype/GoogleSans.ttf"
    install -Dm644 ${italic} "$out/share/fonts/truetype/GoogleSans-Italic.ttf"
    install -Dm644 ${license} "$out/share/licenses/google-sans/OFL.txt"
    runHook postInstall
  '';

  meta = {
    description = "Google Sans font family";
    homepage = "https://github.com/googlefonts/googlesans";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
}
