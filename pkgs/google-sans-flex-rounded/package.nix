{
  lib,
  stdenvNoCC,
  fetchurl,
  python3,
}:
let
  source = "https://raw.githubusercontent.com/google/fonts/5026800714d07231937d92eb4cceabf06e05d74e/ofl/googlesansflex";
  license = fetchurl {
    url = "${source}/OFL.txt";
    hash = "sha256-/BPWn2PjbShLbjg9TRRj2K1ATwqgZeV8+WElLVEGMTc=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "google-sans-flex-rounded";
  version = "5.000";

  src = fetchurl {
    url = "${source}/GoogleSansFlex%5BROND,opsz,slnt,wdth,wght%5D.ttf";
    hash = "sha256-qax3B5iFfV6KxZPO1Csi5Ap8CM7Jgxn5Kw7Mwng6d7o=";
  };
  dontUnpack = true;
  dontBuild = true;
  nativeBuildInputs = [ (python3.withPackages (ps: [ ps.fonttools ])) ];

  installPhase = ''
    runHook preInstall
    dest="$out/share/fonts/truetype"
    mkdir -p "$dest"
    # Pin only roundness so apps can still choose weight, width, and slant.
    python3 - "$src" "$dest/GoogleSansFlexRounded.ttf" <<'PY'
    import sys
    from fontTools.ttLib import TTFont
    from fontTools.varLib.instancer import instantiateVariableFont

    font = instantiateVariableFont(TTFont(sys.argv[1]), {"ROND": 100})
    name_ids = {1, 3, 4, 6, 16, 21, 25}
    name_ids.update(instance.postscriptNameID for instance in font["fvar"].instances)
    for name in font["name"].names:
        if name.nameID in name_ids:
            value = name.toUnicode()
            name.string = value.replace("Google Sans Flex", "Google Sans Flex Rounded").replace(
                "GoogleSansFlex", "GoogleSansFlexRounded"
            )
    font.save(sys.argv[2])
    PY
    install -Dm644 ${license} "$out/share/licenses/google-sans-flex-rounded/OFL.txt"
    runHook postInstall
  '';

  meta = {
    description = "Google Sans Flex with full roundness";
    homepage = "https://github.com/googlefonts/googlesans-flex";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
}
