{
  config,
  lib,
  pkgs,
  ...
}:
let
  tomlPython = pkgs.python3.withPackages (ps: [ ps.tomli-w ]);
  runtime = lib.makeBinPath [
    pkgs.fastfetch
    pkgs.coreutils
    pkgs.jq
    pkgs.util-linux
    pkgs.git
    pkgs.nh
    pkgs.nix
    pkgs.systemd
    pkgs.power-profiles-daemon
    pkgs.brightnessctl
    pkgs.wireplumber
    pkgs.wlr-randr
    pkgs.libnotify
    pkgs.ghostty
    pkgs.yazi
    pkgs.fd
    pkgs.xdg-utils
    config.programs.noctalia.package
  ];
  shadow = pkgs.writeTextFile {
    name = "shadow-desktop";
    destination = "/bin/shadow";
    executable = true;
    text = ''
      #!${lib.getExe pkgs.fish} --no-config
      set -gx PATH (string split : -- '${runtime}') $PATH
      set -gx SHADOW_ACTION_CATALOG '${./plugins/shadow-actions/catalog.json}'
      set -gx SHADOW_NOCTALIA_PLUGIN_SOURCE '${./plugins}'
      set -gx SHADOW_NOCTALIA_BASE '${../noctalia/config.toml}'
      set -gx SHADOW_TOML_PYTHON '${lib.getExe tomlPython}'
      exec ${lib.getExe pkgs.fish} --no-config ${./commands}/main.fish $argv
    '';
  };
  compatibility =
    name: command:
    pkgs.writeTextFile {
      inherit name;
      destination = "/bin/${name}";
      executable = true;
      text = ''
        #!${lib.getExe pkgs.fish} --no-config
        exec ${shadow}/bin/shadow ${command} $argv
      '';
    };
in
{
  home.packages = [
    shadow
    (compatibility "desktop-menu" "toggle")
    (compatibility "wallpaper-tag" "wallpaper")
  ];

  systemd.user.services.shadow-wallpaper = {
    Unit = {
      Description = "Advance the saved wallpaper shuffle";
      After = [ "noctalia.service" ];
      Requisite = [ "noctalia.service" ];
      PartOf = [ "noctalia.service" ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${shadow}/bin/shadow wallpaper next";
    };
  };

  systemd.user.timers.shadow-wallpaper = {
    Unit = {
      Description = "Rotate the wallpaper in Noctalia sessions";
      After = [ "noctalia.service" ];
      PartOf = [ "noctalia.service" ];
    };
    Timer = {
      # The shell's IPC socket is initialized after its Type=simple service starts.
      OnActiveSec = "5s";
      OnUnitActiveSec = "30min";
      AccuracySec = "1s";
    };
    Install.WantedBy = [ "noctalia.service" ];
  };

  xdg.configFile."fish/completions/shadow.fish".text =
    builtins.replaceStrings
      [ "@jq@" ]
      [
        (lib.getExe pkgs.jq)
      ]
      (builtins.readFile ./commands/shadow.fish);
  # Retire obsolete GUI overrides when this Home Manager generation is activated.
  home.activation.noctaliaSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${shadow}/bin/shadow noctalia-migrate
  '';
}
