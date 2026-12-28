{ pkgs, ... }:
{
  # Expose host fonts and icon/cursor themes to desktop applications.
  fonts.fontDir.enable = true;
  environment.pathsToLink = [ "/share/icons" ];
  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    bibata-cursors
    hicolor-icon-theme
    (callPackage ../icon-theme.nix { })
  ];
}
