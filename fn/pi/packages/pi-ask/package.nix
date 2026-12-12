{
  lib,
  stdenvNoCC,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  nodejs,
  fetchFromGitHub,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pi-ask";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "eko24ive";
    repo = "pi-ask";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lHAJMmtlnZyHU+QYUOyAiwnksm+DBu1FPqXhhr9qPLo=";
  };

  nativeBuildInputs = [
    pnpm_10
    pnpmConfigHook
  ];
  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_10;
    fetcherVersion = 5;
    hash = "sha256-0Y4KzM6bdyiFhX+n+bxSSPDZW1gvoNx8slfVno41u5k=";
  };
  dontBuild = true;

  doCheck = true;
  nativeCheckInputs = [ nodejs ];
  checkPhase = ''
    runHook preCheck
    pnpm run typecheck
    pnpm test
    runHook postCheck
  '';

  # The pnpm dependencies are only needed for the checks.
  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -r package.json src skills docs LICENSE "$out/"
    runHook postInstall
  '';

  meta = {
    description = "Interactive clarification questions for Pi";
    homepage = "https://github.com/eko24ive/pi-ask";
    license = lib.licenses.mit;
  };
})
