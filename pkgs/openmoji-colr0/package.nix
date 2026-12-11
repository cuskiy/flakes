{
  fetchurl,
  lib,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "openmoji-colr0";
  version = "17.0.0";

  src = fetchurl {
    url = "https://raw.githubusercontent.com/hfg-gmuend/openmoji/${finalAttrs.version}/font/OpenMoji-color-glyf_colr_0/OpenMoji-color-glyf_colr_0.ttf";
    hash = "sha256-g3b+4HRkns4jX6ug0VfYUfPZNjLwVArRFl/roaupujc=";
  };
  licenseFile = fetchurl {
    url = "https://raw.githubusercontent.com/hfg-gmuend/openmoji/${finalAttrs.version}/LICENSE.txt";
    hash = "sha256-XkNv+P+7d9hgciDpvOIMiRXYYAEP7rbB6+9ahWiOmzk=";
  };

  dontUnpack = true;
  installPhase = ''
    runHook preInstall
    install -Dm644 "$src" "$out/share/fonts/truetype/OpenMoji-Color.ttf"
    install -Dm644 "$licenseFile" "$out/share/licenses/openmoji-colr0/LICENSE.txt"
    runHook postInstall
  '';

  meta = {
    description = "OpenMoji color emoji font in COLR v0 format";
    homepage = "https://openmoji.org/";
    license = lib.licenses.cc-by-sa-40;
    platforms = lib.platforms.all;
  };
})
