{
  lib,
  srcOnly,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "0.35.6";
in
srcOnly {
  stdenv = stdenvNoCC;
  pname = "pi-goal-x";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/pi-goal-x/-/pi-goal-x-${version}.tgz";
    hash = "sha512-Aoxc600vgzi2Xuq36TWyoBc5gWgW72zUKsdySXMDb312+TM7Tfh9eqVZ/hT3P5Ar51Ee6I9oMQx9GTj4JGjg7A==";
  };

  # Audits can run Bash. Keep them opt-in without locking the user's settings.
  postPatch = ''
    substituteInPlace extensions/settings/resolve.ts \
      --replace-fail 'disabled: top("disabled", false)' 'disabled: top("disabled", true)'
  '';

  meta = {
    description = "User-confirmed goals and plans for Pi";
    homepage = "https://github.com/tmonk/pi-goal-x";
    license = lib.licenses.mit;
  };
}
