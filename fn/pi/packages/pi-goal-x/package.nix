{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pi-goal-x";
  version = "0.35.6";
  src = fetchurl {
    url = "https://registry.npmjs.org/pi-goal-x/-/pi-goal-x-${finalAttrs.version}.tgz";
    hash = "sha512-Aoxc600vgzi2Xuq36TWyoBc5gWgW72zUKsdySXMDb312+TM7Tfh9eqVZ/hT3P5Ar51Ee6I9oMQx9GTj4JGjg7A==";
  };
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/${finalAttrs.pname}"
    cp -R . "$out/lib/${finalAttrs.pname}/"
    runHook postInstall
  '';
  meta = {
    description = "User-confirmed goals and plans for Pi";
    homepage = "https://github.com/tmonk/pi-goal-x";
    license = lib.licenses.mit;
  };
})
