{ pkgs, ... }:
let
  state = "/var/lib/stagit";
  publish = pkgs.writeShellApplication {
    name = "stagit-publish";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.findutils
      pkgs.git
      pkgs.stagit
    ];
    text = builtins.readFile ./stagit-publish.sh;
  };
in
{
  users.groups.stagit = { };
  users.users.stagit = {
    isSystemUser = true;
    group = "stagit";
  };
  preservation.preserveAt."/persist".directories = [
    {
      directory = state;
      user = "stagit";
      group = "stagit";
      mode = "0755";
    }
  ];
  systemd.services.stagit = {
    description = "Publish a read-only HTML view of cuskiy/flakes";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    unitConfig.RequiresMountsFor = state;
    environment = {
      GIT_TERMINAL_PROMPT = "0";
      GIT_CONFIG_NOSYSTEM = "1";
      GIT_CONFIG_GLOBAL = "/dev/null";
    };
    serviceConfig = {
      Type = "oneshot";
      User = "stagit";
      Group = "stagit";
      StateDirectory = "stagit";
      ExecStart = "${publish}/bin/stagit-publish ${state} https://github.com/cuskiy/flakes.git ${pkgs.stagit}/share/doc/stagit";
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
      UMask = "0022";
    };
  };
  systemd.timers.stagit = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "1min";
      OnUnitInactiveSec = "15min";
    };
  };
  services.caddy.virtualHosts."git.ity.moe".extraConfig = ''
    tls {
      issuer acme {
        disable_tlsalpn_challenge
      }
    }
    root * ${state}/current
    file_server
  '';
}
