{ pkgs, inputs, ... }:
let
  secret = {
    owner = "cuskiy";
    mode = "0400";
  };
in
{
  environment.systemPackages = [
    pkgs.nil
    pkgs.openspec
  ];
  users.users.cuskiy.packages = [
    (import ../../../../fn/pi/nixpak.nix { inherit pkgs inputs; })
  ];

  sops.secrets = {
    deepseek_api_key = secret;
    openscale_api_key = secret;
    cf_relay_api_key = secret;
    github_token = secret;
  };
}
