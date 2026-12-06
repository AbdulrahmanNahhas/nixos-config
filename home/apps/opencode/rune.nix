{ lib, osConfig, ... }:

let
  appImage = "/saved/apps/OpenCode-Rune.AppImage";
  runner = lib.getExe (
    osConfig.programs.appimage.package.overrideAttrs (previous: {
      # Rune rejects the unmapped owner of /home in the AppImage user namespace.
      # Alias the same preserved cache without changing its backing storage.
      extraBwrapArgs = (previous.extraBwrapArgs or [ ]) ++ [
        ''--bind "''${XDG_CACHE_HOME:-$HOME/.cache}" /rune-cache''
        "--setenv XDG_CACHE_HOME /rune-cache"
      ];
    })
  );
in
{
  xdg.dataFile."icons/hicolor/512x512/apps/opencode-rune.png".source = ./opencode-rune.png;

  xdg.desktopEntries.opencode-rune = {
    name = "OpenCode Rune";
    genericName = "AI Coding Agent";
    comment = "Native desktop interface for OpenCode";

    exec = "${runner} ${appImage}";
    icon = "opencode-rune";
    terminal = false;

    categories = [
      "Development"
      "IDE"
    ];

    settings = {
      StartupWMClass = "opencode-rune";
      TryExec = runner;
    };
  };
}
