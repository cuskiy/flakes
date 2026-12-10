{ lib, pkgs, ... }:
let
  configuredVim = pkgs.vim.customize {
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
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "unrar" "harmonyos-sans-chinese" ];

  users.users.cuskiy.packages = [
    pkgs.inkscape
    pkgs.unrar
    pkgs.adw-gtk3
    pkgs.adwaita-icon-theme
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
