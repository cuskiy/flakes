{
  networking = {
    hostName = "nca";
    useDHCP = false;
    useNetworkd = true;

    firewall.enable = false;
    nftables = {
      enable = true;
      tables.nca = {
        family = "inet";
        content = ''
          # Source: https://www.cloudflare.com/ips/ (IPv4 and IPv6).
          set cloudflare4 {
            type ipv4_addr; flags interval;
            elements = {
              173.245.48.0/20, 103.21.244.0/22, 103.22.200.0/22, 103.31.4.0/22,
              141.101.64.0/18, 108.162.192.0/18, 190.93.240.0/20, 188.114.96.0/20,
              197.234.240.0/22, 198.41.128.0/17, 162.158.0.0/15, 104.16.0.0/13,
              104.24.0.0/14, 172.64.0.0/13, 131.0.72.0/22
            }
          }
          set cloudflare6 {
            type ipv6_addr; flags interval;
            elements = {
              2400:cb00::/32, 2606:4700::/32, 2803:f800::/32, 2405:b500::/32,
              2405:8100::/32, 2a06:98c0::/29, 2c0f:f248::/32
            }
          }
          chain input {
            type filter hook input priority filter; policy drop;
            iifname "lo" accept
            ct state established,related accept
            ct state invalid drop

            icmp type { destination-unreachable, time-exceeded, parameter-problem, echo-request } accept
            icmpv6 type { destination-unreachable, packet-too-big, time-exceeded, parameter-problem, echo-request } accept
            ip6 hoplimit 255 icmpv6 type { nd-neighbor-solicit, nd-neighbor-advert } accept

            tcp dport 22 accept
            ip saddr @cloudflare4 tcp dport { 80, 443 } accept
            ip6 saddr @cloudflare6 tcp dport { 80, 443 } accept
          }
          chain forward {
            type filter hook forward priority filter; policy drop;
          }
        '';
      };
    };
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
