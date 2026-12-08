{ pkgs, self, ... }:
{
  environment.systemPackages = [ pkgs.nil ];
  users.users.cuskiy.packages = [ self.packages.${pkgs.stdenv.hostPlatform.system}.pi-sandboxed ];
  # users.users.cuskiy.packages = [ pkgs.pi-coding-agent ];

}
