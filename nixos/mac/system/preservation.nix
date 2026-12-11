let
  privateDirs = map (directory: {
    inherit directory;
    mode = "0700";
  });
in
{
  preservation = {
    enable = true;
    preserveAt."/persist" = {
      directories = [ "/var/lib" ];
      users.cuskiy.directories =
        privateDirs [
          ".ssh"
          ".gnupg"
          ".config/sops"
          ".local/share/keyrings"
          ".config/keepassxc"
          ".local/share/keepassxc"
          ".config/fish"
          ".local/share/fish"
          ".local/share/direnv"
          ".config/fractal"
          ".local/share/fractal"
          ".local/share/mpd"
          ".local/state/sda"
          ".local/state/mpd"
          ".pi"
        ]
        ++ [
          "Documents"
          "Downloads"
          "Music"
          "Pictures"
          "Projects"
          "Others"
          "Learn"
          "go"
          ".cache"
          ".config/mozilla"
          ".local/state/nix"
        ];
    };
  };
}
