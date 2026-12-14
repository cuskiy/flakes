{ pkgs, piPackage }:
let
  packages = pkgs.lib.packagesFromDirectoryRecursive {
    inherit (pkgs) callPackage;
    directory = ./packages;
  };
  registry = import ./registry.nix { inherit packages; };
  configFiles = import ./agent {
    inherit pkgs registry piPackage packages;
  };
in
packages
// {
  inherit configFiles;
  pi-config = pkgs.linkFarm "pi-config" configFiles;
}
