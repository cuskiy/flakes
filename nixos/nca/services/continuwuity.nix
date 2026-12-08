{ config, lib, ... }:
{
  sops.secrets.matrix_oidc_client_secret = {
    sopsFile = ../../../secrets/secrets.yaml;
    owner = "continuwuity";
    mode = "0400";
    restartUnits = [ "continuwuity.service" ];
  };

  services.matrix-continuwuity = {
    enable = true;
    settings.global = {
      server_name = "ity.moe";
      address = [ "127.0.0.1" ];
      allow_registration = true;
      allow_announcements_check = false;
      admin_room_notices = false;
      new_user_displayname_suffix = "";
      well_known.client = "https://matrix.ity.moe";
      oauth = {
        compatibility_mode = "exclusive";
        oidc = {
          discovery_url = "https://auth.ity.moe";
          client_id = "continuwuity";
          client_secret_file = config.sops.secrets.matrix_oidc_client_secret.path;
          provider_name = "GitHub";
        };
      };
    };
  };

  preservation.preserveAt."/persist".directories = [
    {
      directory = "/var/lib/continuwuity";
      user = "continuwuity";
      group = "continuwuity";
      mode = "0700";
    }
  ];

  systemd.services.continuwuity = {
    unitConfig.RequiresMountsFor = [ "/var/lib/continuwuity" ];
    # Use the module's declared system account and the persistent StateDirectory directly.
    serviceConfig.DynamicUser = lib.mkForce false;
  };
}
