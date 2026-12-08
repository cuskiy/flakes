{ lib, ... }:
{
  environment.defaultPackages = lib.mkForce [ ];

  programs = {
    bash = {
      enable = false;
      completion.enable = false;
    };
    command-not-found.enable = false;
  };

  system.tools.nixos-generate-config.enable = false;
  system.tools.nixos-rebuild.enable = false;
}
