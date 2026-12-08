{ inputs, ... }:
{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.preservation.nixosModules.preservation
    ./disk.nix
    ./network.nix
  ];

  documentation = {
    enable = false;
    doc.enable = false;
    info.enable = false;
    man.enable = false;
    nixos.enable = false;
  };
  environment.stub-ld.enable = false;
  programs.fish.generateCompletions = false;
  services.logrotate.enable = false;
  services.udisks2.enable = false;
  xdg = {
    autostart.enable = false;
    icons.enable = false;
    mime.enable = false;
    sounds.enable = false;
  };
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

  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAttS+KYbh1reDXPj1MaoDJ9k2NffdEuM89Mm5/qAz4jqxDsIE5f/g88EghWIn9GxEn5oZiHja2bpfnyxxkAJnyJ37Bk4/jnzfTMLJOgqGVYhCGf2HzIo0XCui3L7ruQL9dGj+ecZkncCTblEavnzOPZNpDhg5QWwYmhsJJJUZuodd4MqcWpOdNagt4dqjEWKgGP0QtSeN532MKMiZAEUvBAV0LwoqDoMeBbxCfTtq0AprOh3sHnbIJ8vQFw22xOJLmiqZ3SiSvcO9NS/ygPD8uK9wU07rG1rLd2NYzJgDiQ5B1YqMd2y3fG6rhofVX2cEk4l/H/wFx+PPagdM8Bqi1Cp32INy3510zXn9rmnkLAV3hERWSbHRJ7FPC+0x7ddM7b+oiABXGHCV1yqT9RNUu4b+mOgjP2HvMFwzsyzk/Cs93wiy3yVmlOM5uLoh7gRLoAEzYGrSXclPOiASuljwwNokAGAUyXAZbJRAKhlvkOFlN5iJrmr5aQZbcmJISeClBAEJNYAgae0acVjQGXxgvYLKjwQDcsX39qWPlo7/NA5+uYAUpRM3fc0Srv8VAiU69fPW9TZvco6rH11inw5NbvMIC4u9CNPfP3LVaioBDVgV11mWDlRf0fYc3qtI9A/lBn46uz8RFr7o11RQUXqJQ8szfpxHYUH2PFFHON9Kqcme2yOE4fK++MnruYuE9rEOkuuaSVjdnoD6D8Nu9XZ6/ei5U2kgJDV7xQCYvULozxC7ugm52fkYYowuC2rURqin230tTvt2lN+0On/f/hJBIY8q6BZ4j4jiHkQKnZtGaXUuFJd0EOdX+dloMDzraHf5tBF/6GcNQs9njlNJNLYXE8hE4uSUQAo/5Z5Q7UqcMfwNMa1/xDUrXMFlhUgEyc7vIs1mwIXa4Cr1xRuEZSwbqDjFUsN0ty07OkrJJdeEEsB5DO7T78ul1a9gyNlGpi51aode8GR5XFSdbrVe9deR3uxFWykkKr1L+kdGQzbHxpidFX6c3ZNLFhs96fYsVdbWZsP+9SjcefHWOk68lKTKiSxFeUbci7sP29Yy+JxMEgRq7219C2UTSg9/WZhLHpOJMG96tJz0btaA032tko0SLxJrvbVAKLzcI27fuLkyXl/aPUCP/opDeJ9fYgcIKLrGiec7i67D1Uf1Xhh/8uEMeQytqTX2fOHmRksuLqEHULV2rgOHQZ8NqMk9XcHnrRvICfxAWxy9iHwwdFQsAKMFNdZkgWge4NHdRqXfENPGpV0rmtobjMIEZ8QNRyB5h4BdFsZPWnDSPwAb8eHTZMoytQVaK4G0fmxG59nj1NaiwR2hDTmmrkX/ecEWNhr2X4lJMuor4GiyyJOlBWrXK+PedKsD2WjS+fvu+3XXrdU5nOC07kTlRb6AYwRgisvCYY8Z4huGXOn3beNE+yoJEf9U3oMaA/aVyvrjtkSLZsHkDY2naDl4qq38lDUIB5lHQ+3FQf32Fia2+wjpAJNWQNQFRJizCzw4J2zyx2GZvUtAyykjQZebQkvOkLKd/ST+j3Sa57ZcW+/hxLdvCaU0wSO2xMOvUB5kbaiLvPTZml/GGIUOY54/IpZUrHltaw1xXHDlng/pqxJRPajg+7GNtMHZDv+zRapOw7tOh75ya4aBT3hsfOqtj92xuGmHiYy4Pd+3EaKDwYVKjiy2z1rRUsk9OlE10YvDvBUpJU/HOVJcDtFsi7Q/mGRSmb02aJ5+ityJtqzxdlta5Cn5TpwpBT3swKQuOKYJ8+CNPyv/06wl1KVHRdK5lFB41YsCfwYoAqHJ cuskiy@mac"
  ];
  services.openssh = {
    enable = true;
    hostKeys = [
      {
        type = "mldsa44-ed25519";
        path = "/persist/etc/ssh/ssh_host_mldsa44_ed25519_key";
      }
    ];
    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PubkeyAcceptedAlgorithms = "ssh-mldsa44-ed25519";
    };
  };
  systemd.tmpfiles.rules = [ "d /persist/etc/ssh 0700 root root -" ];
}
