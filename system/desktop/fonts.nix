{ pkgs, inputs, ... }:

let
  openmono = pkgs.runCommand "openmono-fonts" { } ''
    mkdir -p $out/share/fonts/truetype

    cp ${inputs.openmono}/fonts/OpenMono/ttf/*.ttf \
      $out/share/fonts/truetype/

    cp ${inputs.openmono}/fonts/OpenMonoNerd/ttf/*.ttf \
      $out/share/fonts/truetype/

    mkdir -p $out/share/licenses/openmono
    cp ${inputs.openmono}/OFL.txt $out/share/licenses/openmono/
    cp -r ${inputs.openmono}/fonts/OpenMonoNerd/licenses \
      $out/share/licenses/openmono/
  '';
in
{
  fonts = {
    packages = with pkgs; [
      openmono
      geist-font
      ibm-plex
      noto-fonts
      noto-fonts-color-emoji
    ];

    fontconfig = {
      enable = true;

      defaultFonts = {
        sansSerif = [
          "Geist"
          "IBM Plex Sans Arabic"
          "Noto Sans"
          "Noto Sans Arabic"
        ];

        monospace = [
          "OpenMono Nerd"
          "IBM Plex Sans Arabic"
          "Noto Sans Mono"
        ];

        serif = [
          "Geist Serif"
          "Noto Serif"
          "Noto Naskh Arabic"
        ];

        emoji = [ "Noto Color Emoji" ];
      };
    };
  };
}
