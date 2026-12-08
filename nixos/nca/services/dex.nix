{ config, lib, ... }:
let
  secret = {
    sopsFile = ../../../secrets/secrets.yaml;
    restartUnits = [ "dex.service" ];
  };
in
{
  sops.secrets = {
    github_oauth_client_id = secret;
    github_oauth_client_secret = secret;
    dex_matrix_client_secret = secret // {
      key = "matrix_oidc_client_secret";
    };
  };
  sops.templates."dex.env".content = ''
    GITHUB_CLIENT_ID=${config.sops.placeholder.github_oauth_client_id}
    GITHUB_CLIENT_SECRET=${config.sops.placeholder.github_oauth_client_secret}
    MATRIX_CLIENT_SECRET=${config.sops.placeholder.dex_matrix_client_secret}
  '';

  services.dex = {
    enable = true;
    environmentFile = config.sops.templates."dex.env".path;
    settings = {
      issuer = "https://auth.ity.moe";
      web.http = "127.0.0.1:5556";
      storage = {
        type = "sqlite3";
        config.file = "/var/lib/dex/dex.db";
      };
      enablePasswordDB = false;
      connectors = [
        {
          type = "github";
          id = "github";
          name = "GitHub";
          config = {
            clientID = "$GITHUB_CLIENT_ID";
            clientSecret = "$GITHUB_CLIENT_SECRET";
            redirectURI = "https://auth.ity.moe/callback";
          };
        }
      ];
      staticClients = [
        {
          id = "continuwuity";
          name = "ity.moe Matrix";
          secretEnv = "MATRIX_CLIENT_SECRET";
          redirectURIs = [ "https://matrix.ity.moe/_continuwuity/oidc/complete" ];
        }
      ];
    };
  };

  users.groups.dex = { };
  users.users.dex = {
    isSystemUser = true;
    group = "dex";
  };
  preservation.preserveAt."/persist".directories = [
    {
      directory = "/var/lib/dex";
      user = "dex";
      group = "dex";
      mode = "0700";
    }
  ];
  systemd.services.dex = {
    unitConfig.RequiresMountsFor = "/var/lib/dex";
    serviceConfig = {
      DynamicUser = lib.mkForce false;
      User = "dex";
      Group = "dex";
      StateDirectory = "dex";
      StateDirectoryMode = "0700";
    };
  };
}
