{ lib, pkgs, ... }:
let
  vimServers = with pkgs; [
    nil
    bash-language-server
    pyright
    rust-analyzer
    gopls
    clang-tools
    typescript-language-server
    vscode-langservers-extracted
    yaml-language-server
    taplo
    marksman
    lua-language-server
    vim-language-server
  ];
  # This nixpkgs revision only wires up GTK 2 and 3 in vim-full.
  gtkVim = (pkgs.vim-full.override {
    guiSupport = "gtk4";
    multibyteSupport = true;
    nlsSupport = true;
  }).overrideAttrs (old: {
    configureFlags = old.configureFlags ++ [ "--enable-gui=gtk4" ];
    nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.wrapGAppsHook4 ];
    buildInputs = old.buildInputs ++ [ pkgs.gtk4 ];
    # Wrap the shared editor binary, not auxiliary tools such as xxd.
    dontWrapGApps = true;
    preFixup = (old.preFixup or "") + ''
      wrapGApp "$out/bin/vim" --suffix PATH : "${lib.makeBinPath vimServers}"
    '';
  });
  configuredVim = gtkVim.customize {
    vimrcConfig = {
      packages.vim.start = [
        pkgs.vimPlugins.vim-lsp
        pkgs.vimPlugins.asyncomplete-vim
        pkgs.vimPlugins.asyncomplete-lsp-vim
      ];
      customRC = builtins.readFile ../resources/vim/vimrc;
    };
  };
in
{
  nixpkgs.config.allowUnfreePredicate = pkg: lib.getName pkg == "unrar";

  xdg.mime.defaultApplications."audio/flac" = "io.bassi.Amberol.desktop";

  users.users.cuskiy.packages = [
    pkgs.inkscape
    pkgs.unrar
    pkgs.adw-gtk3
    pkgs.adwaita-icon-theme
    pkgs.amberol
    pkgs.bibata-cursors
    pkgs.brightnessctl
    pkgs.cliphist
    pkgs.cliphist-fuzzel
    pkgs.direnv
    pkgs.firefox
    pkgs.fish
    pkgs.fishPlugins.tide
    pkgs.foot
    pkgs.fractal
    pkgs.fuzzel
    pkgs.git
    pkgs.gnupg
    pkgs.grim
    pkgs.just
    pkgs.keepassxc
    pkgs.keepassxc-fuzzel
    pkgs.libnotify
    pkgs.librsvg
    pkgs.mako
    pkgs.mpc
    pkgs.mpd-mpris
    pkgs.ncmpcpp
    pkgs.nh
    pkgs.nix-direnv
    pkgs.openssh
    pkgs.papirus-icon-theme
    pkgs.pinentry-qt
    pkgs.playerctl
    pkgs.rsync
    pkgs.screenshot-helper
    pkgs.slurp
    pkgs.sway
    pkgs.swaybg
    pkgs.swaybar-refresh
    pkgs.swaybar-status
    pkgs.swayidle
    pkgs.swaylock
    pkgs.tmux
    pkgs.wl-clipboard
    configuredVim
  ];
}
