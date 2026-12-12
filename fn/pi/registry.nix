{ packages }:
let
  extension = pkg: {
    source = "${pkg}";
    skills = [ ];
  };
  npmRoot = pkg: "${pkg}/lib/node_modules/${pkg.pname}";
in
{
  packages = map extension [
    packages.pi-copy-message
    packages.pi-mono-btw
    packages.pi-processes
    packages.pi-nix-build
    (npmRoot packages.pi-lsp-client)
    packages.pi-diff
    packages.pi-goal-x
    packages.pi-ask
    packages.pi-nested-agents-md
    packages.pi-openspec-status
    (npmRoot packages.pi-web-access)
  ] ++ [ "${packages.openspec-pi}" ];
  extensions = [ "${./extensions/ask.ts}" ];
  skills = [
    "${packages.chrome-cdp}/share/skills/chrome-cdp"
    "${./skills}"
  ];
  prompts = [ "${./prompts}" ];
}
