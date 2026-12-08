{ stdenvNoCC, fetchFromGitHub }:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pi-copy-message";
  version = "4.0.16";
  src = fetchFromGitHub {
    owner = "fitchmultz";
    repo = "pi-copy-message";
    rev = "v${finalAttrs.version}";
    hash = "sha256-ZMmROFXDMqjvQXDk+IwlHmCHbvMhuvb/X83ZPLL47F4=";
  };
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/${finalAttrs.pname}
    cp -r package.json src extensions LICENSE $out/lib/${finalAttrs.pname}/
    runHook postInstall
  '';
})
