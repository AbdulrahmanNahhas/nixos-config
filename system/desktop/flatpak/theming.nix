{ pkgs, ... }:
{
  fonts.fontDir.enable = true;
  environment.pathsToLink = [ "/share/icons" ];
  environment.systemPackages = with pkgs; [
    papirus-icon-theme
    adwaita-icon-theme
    hicolor-icon-theme
    bibata-cursors
  ];
}
