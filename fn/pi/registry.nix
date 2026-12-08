{ packages }:
let
  packageRoot = pkg: "${pkg}/${pkg.piPackagePath or "lib/${pkg.pname}"}";
  extensionEntry = pkg: "${pkg}/${pkg.piExtensionPath}";
  extensionPackage = pkg: {
    source = packageRoot pkg;
    skills = [ ];
  };
in
{
  packages = map extensionPackage [
    packages.pi-ast-sgrep
    packages.pi-context-view
    packages.pi-copy-message
    packages.pi-mono-btw
    packages.pi-processes
    packages.pi-nix-build
    packages.pi-lsp-client
    packages.pi-diff
    packages.pi-goal-x
    packages.pi-ask
  ];
  skills = [
    "${packages.chrome-cdp}/share/skills/chrome-cdp"
    "${./core/skills/project-teach}"
  ];
  extensions = [
    "${./core/extensions/environment-context.ts}"
    "${./core/extensions/discussion.ts}"
    "${./core/extensions/direnv.ts}"
    (extensionEntry packages.pi-web-access)
  ];
}
