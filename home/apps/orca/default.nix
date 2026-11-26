{ lib, osConfig, ... }:
let
  appImage = "/saved/apps/orca-linux.AppImage";
  runner = lib.getExe osConfig.programs.appimage.package;
in
{
  xdg.dataFile."icons/hicolor/512x512/apps/orca-ide.png".source = ./orca-ide.png;

  xdg.desktopEntries.orca-ide = {
    name = "Orca";
    genericName = "Agent Development Environment";
    exec = "${runner} ${appImage} %U";
    icon = "orca-ide";
    categories = [
      "Development"
      "IDE"
    ];
    mimeType = [ "x-scheme-handler/orca" ];
    settings.StartupWMClass = "orca";
  };
}
