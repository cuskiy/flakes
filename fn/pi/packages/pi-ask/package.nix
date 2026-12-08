{
  stdenvNoCC,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  nodejs,
  writableTmpDirAsHomeHook,
  fetchFromGitHub,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pi-ask";
  version = "1.2.0";
  src = fetchFromGitHub {
    owner = "eko24ive";
    repo = "pi-ask";
    rev = "v${finalAttrs.version}";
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
  nativeCheckInputs = [
    nodejs
    writableTmpDirAsHomeHook
  ];
  checkPhase = ''
    runHook preCheck
    pnpm run typecheck
    pnpm test
    runHook postCheck
  '';
  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/pi-ask
    cp -r src package.json skills docs LICENSE $out/lib/pi-ask/
    runHook postInstall
  '';
})
