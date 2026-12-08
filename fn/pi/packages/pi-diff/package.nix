{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pi-diff";
  version = "0.1.4";
  src = fetchFromGitHub {
    owner = "phongndo";
    repo = "pi-diff";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EqL2fZKaCEPk2ReJe7l6SW0iWVFPI/JJeuzomDeOmt0=";
  };
  # Pi loads TypeScript directly and supplies both runtime peers.
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/pi-diff"
    cp -r package.json src "$out/lib/pi-diff/"
    runHook postInstall
  '';
  meta = {
    description = "Review session and Git diffs in Pi";
    homepage = "https://github.com/phongndo/pi-diff";
    license = lib.licenses.mit;
  };
})
