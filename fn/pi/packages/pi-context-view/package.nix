{ stdenvNoCC, fetchFromGitHub }:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pi-context-view";
  version = "0.9.0";
  src = fetchFromGitHub {
    owner = "dimk90";
    repo = "pi-context-view";
    rev = "v${finalAttrs.version}";
    hash = "sha256-Wu9iTP+JRMZKQXqLb4ToEcb3kd9JegJE6BkP6Ss7dwU=";
  };
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/${finalAttrs.pname}
    cp -r package.json src LICENSE $out/lib/${finalAttrs.pname}/
    runHook postInstall
  '';
})
