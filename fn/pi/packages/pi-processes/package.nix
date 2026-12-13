{
  lib,
  srcOnly,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "0.14.0";
  aliou =
    name: ver: hash:
    fetchurl {
      url = "https://registry.npmjs.org/@aliou/${name}/-/${name}-${ver}.tgz";
      inherit hash;
    };

  # Runtime dependencies from the upstream pnpm lock. Settings still uses UI 0.5.
  settings = aliou "pi-utils-settings" "0.24.0" "sha512-XIrqu3YhCdfpz3O7grfsTPzSOkxA36tYbblLthvqeUBfBZhNknm+jTrwB7M8giJzlwo8FeNYCqmtRZpPqULdFA==";
  settingsUi = aliou "pi-utils-ui" "0.5.0" "sha512-3yM9HicP8iY5cwW9dDNRDPIlpFaXfE7PZQ/ZAN3wWxK5W01GDFCwpg/+Y8gATHS/hwHHOBNlgbgcjvER7c0WTA==";
  ui = aliou "pi-utils-ui" "0.6.0" "sha512-vIntLJiiz3at40VMJqA4JOcRZMEQt6TWf2UdFI5RnHXo0QTwkDSyV95+OeJUAMKqpCxu7mQQKJOTFS8v062vKQ==";
  sh = aliou "sh" "0.4.0" "sha512-T2KscpuYq6MrcYqAO1cIJjXYrB5WTBgZdrazqQxfuDe2CxPP1x9htMEzUkPPpbw3WdkgSNitoTa+sl95rz7CpA==";
in
srcOnly {
  stdenv = stdenvNoCC;
  pname = "pi-processes";
  inherit version;
  src = aliou "pi-processes" version "sha512-c3264zpWAiyrXwKd7hWgWSshKd32c4JM7+F086s/R7qmkbn/jxk0BMBwOBtoTZXAPehR6Dl/5BRcZlg6HCVyKg==";

  postPatch = ''
    unpackDep() {
      mkdir -p "$1"
      tar -xzf "$2" -C "$1" --strip-components=1
    }
    unpackDep node_modules/@aliou/pi-utils-settings ${settings}
    unpackDep node_modules/@aliou/pi-utils-settings/node_modules/@aliou/pi-utils-ui ${settingsUi}
    unpackDep node_modules/@aliou/pi-utils-ui ${ui}
    unpackDep node_modules/@aliou/sh ${sh}
  '';

  meta = {
    description = "Manage background processes in Pi";
    homepage = "https://github.com/aliou/pi-processes";
    license = lib.licenses.mit;
  };
}
