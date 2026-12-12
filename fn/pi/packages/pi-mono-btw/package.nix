{
  srcOnly,
  stdenvNoCC,
  fetchFromGitHub,
}:
let
  version = "1.7.4";
in
srcOnly {
  stdenv = stdenvNoCC;
  pname = "pi-mono-btw";
  inherit version;

  src = fetchFromGitHub {
    name = "source";
    owner = "emanuelcasco";
    repo = "pi-mono-extensions";
    tag = "pi-mono-btw@${version}";
    hash = "sha256-FJoqYfxe52sH9uKKMFJjS+u0CIAyJZaiDOzqANuRxE0=";
  };

  sourceRoot = "source/extensions/btw";
  patches = [ ./remove-build-shortcut.patch ];
  patchFlags = [ "-p3" ];

  meta = {
    description = "Ask side questions while Pi keeps working";
    homepage = "https://github.com/emanuelcasco/pi-mono-extensions";
  };
}
