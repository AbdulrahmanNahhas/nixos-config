{
  config,
  lib,
  pkgs,
  ...
}:
let
  colloidSource = "${pkgs.colloid-icon-theme}/share/icons/Colloid-Dark";
in
{
  home.packages = [
    pkgs.gpu-screen-recorder
    pkgs.slurp
    pkgs.adwaita-icon-theme
    pkgs.hicolor-icon-theme
    (pkgs.writeShellScriptBin "shadow-color-folders" ''
      exec "${lib.getExe pkgs.python3}" "${./color-folders.py}" \
        ${lib.escapeShellArg colloidSource} "$@"
    '')
  ];

  programs.noctalia = {
    enable = true;
    systemd.enable = true;
  };

  systemd.user.services.noctalia = {
    # Sinty starts the shared graphical-session.target and provides its own shell.
    Install.WantedBy = lib.mkForce [
      "niri.service"
      "umbriel.service"
    ];

    # Umbriel exports its desktop and IPC environment before signalling readiness.
    Unit.After = [ "umbriel.service" ];

    Service.Environment = [
      "PATH=${
        lib.makeBinPath [
          pkgs.jq # jq for Sonora's theme hook.
          pkgs.imagemagick # Temporary fix: Wallhaven #183
        ]
      }:${config.home.profileDirectory}/bin:/run/wrappers/bin:/run/current-system/sw/bin"
    ];
  };

  # Read the runtime configuration rendered by sops-nix.
  xdg.configFile."noctalia/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink "/run/secrets/rendered/noctalia-config.toml";

  xdg.configFile."noctalia-assets/nixos.svg".source = ./nixos.svg;
}
