{ packages }:
let
  npmRoot = pkg: "${pkg}/lib/node_modules/${pkg.pname}";
in
{
  packages = [
    "${packages.pi-copy-message}"
    "${packages.pi-btw}"
    "${packages.pi-processes}"
    (npmRoot packages.pi-subagents)
    "${packages.pi-nix-build}"
    (npmRoot packages.pi-lsp-client)
    "${packages.pi-diff}"
    "${packages.pi-goal-x}"
    "${packages.pi-magic-context}"
    "${packages.pi-ask}"
    "${./extensions/ask.ts}"
    (npmRoot packages.pi-web-access)
    "${packages.modern-web-guidance}"
    "${packages.pi-session-insights}"
    "${packages.ponytail}"
    # OpenSpec appends to the rendered prompt. Load it after structured prompt contributors.
    "${packages.openspec-pi}"
  ];
  skills = [ "${packages.chrome-cdp}/share/skills/chrome-cdp" ];
}
