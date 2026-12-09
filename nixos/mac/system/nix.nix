{ pkgs, ... }:
{
  nix = {
    package = pkgs.nixVersions.latest;
    channel.enable = false;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
        "ca-derivations"
        "auto-allocate-uids"
        "cgroups"
      ];
      auto-allocate-uids = true;
      use-cgroups = true;
      system-features = [ "uid-range" ];

      flake-registry = "/etc/nix/registry.json";
      pure-eval = true;
      use-xdg-base-directories = true;
      auto-optimise-store = true;
      keep-derivations = true;

      builders-use-substitutes = true;
      extra-substituters = [
        "https://cuskiy.cachix.org"
        "https://yucic.cachix.org"
      ];
      extra-trusted-public-keys = [
        "cuskiy.cachix.org-1:lvYOG5dv19Xqamz3UmrrsQmZtxpM5DfxJrqNJFPyf0A="
        "yucic.cachix.org-1:lwjoRm/UiIlLPHjMJQDtw5ky/NXYSYX9rR3CygAj6Ko="
      ];
      trusted-users = [
        "root"
        "cuskiy"
      ];
    };
  };
}
