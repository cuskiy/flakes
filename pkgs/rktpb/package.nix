{ lib, rustPlatform }:
rustPlatform.buildRustPackage {
  pname = "rktpb";
  version = "1.0.1";
  src = lib.cleanSource ./.;
  cargoLock.lockFile = ./Cargo.lock;
  postInstall = ''
    mkdir -p $out/share/rktpb
    cp -r static templates $out/share/rktpb/
  '';
  meta = {
    description = "Rocket Powered Pastebin for ity.moe";
    license = lib.licenses.agpl3Only;
    mainProgram = "rktpb";
  };
}
