let
  label = "ncaroot";
  subvolume = mountpoint: {
    inherit mountpoint;
    mountOptions = [ "compress=zstd" ];
  };
in
{
  disko.devices.disk.system = {
    type = "disk";
    # Reconfirm the target from rescue before invoking disko.
    device = "/dev/vda";
    imageSize = "8G";
    content = {
      type = "gpt";
      partitions = {
        esp = {
          priority = 1;
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        system = {
          size = "100%";
          content = {
            type = "btrfs";
            extraArgs = [
              "-L"
              label
            ];
            subvolumes = {
              "@nix" = subvolume "/nix";
              "@persist" = subvolume "/persist";
            };
          };
        };
      };
    };
  };

  disko.devices.nodev."/" = {
    fsType = "tmpfs";
    mountOptions = [
      "mode=755"
      "size=1G"
      "nodev"
      "nosuid"
    ];
  };

  fileSystems."/persist".neededForBoot = true;

  swapDevices = [
    {
      device = "/persist/swapfile";
      size = 8 * 1024; # MiB
    }
  ];
}
