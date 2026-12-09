{ nixpkgs, overlay }:
let
  pkgs = import nixpkgs {
    system = "aarch64-linux";
    overlays = [ overlay ];
  };
in
pkgs.linux-asahi.kernel
