{ lib, ... }:
{
  services = {
    upower.enable = true;
    logind.settings.Login = {
      HandlePowerKey = "sleep";
      HandleLidSwitch = "ignore";
    };

    tlp = {
      enable = true;
      settings = {
        TLP_ENABLE = 1;
        TLP_DISABLE_DEFAULTS = 1;
        TLP_AUTO_SWITCH = 2;
        TLP_PROFILE_AC = "PRF";
        TLP_PROFILE_BAT = "SAV";
        TLP_PROFILE_DEFAULT = "BAL";

        CPU_SCALING_GOVERNOR_ON_AC = "schedutil";
        CPU_SCALING_GOVERNOR_ON_BAT = "schedutil";
        CPU_SCALING_GOVERNOR_ON_SAV = "schedutil";

        CPU_SCALING_MAX_FREQ_ON_AC = 3204000;
        CPU_SCALING_MAX_FREQ_ON_BAT = 2400000;
        CPU_SCALING_MAX_FREQ_ON_SAV = 2400000;

        CPU_BOOST_ON_AC = 1;
        CPU_BOOST_ON_BAT = 0;
        CPU_BOOST_ON_SAV = 0;
      };
    };

    power-profiles-daemon.enable = false;

    # macsmc exposes a single end threshold; the kernel derives the start
    # threshold (end - 5). 80 is the fixed charge-limit mode on modern firmware.
    udev.extraRules = ''
      ACTION=="add|change", SUBSYSTEM=="power_supply", KERNEL=="macsmc-battery", TEST=="charge_control_end_threshold", ATTR{charge_control_end_threshold}="80"
    '';
  };

  # The NixOS TLP module enables the x86 msr module unconditionally.
  hardware.cpu.x86.msr.enable = lib.mkForce false;
}
