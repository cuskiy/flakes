{
  lib,
  stdenvNoCC,
  makeBinaryWrapper,
  nodejs_22,
  ungoogled-chromium,
}:
stdenvNoCC.mkDerivation {
  name = "chrome-cdp";
  dontUnpack = true;
  nativeBuildInputs = [ makeBinaryWrapper ];

  installPhase = ''
    runHook preInstall
    makeBinaryWrapper ${nodejs_22}/bin/node "$out/bin/cdp" \
      --add-flag ${./cdp.mjs} \
      --prefix PATH : ${lib.makeBinPath [ ungoogled-chromium ]}
    install -Dm644 ${./skill/SKILL.md} "$out/share/skills/chrome-cdp/SKILL.md"
    install -Dm644 ${./LICENSE} "$out/share/licenses/chrome-cdp/LICENSE"
    runHook postInstall
  '';

  meta = {
    description = "Lightweight Chrome DevTools Protocol CLI";
    mainProgram = "cdp";
    license = lib.licenses.mit;
  };
}
