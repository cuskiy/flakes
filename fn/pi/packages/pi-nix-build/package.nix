{
  stdenvNoCC,
  esbuild,
  fetchFromGitHub,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pi-nix-build";
  version = "0.2.2";
  src = fetchFromGitHub {
    owner = "Moraxyc";
    repo = "pi-nix-build";
    rev = "v${finalAttrs.version}";
    hash = "sha256-4vulp8IdHFx7xb/reRe9CaHJTIDkNocxl9Tp9m/v3J0=";
  };
  nativeBuildInputs = [ esbuild ];
  buildPhase = ''
    runHook preBuild
    esbuild src/index.ts --bundle --platform=node --format=esm '--external:@earendil-works/*' --external:typebox --outfile=dist/index.mjs
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/pi-nix-build
    cp -r package.json dist LICENSE $out/lib/pi-nix-build/
    runHook postInstall
  '';
})
