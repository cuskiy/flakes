{ pkgs }:
pkgs.testers.runNixOSTest {
  name = "nca-paste-storage";
  requiredFeatures.kvm = false;
  nodes.machine = {
    imports = [ ../rktpb.nix ];
    virtualisation.qemu.package = pkgs.lib.mkForce pkgs.qemu;
    virtualisation.memorySize = 768;
    environment.systemPackages = [ pkgs.curl ];
    # This is the disposable guest's virtual disk, not a host mount.
    systemd.services.rktpb.environment.PASTE_PASTE_LIMIT = pkgs.lib.mkForce "384 KiB";
    systemd.services.rktpb-image.environment.RKTPB_DISK_BYTES = pkgs.lib.mkForce "33554432";
  };
  testScript = ''
    machine.start()
    machine.wait_for_unit("rktpb.service")
    machine.wait_for_open_port(8017)
    machine.succeed("test $(findmnt -nro FSTYPE -T /var/lib/rktpb/uploads) = ext4")
    machine.succeed("test $(stat -c %s /persist/var/lib/rktpb-disk/pastes.ext4) = 33554432")
    url = 'http://127.0.0.1:8017'
    machine.succeed(f"head -c 393217 /dev/zero >/tmp/oversize; test $(curl -sS -o /tmp/link -w '%{{http_code}}' --data-binary @/tmp/oversize {url}/) = 206")
    clipped = machine.succeed("cat /tmp/link").split('/')[-1]
    machine.succeed(f"test $(curl -fsS {url}/{clipped} | wc -c) = 393216; curl -fsS -X DELETE {url}/{clipped}")
    # The per-file limit excludes multipart headers. No partial attachment is published.
    machine.succeed(f"test $(curl -sS -o /dev/null -w '%{{http_code}}' -F attachment=@/tmp/oversize {url}/web) = 413; test -z \"$(ls -A /var/lib/rktpb/uploads)\"")
    machine.succeed(f"truncate -s 393216 /tmp/oversize; curl -fsS -F 'attachment=@/tmp/oversize;filename=sample.bin' {url}/web >/dev/null")
    file_id = machine.succeed("ls -A /var/lib/rktpb/uploads").strip()
    machine.succeed(f"curl -fsS {url}/file/{file_id}/sample.bin | cmp /tmp/oversize -; curl -fsS -X DELETE {url}/file/{file_id}/sample.bin")
    paste = machine.succeed(f"curl -fsS --data hello {url}/").split('/')[-1]
    machine.succeed(f"test $(curl -fsS {url}/{paste}) = hello")
    machine.succeed("touch /var/lib/rktpb/outside; dd if=/dev/zero of=/var/lib/rktpb/filler bs=64K conv=fsync || true; test $(df --output=avail /var/lib/rktpb | tail -1) -lt 64")
    machine.succeed(f"head -c 262144 /dev/zero >/tmp/upload; code=$(curl -sS -o /dev/null -w '%{{http_code}}' --data-binary @/tmp/upload {url}/); test $code -ge 400")
    machine.succeed(f"test $(ls -A /var/lib/rktpb/uploads) = {paste}; test $(curl -fsS {url}/{paste}) = hello; systemctl is-active rktpb")
    machine.succeed("rm /var/lib/rktpb/filler")
    machine.succeed(f"curl -fsS --data another {url}/; systemctl start rktpb-clear; test -z \"$(ls -A /var/lib/rktpb/uploads)\"; test -f /var/lib/rktpb/outside")
    machine.succeed("test $(systemctl show -p NRestarts --value rktpb) = 0; systemctl is-active rktpb-clear.timer")
  '';
}
