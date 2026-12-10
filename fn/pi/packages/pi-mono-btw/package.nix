{ stdenvNoCC, fetchFromGitHub }:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pi-mono-btw";
  version = "1.7.4";
  src = fetchFromGitHub {
    owner = "emanuelcasco";
    repo = "pi-mono-extensions";
    tag = "pi-mono-btw@${finalAttrs.version}";
    hash = "sha256-FJoqYfxe52sH9uKKMFJjS+u0CIAyJZaiDOzqANuRxE0=";
  };
  patches = [ ./remove-build-shortcut.patch ];
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/${finalAttrs.pname}"
    cp extensions/btw/{package.json,index.ts,README.md,CHANGELOG.md} "$out/lib/${finalAttrs.pname}/"
    runHook postInstall
  '';
})
