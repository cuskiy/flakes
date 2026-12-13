{ pkgs, inputs }:
let
  inherit (pkgs) lib;
  piPackage = inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.pi;
  mkNixPak = inputs.nixpak.lib.nixpak { inherit lib pkgs; };
  caBundle = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
  pi = import ./. { inherit pkgs piPackage; };
  tools = [
    pi.chrome-cdp
    pi.modern-web-guidance
    pkgs.bashInteractive
    pkgs.cargo
    pkgs.coreutils
    pkgs.diffutils
    pkgs.direnv
    pkgs.fd
    pkgs.findutils
    pkgs.git
    pkgs.gnugrep
    pkgs.gnused
    pkgs.go
    pkgs.gopls
    pkgs.nil
    pkgs.nix
    pkgs.nodejs
    pkgs.openspec
    piPackage
    pkgs.procps
    pkgs.pyright
    pkgs.python3
    pkgs.ripgrep
    pkgs.rust-analyzer
    pkgs.rustc
    pkgs.typescript-language-server
    pkgs.zig
    pkgs.zls
  ];
  sandbox = mkNixPak {
    config = { sloth, ... }: {
      app = {
        package = piPackage;
        binPath = "bin/pi";
      };
      dbus.enable = false;
      bubblewrap = {
        bind.rw = [
          (sloth.env "PWD")
        ]
        ++ map (dir: sloth.mkdir (sloth.concat' sloth.homeDir "/${dir}")) [
          ".cache"
          ".pi/cache"
          ".pi/share"
          ".pi/agent/memory"
          ".pi/agent/missions"
          ".pi/agent/sessions"
        ]
        ++ map (file: sloth.concat' sloth.homeDir "/.pi/agent/${file}") [
          "auth.json"
          "mcp-auth.json"
          "models-store.json"
        ];
        bind.ro = [
          (sloth.mkdir (sloth.concat' sloth.homeDir "/.local/share/direnv"))
          "/etc"
          "/run"
          "/nix/var/nix/daemon-socket"
          "/sys/devices/system/cpu"
          [
            "${pkgs.bashInteractive}/bin/bash"
            "/bin/bash"
          ]
          [
            "${pkgs.bashInteractive}/bin/bash"
            "/bin/sh"
          ]
          [
            "${pkgs.coreutils}/bin/env"
            "/usr/bin/env"
          ]
        ]
        ++ lib.mapAttrsToList (path: source: [
          "${source}"
          (sloth.concat' sloth.homeDir "/${path}")
        ]) pi.configFiles;
        bindEntireStore = true;
        tmpfs = [
          (sloth.concat' sloth.runtimeDir "/.flatpak")
          "/tmp"
          "/var/tmp"
        ];
        clearEnv = false;
        env = {
          CDP_RUNTIME_DIR = "/tmp/cdp";
          OPENSPEC_TELEMETRY = "0";
          HOME = sloth.homeDir;
          LANG = "C.UTF-8";
          MAGIC_CONTEXT_STORAGE_DIR = sloth.concat' sloth.homeDir "/.pi/share/magic-context";
          NIX_REMOTE = "daemon";
          NODE_EXTRA_CA_CERTS = caBundle;
          PATH = sloth.concat' (sloth.env "PATH") ":${lib.makeBinPath tools}:/run/current-system/sw/bin";
          SHELL = "/bin/bash";
          SSL_CERT_FILE = caBundle;
          XDG_CACHE_HOME = sloth.concat' sloth.homeDir "/.cache";
        };
        network = true;
        newSession = true;
        dieWithParent = true;
      };
    };
  };
in
sandbox.config.script
