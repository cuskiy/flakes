{ lib, pkgs, ... }:
{
  programs.gdk-pixbuf.modulePackages = [ pkgs.librsvg ];

  programs.dconf = {
    enable = true;
    profiles.user.databases = [
      {
        settings."org/gnome/desktop/interface" = {
          gtk-theme = "adw-gtk3-dark";
          color-scheme = "prefer-dark";
          icon-theme = "Papirus-Dark";
          cursor-theme = "Bibata-Modern-Ice";
          cursor-size = lib.gvariant.mkInt32 20;
          font-name = "Google Sans Flex Rounded 11";
          document-font-name = "Google Sans Flex Rounded 11";
          monospace-font-name = "Google Sans Code 11";
        };
      }
    ];
  };

  qt = {
    enable = true;
    style = "adwaita-dark";
    platformTheme = "gnome";
  };
}
