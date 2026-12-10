{ pkgs, ... }:
let
  uiFont = "Google Sans Flex Rounded";
  uiFallbacks = [
    "Google Sans"
    "Adwaita Sans"
    "Noto Sans"
    "Noto Sans CJK SC"
  ];
in
{
  fonts = {
    packages = [
      pkgs.google-sans-flex-rounded
      pkgs.google-sans
      pkgs.googlesans-code
      pkgs.adwaita-fonts
      pkgs.noto-fonts
      pkgs.noto-fonts-cjk-sans
      pkgs.noto-fonts-cjk-serif
      pkgs.noto-fonts-color-emoji
      pkgs.jetbrains-mono
      pkgs.nerd-fonts.jetbrains-mono
    ];
    fontconfig = {
      enable = true;
      aliases.${uiFont} = {
        binding = "same";
        accept = uiFallbacks;
      };
      defaultFonts = {
        sansSerif = [ uiFont ] ++ uiFallbacks;
        serif = [
          "Noto Serif"
          "Noto Serif CJK SC"
        ];
        monospace = [
          "Google Sans Code"
          "JetBrainsMono Nerd Font"
          "JetBrains Mono"
          "Noto Sans Mono CJK SC"
        ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };
}
