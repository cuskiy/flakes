final: prev:
(prev.lib.packagesFromDirectoryRecursive {
  inherit (final) callPackage;
  directory = ./pkgs;
})
// {
  sway = prev.sway.override {
    withGtkWrapper = true;
    enableXWayland = false;
    isNixOS = true;
  };

  sing-box = prev.sing-box.overrideAttrs (old: {
    env = (old.env or { }) // {
      CGO_LDFLAGS_ALLOW = "-l:libcronet\\.a";
    };
  });
}
