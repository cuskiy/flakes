let
  # Use HTTP-01 so issuance works with Cloudflare terminating public TLS.
  tls = ''
    tls {
      issuer acme {
        disable_tlsalpn_challenge
      }
    }
  '';
in
{
  networking.firewall.allowedTCPPorts = [
    80
    443
  ];

  services.caddy = {
    enable = true;
    virtualHosts."ity.moe".extraConfig = ''
      ${tls}
      handle /.well-known/matrix/client {
        header Content-Type application/json
        header Access-Control-Allow-Origin *
        respond `{"m.homeserver":{"base_url":"https://matrix.ity.moe"}}` 200
      }
      handle /.well-known/matrix/server {
        header Content-Type application/json
        respond `{"m.server":"matrix.ity.moe:443"}` 200
      }
      handle {
        ${
          if builtins.pathExists ./site/index.html then
            ''
              root * ${./site}
              file_server
            ''
          else
            ''
              respond "Site not yet deployed" 503
            ''
        }
      }
    '';
    virtualHosts."auth.ity.moe".extraConfig = ''
      ${tls}
      reverse_proxy 127.0.0.1:5556
    '';
    virtualHosts."matrix.ity.moe".extraConfig = ''
      ${tls}
      @matrix path /_matrix/* /_continuwuity/* /.well-known/openid-configuration
      handle @matrix {
        reverse_proxy 127.0.0.1:6167
      }
      respond 404
    '';
  };

  preservation.preserveAt."/persist".directories = [
    {
      directory = "/var/lib/caddy";
      user = "caddy";
      group = "caddy";
      mode = "0700";
    }
  ];
  systemd.services.caddy.unitConfig.RequiresMountsFor = "/var/lib/caddy";
}
