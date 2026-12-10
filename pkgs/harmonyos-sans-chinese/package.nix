{
  lib,
  stdenvNoCC,
  fetchurl,
  installFonts,
  unzip,
}:
stdenvNoCC.mkDerivation {
  pname = "harmonyos-sans-chinese";
  version = "1.0";

  src = fetchurl {
    url = "https://developer.huawei.com/images/download/general/HarmonyOS-Sans.zip";
    hash = "sha256-+wLIbjWM2arY1N+pV+5QI4Hn7i6USZqRM63UMkts5po=";
  };
  sourceRoot = "HarmonyOS Sans";
  unpackPhase = ''
    runHook preUnpack
    unzip -q "$src" 'HarmonyOS Sans/HarmonyOS_Sans_SC/*' 'HarmonyOS Sans/HarmonyOS_Sans_TC/*'
    runHook postUnpack
  '';
  nativeBuildInputs = [ unzip installFonts ];
  dontBuild = true;
  preferLocalBuild = true;
  allowSubstitutes = false;

  postInstall = ''
    for region in SC TC; do
      install -Dm644 "HarmonyOS_Sans_$region/LICENSE.txt" "$out/share/licenses/$pname/$region/LICENSE.txt"
    done
  '';

  meta = {
    description = "Huawei HarmonyOS Sans for Simplified and Traditional Chinese";
    homepage = "https://developer.huawei.com/consumer/cn/design/resource-V1/";
    license = lib.licenses.unfree;
    platforms = lib.platforms.all;
    hydraPlatforms = [ ];
  };
}
