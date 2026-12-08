{ config, ... }:
{
  boot = {
    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "splash"
    ];
    plymouth.enable = true;
    loader = {
      systemd-boot.enable = true;
      systemd-boot.configurationLimit = 10;
      timeout = 1;
    };
    tmp.useTmpfs = true;
    zswap.enable = true;
  };

  system = {
    etc.overlay = {
      enable = true;
      mutable = false;
    };
    nixos-init.enable = true;
    stateVersion = "26.11";
  };
  systemd.enableEmergencyMode = false;

  environment = {
    # The tmpfs root has no persistent /etc/machine-id.
    etc."machine-id".text =
      builtins.substring 0 32 (builtins.hashString "sha256" "mid-${config.networking.hostName}") + "\n";
    pathsToLink = [ "/share/fish" ];
    stub-ld.enable = false;
  };
  programs.nix-ld.enable = true;
  documentation.enable = false;
  i18n.defaultLocale = "C.UTF-8";
  time.timeZone = "UTC";

  security = {
    polkit.enable = true;
    soteria.enable = true;
  };

  services = {
    dbus.implementation = "broker";
    gnome = {
      gnome-keyring.enable = true;
      gcr-ssh-agent.enable = false;
    };
    gvfs.enable = true;
    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };
    udisks2.enable = true;
    userborn.enable = true;
  };
}
