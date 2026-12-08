{
  lib,
  buildNpmPackage,
  esbuild,
  jq,
  fetchFromGitHub,
}:
buildNpmPackage (finalAttrs: {
  pname = "pi-lsp-client";
  version = "0.2.0";
  src = fetchFromGitHub {
    owner = "code-yeongyu";
    repo = "pi-lsp-client";
    rev = "v${finalAttrs.version}";
    hash = "sha256-YnBazeGvh3UdDklO2jPLLKnuqpZ9YCJ4l4uZELwwXGE=";
  };
  npmDepsHash = "sha256-d9VZ5r90zgq7MPgUVzVFd7b2warnWxBd5vgmse8n9u8=";
  npmFlags = [ "--legacy-peer-deps" ];
  nativeBuildInputs = [
    esbuild
    jq
  ];
  patches = [
    ./initialized-params.patch
    ./project-trust.patch
  ];
  # Pi supplies its peers. Unused upstream dev entries lack integrity fields.
  postPatch = ''
    ${lib.getExe jq} 'del(.devDependencies)' package.json > package.json.tmp
    mv package.json.tmp package.json
    ${lib.getExe jq} '.packages |= with_entries(select(.value.dev != true and .value.peer != true)) | del(.packages[""].devDependencies)' \
      package-lock.json > package-lock.json.tmp
    mv package-lock.json.tmp package-lock.json
  '';
  buildPhase = ''
    runHook preBuild
    esbuild src/index.ts --bundle --platform=node --format=esm '--external:@earendil-works/*' --outfile=dist/index.mjs
    jq '.pi.extensions = ["./dist/index.mjs"] | .files = ["dist", "NOTICE"]' package.json > package.json.tmp
    mv package.json.tmp package.json
    runHook postBuild
  '';

  passthru.piPackagePath = "lib/node_modules/${finalAttrs.pname}";

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    node --check "$out/${finalAttrs.passthru.piPackagePath}/dist/index.mjs"
    runHook postInstallCheck
  '';

  meta = {
    description = "Language Server Protocol tools for Pi";
    homepage = "https://github.com/code-yeongyu/pi-lsp-client";
    license = lib.licenses.mit;
  };
})
