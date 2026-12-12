{
  lib,
  stdenvNoCC,
  pnpm_11,
  fetchPnpmDeps,
  pnpmConfigHook,
  esbuild,
  jq,
  fetchFromGitHub,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pi-processes";
  version = "0.13.9";

  src = fetchFromGitHub {
    owner = "aliou";
    repo = "pi-processes";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yPbafN/0F+XO0o8zLuiCxQSaX39RJJCh7dBivAloVPM=";
  };

  __structuredAttrs = true;
  nativeBuildInputs = [
    pnpm_11
    pnpmConfigHook
    esbuild
    jq
  ];
  pnpmInstallFlags = [
    "--prod"
    "--no-optional"
  ];
  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmInstallFlags
      ;
    pnpm = pnpm_11;
    fetcherVersion = 5;
    hash = "sha256-mzI8N5i+QWsXKJeAP8Ke8xIvSRvMkqGj5zheHRsO4Uo=";
  };

  # Upstream has no build script. Bundle its declared entries without Pi's peers.
  buildPhase = ''
    runHook preBuild
    mapfile -t entries < <(jq -r '.pi.extensions[]' package.json)
    esbuild "''${entries[@]}" --bundle --platform=node --format=esm \
      '--external:@earendil-works/*' --external:typebox \
      --outbase=. --outdir=dist --out-extension:.js=.mjs
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    jq '.pi.extensions |= map(sub("\\.ts$"; ".mjs"))' package.json > "$out/package.json"
    cp -r dist/extensions skills schema.json "$out/"
    runHook postInstall
  '';

  meta = {
    description = "Manage background processes in Pi";
    homepage = "https://github.com/aliou/pi-processes";
    license = lib.licenses.mit;
  };
})
