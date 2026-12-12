{ pkgs, inputs, ... }:
{
  environment.systemPackages = [ pkgs.nil ];
  users.users.cuskiy.packages = [
    (import ../../../../fn/pi/nixpak.nix {
      inherit pkgs;
      piPackage = inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.pi;
      mkNixPak = inputs.nixpak.lib.nixpak {
        inherit pkgs;
        inherit (pkgs) lib;
      };
    })
  ];
}
