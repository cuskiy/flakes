{ pkgs, inputs, ... }:
{
  environment.systemPackages = [ pkgs.nil ];
  users.users.cuskiy.packages = [
    (import ../../../../fn/pi/nixpak.nix {
      inherit pkgs;
      mkNixPak = inputs.nixpak.lib.nixpak {
        inherit pkgs;
        inherit (pkgs) lib;
      };
    })
  ];
  # users.users.cuskiy.packages = [ pkgs.pi-coding-agent ];

}
