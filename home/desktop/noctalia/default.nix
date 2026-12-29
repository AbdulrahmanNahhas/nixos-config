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

    # Wait for the selected compositor to export its Wayland/IPC environment.
    Unit.After = lib.mkAfter [
      "niri.service"
      "umbriel.service"
    ];

    Service.Environment = [
      "PATH=${
        lib.makeBinPath [
          pkgs.jq # Sonora theme hook.
          pkgs.imagemagick # TODO: TEMPORARY FIX — Wallhaven #183
        ]
      }:${config.home.profileDirectory}/bin:/run/wrappers/bin:/run/current-system/sw/bin"
    ];
  };

  # Preserve the existing sops-nix integration; never render secrets into the Nix store.
  xdg.configFile."noctalia/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink "/run/secrets/rendered/noctalia-config.toml";

  xdg.configFile."noctalia-assets/nixos.svg".source = ./nixos.svg;
}
