{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  # Register Luciole's D-Bus service and use it only for Open/Save dialogs.
  programs.niri.useNautilus = false;
  xdg.portal = {
    extraPortals = [ inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default ];
    config = {
      niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce [
        "luciole"
        "gtk"
      ];
      umbriel."org.freedesktop.impl.portal.FileChooser" = [
        "luciole"
        "gtk"
      ];
    };
  };

  services.gnome.gnome-keyring.enable = true;
  services.gvfs.enable = true;
  programs.dconf.enable = true;
}
