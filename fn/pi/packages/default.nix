{ pkgs }:
let
  inherit (pkgs) callPackage;
in
{
  chrome-cdp = callPackage ./chrome-cdp/package.nix { };
  pi-ask = callPackage ./pi-ask/package.nix { };
  pi-ast-sgrep = callPackage ./pi-ast-sgrep/package.nix { };
  pi-context-view = callPackage ./pi-context-view/package.nix { };
  pi-copy-message = callPackage ./pi-copy-message/package.nix { };
  pi-diff = callPackage ./pi-diff/package.nix { };
  pi-goal-x = callPackage ./pi-goal-x/package.nix { };
  pi-lsp-client = callPackage ./pi-lsp-client/package.nix { };
  pi-mono-btw = callPackage ./pi-mono-btw/package.nix { };
  pi-nix-build = callPackage ./pi-nix-build/package.nix { };
  pi-processes = callPackage ./pi-processes/package.nix { };
  pi-web-access = callPackage ./pi-web-access/package.nix { };
}
