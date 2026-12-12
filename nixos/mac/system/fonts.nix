{
  config,
  lib,
  pkgs,
  ...
}:
{
  fonts = {
    enableDefaultPackages = false;
    packages = [
      pkgs.google-sans-flex
      pkgs.googlesans-code
      pkgs.source-serif
      pkgs.jetbrains-mono
      pkgs.lxgw-neoxihei
      pkgs.lxgw-xihei-mn
      pkgs.lxgw-neozhisong
      pkgs.lxgw-zhisong-mn
      pkgs.lxgw-neoxihei-code
      pkgs.lxgw-xihei-code
      pkgs.ipaexfont
      pkgs.nanum
      pkgs.amiri
      pkgs.tlwg
      pkgs.sil-padauk
      pkgs.unifont
      pkgs.twemoji-color-font
    ];
    fontconfig = {
      enable = true;
      defaultFonts = {
        sansSerif = [
          "Google Sans Flex"
          "LXGW Neo XiHei"
          "LXGW XiHei MN"
          "IPAexGothic"
          "NanumGothic"
          "Amiri"
          "Garuda"
          "Padauk"
          "Unifont"
        ];
        serif = [
          "Source Serif 4"
          "LXGW Neo ZhiSong"
          "LXGW ZhiSong MN"
          "IPAexMincho"
          "NanumMyeongjo"
          "Amiri"
          "Norasi"
          "Padauk"
          "Unifont"
        ];
        monospace = [
          "JetBrains Mono"
          "NeoXiHei Code"
          "XiHei Code"
        ];
        emoji = [ "Twitter Color Emoji" ];
      };
      localConf =
        let
          defaults = config.fonts.fontconfig.defaultFonts;
          # Insert before the matched generic, not before an application's explicit font.
          prefer = lang: generic: fonts: regional: ''
            <match target="pattern">
              <test name="family"><string>${generic}</string></test>
              <test name="lang" compare="contains"><string>${lang}</string></test>
              ${lib.optionalString (lib.hasPrefix "zh-" lang) ''
                <test name="lang" qual="all" compare="not_eq"><string>zh</string></test>
              ''}
              <edit name="family" mode="prepend" binding="same">
                <string>${builtins.head fonts}</string>
                ${lib.concatMapStrings (face: "<string>${face}</string>") regional}
              </edit>
            </match>
          '';
          sans = lang: prefer lang "sans-serif" defaults.sansSerif;
          serif = lang: prefer lang "serif" defaults.serif;
          mono = lang: prefer lang "monospace" defaults.monospace;
          traditional =
            lang: sans lang [ "LXGW XiHei MN" ] + serif lang [ "LXGW ZhiSong MN" ] + mono lang [ "XiHei Code" ];
        in
        ''
          <?xml version="1.0"?>
          <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
          <fontconfig>
            ${lib.concatMapStrings traditional [
              "zh-tw"
              "zh-hk"
              "zh-mo"
              "zh-hant"
            ]}
            ${sans "ja" [ "IPAexGothic" ]}
            ${serif "ja" [ "IPAexMincho" ]}
            ${sans "ko" [ "NanumGothic" ]}
            ${serif "ko" [
              "NanumMyeongjo"
              "NanumGothic"
            ]}
          </fontconfig>
        '';
    };
  };
}
