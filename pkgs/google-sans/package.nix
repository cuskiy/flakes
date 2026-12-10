{
  lib,
  stdenvNoCC,
  fetchurl,
  installFonts,
  unzip,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "google-sans";
  version = "14.000";

  src = fetchurl {
    url = "https://github.com/googlefonts/googlesans/releases/download/v${finalAttrs.version}/GoogleSans-v${finalAttrs.version}.zip";
    hash = "sha256-0zjw509eq+rYaoW4ft9MxQzWVhGW2+Fz0dtBOelbPKc=";
  };
  ofl = fetchurl {
    url = "https://raw.githubusercontent.com/googlefonts/googlesans/v${finalAttrs.version}/OFL.txt";
    hash = "sha256-gxtuBBcFhzw+bvsYxMliArxByL5CpFbT0mxHq/FIFtA=";
  };

  nativeBuildInputs = [ unzip installFonts ];
  # The release also contains static, Android, and Figma versions of the same families.
  sourceRoot = "build/GoogleSans/variable";
  dontBuild = true;

  postInstall = ''
    install -Dm644 "$ofl" "$out/share/licenses/google-sans/OFL.txt"
  '';

  meta = {
    description = "Google Sans variable fonts for desktop use";
    homepage = "https://github.com/googlefonts/googlesans";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
})
