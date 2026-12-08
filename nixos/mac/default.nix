{ self, inputs, ... }:
{
  imports = [
    ./hardware/apple.nix
    ./hardware/bluetooth.nix
    ./hardware/disk.nix
    ./resources/default.nix
    ./software/default.nix
    ./software/pi/default.nix
    ./software/pi/pi/default.nix
    ./software/sing-box/default.nix
    ./system/default.nix
    ./system/fonts.nix
    ./system/input-method.nix
    ./system/minimal.nix
    ./system/mpd.nix
    ./system/network.nix
    ./system/nix.nix
    ./system/power.nix
    ./system/preservation.nix
    ./system/sops.nix
    ./system/sway-session.nix
    ./system/theme.nix
    ./system/user.nix
    inputs.apple-silicon-support.nixosModules.apple-silicon-support
    inputs.preservation.nixosModules.preservation
    inputs.sops-nix.nixosModules.sops
  ];

  nixpkgs.overlays = [ self.overlays.default ];
  nix = {
    registry = {
      self.flake = self;
      nixpkgs.flake = inputs.nixpkgs;
    };
    nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
    settings.nix-path = [ "nixpkgs=${inputs.nixpkgs}" ];
  };
}
