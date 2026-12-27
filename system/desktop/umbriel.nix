{ lib, pkgs, ... }:
{
  # Register a second greeter session and its screen-sharing portal.
  programs.umbriel.enable = true;

  # A previous desktop's portal can outlive it on the shared graphical-session.target.
  # Umbriel is Type=notify, so its session environment is ready before this runs.
  systemd.user.services.umbriel.serviceConfig.ExecStartPost =
    "-${lib.getExe' pkgs.systemd "systemctl"} --user --no-block try-restart xdg-desktop-portal.service";

  xdg.portal.config.umbriel = {
    default = [
      "umbriel"
      "gtk"
    ];
    "org.freedesktop.impl.portal.Secret" = "gnome-keyring";
  };
}
