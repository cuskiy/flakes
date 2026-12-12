{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  esbuild,
  nodejs,
  npmHooks,
  writableTmpDirAsHomeHook,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pi-nix-build";
  version = "0.2.2";

  src = fetchFromGitHub {
    owner = "Moraxyc";
    repo = "pi-nix-build";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4vulp8IdHFx7xb/reRe9CaHJTIDkNocxl9Tp9m/v3J0=";
  };

  # The upstream build only needs esbuild. Pi provides the runtime peers.
  nativeBuildInputs = [
    nodejs
    esbuild
    npmHooks.npmBuildHook
    writableTmpDirAsHomeHook
  ];
  npmBuildScript = "build";

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -r package.json dist LICENSE "$out/"
    runHook postInstall
  '';

  meta = {
    description = "Run Nix builds with live progress in Pi";
    homepage = "https://github.com/Moraxyc/pi-nix-build";
    license = lib.licenses.mit;
  };
})
