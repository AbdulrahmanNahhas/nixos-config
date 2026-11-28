{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  apps = import ./apps.nix;
  policy = import ./policy.nix { inherit lib; };
  flathub = "https://dl.flathub.org/repo/flathub.flatpakrepo";

  # Provide a private session bus for OCI authentication.
  mkInstallerService =
    executionContext:
    let
      installer = import "${inputs.nix-flatpak}/modules/script/flatpak-managed-install.nix" {
        cfg = config.services.flatpak;
        inherit pkgs lib executionContext;
        installation = "system";
      };
    in
    {
      environment = {
        XDG_DATA_DIRS = "${pkgs.flatpak}/share";
        GIO_USE_VFS = "local";
      };
      serviceConfig.ExecStart = lib.mkForce (
        "${pkgs.dbus}/bin/dbus-run-session"
        + " --dbus-daemon=${pkgs.dbus}/bin/dbus-daemon"
        + " --config-file=${pkgs.dbus}/share/dbus-1/session.conf"
        + " -- ${installer}"
      );
    };
in
{
  services.flatpak = {
    enable = true;
    remotes = [
      {
        name = "flathub-verified";
        location = flathub;
        args = "--subset=verified";
      }
      {
        name = "flathub";
        location = flathub;
      }
      {
        name = "flathub-beta";
        location = "https://dl.flathub.org/beta-repo/flathub-beta.flatpakrepo";
      }
      {
        name = "flatpark";
        location = "https://dl.flatpark.org/flatpark.flatpakrepo";
      }
      {
        # Match the origin recorded by existing installations of the alpha branch.
        name = "nahhasio-alpha";
        location = "https://abdulrahmannahhas.github.io/nahhasio/flatpak/nahhasio.flatpakrepo";
      }
    ];

    packages = lib.mapAttrsToList (
      appId: app:
      {
        appId = app.ref or appId;
        origin = app.origin or "flathub-verified";
      }
      // lib.optionalAttrs (app ? flatpakref) {
        inherit (app) flatpakref sha256;
      }
    ) apps;

    update = {
      onActivation = true;
      auto = {
        enable = true;
        onCalendar = "daily";
      };
    };

    uninstallUnmanaged = true;
    uninstallUnused = true;

    restartOnFailure = {
      restartDelay = "5min";
      exponentialBackoff = {
        enable = true;
        steps = 4;
        maxDelay = "1h";
      };
    };

    overrides = {
      writeMode = "replace";
      pruneUnmanagedOverrides = true;
      settings = lib.mapAttrs (_: policy.appOverrides) apps // {
        inherit (policy) global;
      };
    };
  };

  systemd.services = {
    flatpak-managed-install = mkInstallerService "service-start";
    flatpak-managed-install-timer = lib.mkMerge [
      (mkInstallerService "timer")
      {
        serviceConfig = {
          Nice = 19;
          IOSchedulingClass = "idle";
        };
      }
    ];
  };

  systemd.timers.flatpak-managed-install-timer.timerConfig.RandomizedDelaySec = "1h";
}
