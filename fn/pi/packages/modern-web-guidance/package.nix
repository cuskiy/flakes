{
  lib,
  stdenvNoCC,
  fetchurl,
  makeBinaryWrapper,
  nodejs,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "modern-web-guidance";
  version = "1.0.4";

  src = fetchurl {
    url = "https://registry.npmjs.org/modern-web-guidance/-/modern-web-guidance-${finalAttrs.version}.tgz";
    hash = "sha512-OudeK9K1TMmHc9v7eEwX7oULGeEzwQXry2JKNeLdqcLuWrqHCx5zyt+vTFX35PPBXsN4ym/45JQ+HWgdFiWSPA==";
  };

  nativeBuildInputs = [ makeBinaryWrapper ];
  dontBuild = true;
  dontPatchShebangs = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin"
    cp -r . "$out/"
    makeBinaryWrapper ${lib.getExe nodejs} "$out/bin/modern-web-guidance" \
      --add-flag "$out/skills/modern-web-guidance/modern-web.mjs"
    runHook postInstall
  '';

  meta = {
    description = "Chrome's web development guides, skills and local search CLI";
    homepage = "https://developer.chrome.com/docs/modern-web-guidance";
    mainProgram = "modern-web-guidance";
    license = lib.licenses.asl20;
  };
})
