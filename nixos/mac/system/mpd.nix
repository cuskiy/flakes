{ pkgs, ... }:
let
  mpdConf = pkgs.replaceVars ../resources/mpd/mpd.conf {
    soundfont = "${pkgs.soundfont-fluid}/share/soundfonts/FluidR3_GM2-2.sf2";
  };
in
{
  systemd.user = {
    tmpfiles.rules = [
      "d %h/.local/share/mpd 0700 - - -"
      "d %h/.local/share/mpd/playlists 0700 - - -"
      "d %h/.local/state/mpd 0700 - - -"
    ];

    services = {
      mpd = {
        description = "Music Player Daemon";
        wantedBy = [ "sway-session.target" ];
        after = [ "pipewire.service" ];
        serviceConfig = {
          ExecStart = "${pkgs.mpd}/bin/mpd --no-daemon ${mpdConf}";
          Restart = "on-failure";
          RestartSec = 2;
        };
      };

      mpd-mpris = {
        description = "MPRIS bridge for MPD";
        wantedBy = [ "sway-session.target" ];
        after = [ "mpd.service" ];
        serviceConfig = {
          ExecStart = "${pkgs.mpd-mpris}/bin/mpd-mpris";
          Restart = "on-failure";
        };
      };
    };
  };
}
