{
  description = "flakes: cuskiy's multi-host NixOS configurations";

  inputs = {
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs-small";
    };

    apple-silicon-support = {
      url = "github:nix-community/nixos-apple-silicon";
      inputs.nixpkgs.follows = "nixpkgs-mac";
    };

    apple-silicon-support-kernel = {
      url = "github:nix-community/nixos-apple-silicon";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    nixpkgs-small.url = "https://channels.nixos.org/nixos-unstable-small/nixexprs.tar.zst";
    nixpkgs-mac.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    nixpak = {
      url = "github:nixpak/nixpak";
      inputs.nixpkgs.follows = "nixpkgs-small";
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs/v1.0.0";
      inputs.nixpkgs.follows = "nixpkgs-small";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs-small";
    };

    pi.url = "github:earendil-works/pi";
    pi.inputs.nixpkgs.follows = "nixpkgs-mac";

    preservation.url = "github:nix-community/preservation";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs-small";
    };
  };

  outputs =
    {
      self,
      nixpkgs-mac,
      nixpkgs-small,
      nixpkgs-unstable,
      nixpak,
      treefmt-nix,
      ...
    }@inputs:
    let
      inherit (nixpkgs-small.lib) fileset;
      mkHost =
        source: host:
        source.lib.nixosSystem {
          specialArgs = {
            inherit self;
            inputs = inputs // {
              nixpkgs = source;
            };
          };
          modules = [ host ];
        };
      lintSources = fileset.toSource {
        root = ./.;
        fileset = fileset.fileFilter (f: f.hasExt "nix") ./.;
      };

      # Match the syntax node, not mentions in comments or strings.
      checkNoWith =
        pkgs:
        let
          rule = ''
            id: no-with
            language: Nix
            rule: { kind: with_expression }
            severity: error
            message: Use explicit attribute references instead of a with expression.
          '';
        in
        "${pkgs.ast-grep}/bin/ast-grep scan --inline-rules ${nixpkgs-small.lib.escapeShellArg rule}";

      systems = [
        "aarch64-linux"
        "x86_64-linux"
      ];
      eachSystem = f: nixpkgs-small.lib.genAttrs systems (system: f nixpkgs-small.legacyPackages.${system});
    in
    {
      nixosConfigurations = {
        mac = mkHost nixpkgs-mac ./nixos/mac;
        nca = mkHost nixpkgs-small ./nixos/nca;
        image-minimal = mkHost nixpkgs-small ./nixos/image-minimal;
      };

      deploy.nodes.nca = {
        hostname = "nca";
        sshUser = "root";
        remoteBuild = true;
        profiles.system = {
          user = "root";
          path = inputs.deploy-rs.lib.aarch64-linux.activate.nixos self.nixosConfigurations.nca;
        };
      };

      overlays.default = import ./overlay.nix;

      packages = eachSystem (pkgs: {
        rktpb = pkgs.callPackage ./fn/rktpb/package.nix { };
        pi-sandboxed = import ./fn/pi/nixpak.nix {
          inherit pkgs;
          piPackage = inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.pi;
          mkNixPak = nixpak.lib.nixpak {
            inherit (pkgs) lib;
            inherit pkgs;
          };
        };
      } // pkgs.lib.optionalAttrs (pkgs.stdenv.hostPlatform.system == "aarch64-linux") {
        linux-asahi = import ./fn/asahi-kernel {
          nixpkgs = nixpkgs-unstable;
          overlay = inputs.apple-silicon-support-kernel.overlays.default;
        };
      });

      formatter = eachSystem (pkgs: (treefmt-nix.lib.evalModule pkgs ./treefmt.nix).config.build.wrapper);

      checks = eachSystem (pkgs: {
        paste-storage = import ./nixos/nca/services/tests/paste.nix { inherit pkgs; };
        nix-lint =
          pkgs.runCommand "flakes-nix-lint"
            {
              nativeBuildInputs = [
                pkgs.deadnix
                pkgs.nixfmt
                pkgs.statix
              ];
            }
            ''
              cd ${lintSources}
              find . -type f -name '*.nix' -exec nixfmt --check {} +
              deadnix --hidden --fail .
              statix check .
              find . -type f -name '*.nix' -exec ${checkNoWith pkgs} {} +
              touch "$out"
            '';
      });

      devShells = eachSystem (pkgs: {
        rktpb = pkgs.mkShell {
          packages = [
            pkgs.cargo
            pkgs.clippy
            pkgs.rustc
            pkgs.rustfmt
          ];
        };
        default = pkgs.mkShell {
          packages = [
            pkgs.age
            pkgs.deadnix
            pkgs.direnv
            pkgs.git
            pkgs.just
            pkgs.nh
            pkgs.nil
            pkgs.nix-direnv
            pkgs.nix-output-monitor
            pkgs.nixfmt
            pkgs.shellcheck
            pkgs.shfmt
            pkgs.sops
            pkgs.ssh-to-age
            pkgs.statix
          ];
        };
      });

      apps = eachSystem (pkgs: {
        lint = {
          type = "app";
          meta.description = "Report or fix dead code and anti-patterns in Nix sources";
          program = "${
            pkgs.writeShellApplication {
              name = "lint";
              runtimeInputs = [
                pkgs.deadnix
                pkgs.git
                pkgs.statix
              ];
              text = ''
                case "''${1:---check}" in
                  --check) dead=--fail; mode=check ;;
                  --fix) dead=--edit; mode=fix ;;
                  *) echo 'usage: lint [--check|--fix]' >&2; exit 2 ;;
                esac
                root=$(git rev-parse --show-toplevel)
                cd "$root"
                git ls-files -z -- '*.nix' | while IFS= read -r -d "" file; do
                  [[ -f $file && ! -L $file ]] || continue
                  deadnix "$dead" "./$file"
                  statix "$mode" "./$file"
                  ${checkNoWith pkgs} "./$file"
                done
              '';
            }
          }/bin/lint";
        };
      });
    };
}
