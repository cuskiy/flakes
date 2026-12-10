{
  lib,
  stdenvNoCC,
  fetchurl,
  installFonts,
  python3,
  unzip,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "google-sans-flex-rounded";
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
    (python3.withPackages (ps: [ ps.fonttools ]))
  ];
  sourceRoot = ".";

  buildPhase = ''
    runHook preBuild
    # The release contains one variable TTF. Install the rounded instance, not both.
    mv GoogleSansFlex*.ttf "$TMPDIR/flex-source"
    python3 - "$TMPDIR/flex-source" GoogleSansFlexRounded.ttf <<'PY'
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
    runHook postBuild
  '';

  postInstall = ''
    install -Dm644 "$ofl" "$out/share/licenses/google-sans-flex-rounded/OFL.txt"
  '';

  meta = {
    description = "Google Sans Flex with full roundness";
    homepage = "https://github.com/googlefonts/googlesans-flex";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
})
