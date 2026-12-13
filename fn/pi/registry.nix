{ packages }:
let
  npmRoot = pkg: "${pkg}/lib/node_modules/${pkg.pname}";
in
{
  packages = [
    "${packages.pi-copy-message}"
    "${packages.pi-btw}"
    "${packages.pi-processes}"
    "${packages.pi-nix-build}"
    (npmRoot packages.pi-lsp-client)
    "${packages.pi-diff}"
    "${packages.pi-goal-x}"
    "${packages.pi-magic-context}"
    "${packages.pi-ask}"
    (npmRoot packages.pi-web-access)
    "${packages.modern-web-guidance}"
    "${packages.pi-session-insights}"
    # OpenSpec appends to the rendered prompt. Load it after structured prompt contributors.
    "${packages.openspec-pi}"
  ];
  extensions = [ "${./extensions/ask.ts}" ];
  skills = [ "${packages.chrome-cdp}/share/skills/chrome-cdp" ];
}
