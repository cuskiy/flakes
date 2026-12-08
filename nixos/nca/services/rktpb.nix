{ pkgs, ... }:
let
  domain = "pb.ity.moe";
  package = pkgs.callPackage ../../../fn/rktpb/package.nix { };
  disk = "/persist/var/lib/rktpb-disk";
  image = "${disk}/pastes.ext4";
  mount = "/var/lib/rktpb";
  uploads = "${mount}/uploads";
  prepare = pkgs.writeShellApplication {
    name = "rktpb-image";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.e2fsprogs
    ];
    text = builtins.readFile ./rktpb-image.sh;
  };
  clear = pkgs.writeShellApplication {
    name = "rktpb-clear";
    runtimeInputs = [ pkgs.findutils ];
    text = builtins.readFile ./rktpb-clear.sh;
  };
in
{
  users.groups.rktpb = { };
  users.users.rktpb = {
    isSystemUser = true;
    group = "rktpb";
  };

  # A bounded filesystem avoids enabling qgroups on the shared Btrfs filesystem.
  boot.kernelModules = [ "loop" ];
  systemd.services.rktpb-image = {
    description = "Prepare the bounded paste filesystem";
    unitConfig.RequiresMountsFor = "/persist";
    environment.RKTPB_DISK_BYTES = "10000000000";
    preStart = "${pkgs.coreutils}/bin/install -d -m 0700 ${disk}";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${prepare}/bin/rktpb-image ${image} $RKTPB_DISK_BYTES";
    };
  };
  systemd.mounts = [
    {
      what = image;
      where = mount;
      type = "ext4";
      options = "loop,nofail,nodev,nosuid,noexec";
      requires = [ "rktpb-image.service" ];
      after = [ "rktpb-image.service" ];
    }
  ];
  systemd.services.rktpb = {
    description = "Rocket Powered Pastebin";
    wantedBy = [ "multi-user.target" ];
    unitConfig.RequiresMountsFor = mount;
    environment = {
      PASTE_ADDRESS = "127.0.0.1";
      PASTE_PORT = "8017";
      PASTE_SERVER_URL = "https://${domain}";
      PASTE_PASTE_LIMIT = "50 MB";
      PASTE_UPLOAD_DIR = uploads;
      PASTE_ID_LENGTH = "12";
      PASTE_LOG_LEVEL = "critical";
    };
    serviceConfig = {
      User = "rktpb";
      Group = "rktpb";
      StateDirectory = "rktpb/uploads";
      StateDirectoryMode = "0700";
      WorkingDirectory = "${package}/share/rktpb";
      ExecStart = "${package}/bin/rktpb";
      Restart = "on-failure";
      RestartSec = "3s";
      UMask = "0077";
      ProtectSystem = "strict";
      ProtectHome = true;
      NoNewPrivileges = true;
      PrivateTmp = true;
    };
  };
  systemd.services.rktpb-clear = {
    description = "Clear published pastes at midnight UTC";
    unitConfig.RequiresMountsFor = mount;
    serviceConfig = {
      Type = "oneshot";
      User = "rktpb";
      Group = "rktpb";
      StateDirectory = "rktpb/uploads";
      StateDirectoryMode = "0700";
      ExecStart = "${clear}/bin/rktpb-clear ${uploads}";
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = true;
    };
  };
  systemd.timers.rktpb-clear = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 00:00:00 UTC";
      AccuracySec = "1s";
      Persistent = true;
    };
  };
  services.caddy.virtualHosts.${domain}.extraConfig = ''
    tls {
      issuer acme {
        disable_tlsalpn_challenge
      }
    }
    header Cache-Control "no-store"
    @editor path /web /web/
    @other not path /web /web/
    header @editor Content-Security-Policy "default-src 'none'; img-src 'self'; script-src 'self'; style-src 'self'; form-action 'self'; base-uri 'none'; frame-ancestors 'none'"
    header @other Content-Security-Policy "script-src https://${domain}/copy.js; media-src 'self'; default-src 'none'; style-src 'self' 'unsafe-inline'; img-src 'self' https:; form-action 'self'; base-uri 'none'; frame-ancestors 'none'"
    reverse_proxy 127.0.0.1:8017
  '';
}
