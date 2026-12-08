{ pkgs }:
let
  packages = import ./packages { inherit pkgs; };
  registry = import ./registry.nix { inherit packages; };
  configFiles = import ./agent { inherit pkgs registry; };
in
packages
// {
  inherit configFiles;
  pi-config = pkgs.linkFarm "pi-config" configFiles;
}
