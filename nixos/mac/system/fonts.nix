{ lib, pkgs, ... }:
let
  faces = region: {
    sans-serif =
      lib.optional (builtins.elem region [ "SC" "TC" ]) "HarmonyOS Sans ${region}"
      ++ [ "Noto Sans CJK ${region}" ];
    serif = [ "Noto Serif CJK ${region}" ];
    monospace = [ "Noto Sans Mono CJK ${region}" ];
  };

  # At priority 54, the user's font and NixOS's Latin defaults precede the generic family.
  # Put regional fallbacks just before that family, and the untagged SC fallback just after it.
  rules = lang: region:
    lib.concatStrings (lib.mapAttrsToList (generic: fonts: ''
      <match target="pattern">
        <test name="family" compare="eq"><string>${generic}</string></test>
        ${lib.optionalString (lang != null) ''
          <test name="lang" compare="${if builtins.elem lang [ "ja" "ko" ] then "contains" else "eq"}"><string>${lang}</string></test>
        ''}
        <edit name="family" mode="${if lang == null then "append" else "prepend"}" binding="same">
          ${lib.concatMapStrings (font: "<string>${font}</string>") fonts}
        </edit>
      </match>
    '') (faces region));

  regionFor = {
    ja = "JP";
    ko = "KR";
    zh-hant = "TC";
    zh-tw = "TC";
    zh-hant-tw = "TC";
    zh-hk = "HK";
    zh-hant-hk = "HK";
    zh-mo = "HK";
    zh-hant-mo = "HK";
  };
in
{
  fonts = {
    packages = [
      pkgs.google-sans-flex-rounded
      pkgs.google-sans
      pkgs.googlesans-code
      pkgs.harmonyos-sans-chinese
      pkgs.adwaita-fonts
      pkgs.noto-fonts
      pkgs.noto-fonts-cjk-sans
      pkgs.noto-fonts-cjk-serif
      pkgs.lxgw-wenkai
      pkgs.noto-fonts-color-emoji
    ];
    fontconfig = {
      enable = true;
      confPackages = [
        (pkgs.writeTextDir "etc/fonts/conf.d/54-cjk-regions.conf" ''
          <?xml version="1.0"?>
          <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
          <fontconfig>
            ${rules null "SC"}
            ${lib.concatStrings (lib.mapAttrsToList rules regionFor)}
          </fontconfig>
        '')
      ];
      defaultFonts = {
        sansSerif = [
          "Google Sans"
          "Adwaita Sans"
          "Noto Sans"
        ];
        serif = [ "Noto Serif" ];
        monospace = [
          "Google Sans Code"
          "Noto Sans Mono"
        ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };
}
