{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "openspec-pi";
  version = "0.2.1";

  src = fetchurl {
    url = "https://registry.npmjs.org/openspec-pi/-/openspec-pi-${finalAttrs.version}.tgz";
    hash = "sha512-XLfJ28YuM5UAu7Djk+nUlsTjJprqfJysczdr98TKAy5NLyfHke3xURctUH1Ul/2Qwq2qBDsrZtyg9x5bonOsrw==";
  };

  # The slash commands and their skills ship the same change-selection policy.
  postPatch = ''
    substituteInPlace \
      prompts/opsx-{apply,archive,continue,sync,update,verify}.md \
      skills/openspec-{apply-change,archive-change,continue-change,sync-specs,update-change,verify-change}/SKILL.md \
      --replace-fail 'If omitted, check if it can be inferred from conversation context. If vague or ambiguous you MUST prompt for available changes.' \
        'If omitted, use only a change the user explicitly selected for this task.' \
      --replace-fail 'If a name is provided, use it. Otherwise:
       - Infer from conversation context if the user mentioned a change
       - Auto-select if only one active change exists
       - If ambiguous, run' 'If no change is selected, run'

    for action in continue update; do
      substituteInPlace "prompts/opsx-$action.md" "skills/openspec-$action-change/SKILL.md" \
        --replace-fail 'the top 3-4 most recently modified changes' 'the active changes' \
        --replace-fail "Mark the most recently modified change as \"(Recommended)\" since it's likely what the user wants to $action." \
          'Do not recommend a change based on recency.'
    done
  '';

  dontBuild = true;
  installPhase = ''
    runHook preInstall
    # Install only resources that Pi can discover without the auto-context extension.
    mkdir -p "$out"
    cp -r skills prompts LICENSE "$out/"
    runHook postInstall
  '';

  meta = {
    description = "OpenSpec skills and prompt templates for Pi";
    homepage = "https://github.com/tobias-weiss-ai-xr/pi-openspec";
    license = lib.licenses.mit;
  };
})
