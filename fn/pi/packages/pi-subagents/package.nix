{
  lib,
  buildNpmPackage,
  fetchurl,
}:
let
  version = "0.90.0";
  packageLock = fetchurl {
    url = "https://raw.githubusercontent.com/nicobailon/pi-subagents/v${version}/package-lock.json";
    hash = "sha256-1Eqv4mvGW2dCPURbIOUt3JWOcjQuX39TXSO49RJdNmM=";
  };
in
buildNpmPackage {
  pname = "pi-subagents";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/pi-subagents/-/pi-subagents-${version}.tgz";
    hash = "sha512-C8fc4uXluFCiE9GhTlepSeYPOCZ44v4DfUMa8KTy7DS/6YKGay+ap96d7BzenlkUlM17dnlLUtbB5DlDJOMJ5Q==";
  };

  # npm ships the compiled extension and child runners, but omits the lockfile.
  prePatch = "cp ${packageLock} package-lock.json";
  npmDepsHash = "sha256-qtYTJJ+BN715N9tzLOOPyAM5wymO0jfbVPi0HtRNkZo=";
  npmInstallFlags = [
    "--omit=dev"
    "--legacy-peer-deps"
  ];
  dontNpmBuild = true;
  dontNpmPrune = true;

  meta = {
    description = "Delegate work to Pi agents in the foreground, in parallel or in the background";
    homepage = "https://github.com/nicobailon/pi-subagents";
    license = lib.licenses.mit;
  };
}
