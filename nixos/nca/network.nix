{
  networking = {
    hostName = "nca";
    useDHCP = false;
    useNetworkd = true;
  };

  services.resolved.enable = true;

  systemd.network.networks."10-uplink" = {
    matchConfig.MACAddress = "aa:23:94:e7:a4:4d";
    networkConfig = {
      DHCP = "no";
      IPv6AcceptRA = false;
    };
    address = [
      "152.53.119.125/22"
      "2a0a:4cc0:c0:3602:a823:94ff:fee7:a44d/64"
    ];
    routes = [
      {
        Gateway = "152.53.116.1";
        GatewayOnLink = true;
      }
      {
        Gateway = "fe80::1";
        GatewayOnLink = true;
      }
    ];
  };
}
