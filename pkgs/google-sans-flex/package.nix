{
  fetchurl,
  lib,
  stdenvNoCC,
  unzip,
  installFonts,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "google-sans-flex";
  version = "5.000";

  src = fetchurl {
    url = "https://github.com/googlefonts/googlesans-flex/releases/download/v${finalAttrs.version}/GoogleSansFlex-v${finalAttrs.version}.zip";
    hash = "sha256-wgsAh43YAdG/wG13FzJEeUDHJVv5TPU4zgECx/sG+oU=";
  };
  ofl = fetchurl {
    url = "https://raw.githubusercontent.com/googlefonts/googlesans-flex/v${finalAttrs.version}/OFL.txt";
    hash = "sha256-gxtuBBcFhzw+bvsYxMliArxByL5CpFbT0mxHq/FIFtA=";
  };

  nativeBuildInputs = [
    unzip
    installFonts
  ];
  sourceRoot = ".";
  dontBuild = true;
  postInstall = ''
    install -Dm644 "$ofl" "$out/share/licenses/google-sans-flex/OFL.txt"
  '';

  meta = {
    description = "Stock Google Sans Flex variable typeface";
    homepage = "https://github.com/googlefonts/googlesans-flex";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
})
