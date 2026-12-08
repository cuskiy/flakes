{ buildNpmPackage, fetchFromGitHub }:
buildNpmPackage (finalAttrs: {
  pname = "pi-web-access";
  version = "0.48.0";
  src = fetchFromGitHub {
    owner = "nicobailon";
    repo = "pi-web-access";
    rev = "v${finalAttrs.version}";
    hash = "sha256-kvxwqQzvUEvBU8URxTCe4hGbWiUa41TbsdtdiM6+GqE=";
  };
  npmDepsHash = "sha256-kmyoh7lvHssAhSBU2qKqk9ElGgm6Z5BZUtBjy1+hri4=";
  npmFlags = [ "--legacy-peer-deps" ];
  postBuild = "node scripts/pi-extensions-dist.js dist";

  # Load the Pi extension, not the standalone MCP CLI.
  passthru.piExtensionPath = "lib/node_modules/${finalAttrs.pname}/dist/index.js";
})
