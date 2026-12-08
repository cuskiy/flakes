{ lib, pkgs, ... }:
let
  # Same relative path in the repository and in ~/.config.
  xdgConfigFile = file: [
    "d %h/.config/${builtins.dirOf file} 0700 - - -"
    "L+ %h/.config/${file} - - - - ${./. + "/${file}"}"
  ];

  tide = "${pkgs.fishPlugins.tide}/share/fish/vendor_functions.d/tide/configure";
  tideConfig = pkgs.runCommand "tide.fish" { } ''
    {
      echo 'status is-interactive; or return 0'
      sed 's/^/set -U /' ${tide}/icons.fish ${tide}/configs/{lean,lean_16color}.fish
      echo 'set -U tide_prompt_add_newline_before false'
    } > "$out"
    ${lib.getExe pkgs.fish} --no-config --no-execute "$out"
  '';

  direnvrc = pkgs.writeText "direnvrc" ''
    source ${pkgs.nix-direnv}/share/nix-direnv/direnvrc
  '';

  gpgAgentConfig = pkgs.writeText "gpg-agent.conf" ''
    pinentry-program ${pkgs.pinentry-qt}/bin/pinentry-qt
  '';
in
{
  environment.etc = {
    "firefox/policies/policies.json".source = ./firefox/policies.json;
    "sway/config.d/nixos.conf".source = ./sway/config.d/nixos.conf;
    # Wallpaper: "夏至に溶ける空" by Rune Xiao
    # Source: https://www.pixiv.net/artworks/146300006
    # Copyright © Rune Xiao. All rights reserved.
    "wallpaper.png".source = ./wallpaper.png;
  };

  systemd.user.tmpfiles.rules =
    lib.concatMap xdgConfigFile [
      "fish/config.fish"
      "foot/foot.ini"
      "fuzzel/fuzzel.ini"
      "git/config"
      "gtk-3.0/settings.ini"
      "gtk-4.0/settings.ini"
      "mako/config"
      "ncmpcpp/config"
      "sway/config"
      "swaylock/config"
    ]
    ++ [
      "L+ %h/.tmux.conf - - - - ${./tmux/tmux.conf}"
      "L+ %h/Music/midi.sh 0755 - - - ${pkgs.midi}/bin/midi"
      "d %h/.local/share/ncmpcpp 0700 - - -"

      "d %h/.config/fish/conf.d 0700 - - -"
      "L+ %h/.config/fish/conf.d/tide.fish - - - - ${tideConfig}"
      "d %h/.config/direnv 0700 - - -"
      "L+ %h/.config/direnv/direnvrc - - - - ${direnvrc}"
      "d %h/.gnupg 0700 - - -"
      "L+ %h/.gnupg/gpg-agent.conf - - - - ${gpgAgentConfig}"

      "d %h/Downloads/firefox 0700 - - -"
      "d %h/.config/mozilla 0700 - - -"
      "d %h/.config/mozilla/firefox 0700 - - -"
      "d %h/.config/mozilla/firefox/tablet.default 0700 - - -"
      "L+ %h/.config/mozilla/firefox/profiles.ini - - - - ${./firefox/profiles.ini}"
      "L+ %h/.config/mozilla/firefox/tablet.default/user.js - - - - ${./firefox/user.js}"
    ];
}
