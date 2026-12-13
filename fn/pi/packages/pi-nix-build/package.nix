{
  lib,
  srcOnly,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "0.2.5";
in
srcOnly {
  stdenv = stdenvNoCC;
  pname = "pi-nix-build";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/pi-nix-build/-/pi-nix-build-${version}.tgz";
    hash = "sha512-TwjnD8FQ7msr8A/6XypoGtjcbigWmKx7l+1AHmYF8WZJE0xKGB/utPKNpJ4f5QoX7R+Z0jiz/Z0Nkj2UZigYCQ==";
  };

  meta = {
    description = "Run Nix builds with live progress in Pi";
    homepage = "https://github.com/Moraxyc/pi-nix-build";
    license = lib.licenses.mit;
  };
}
