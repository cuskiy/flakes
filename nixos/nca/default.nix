{ inputs, pkgs, ... }:
{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.preservation.nixosModules.preservation
    inputs.sops-nix.nixosModules.sops
    ./disk.nix
    ./network.nix
    ./services/openssh.nix
    ./services/rktpb
    ./services/continuwuity.nix
    ./services/caddy.nix
    ./services/dex.nix
  ];

  sops.age = {
    keyFile = "/persist/var/lib/sops.key";
    sshKeyPaths = [ ];
  };
  sops.gnupg.sshKeyPaths = [ ];

  documentation.enable = false;
  environment.defaultPackages = [ ];
  programs.command-not-found.enable = false;
  system.tools.nixos-generate-config.enable = false;

  system.nixos-init.enable = true;
  system.etc.overlay.enable = true;
  services.userborn.enable = true;

  systemd.enableEmergencyMode = false;
  boot.initrd.systemd.emergencyAccess = false;

  nixpkgs.hostPlatform = "aarch64-linux";
  system.stateVersion = "26.11";

  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.loader.systemd-boot.enable = true;
  boot.initrd.availableKernelModules = [
    "virtio_net"
    "virtio_mmio"
    "9p"
    "9pnet_virtio"
    "virtiofs"
    "virtio_pci"
    "virtio_blk"
    "virtio_scsi"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [
    "virtio_balloon"
    "virtio_console"
    "virtio_rng"
    "virtio_gpu"
  ];

  preservation = {
    enable = true;
    preserveAt."/persist".files = [
      {
        file = "/etc/machine-id";
        inInitrd = true;
      }
      { file = "/var/lib/systemd/timers/stamp-rktpb-clear.timer"; }
    ];
  };

  # The bind-mounted machine ID is already on persistent storage.
  systemd.suppressedSystemUnits = [
    "systemd-machine-id-commit.service"
    "rescue.target"
    "rescue.service"
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

}
