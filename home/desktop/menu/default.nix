{
  config,
  lib,
  pkgs,
  ...
}:
let
  runtime = lib.makeBinPath [
    pkgs.fastfetch
    pkgs.nushell
    pkgs.coreutils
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
      #!${lib.getExe pkgs.nushell} --no-config-file
      use ${./commands}/shadow.nu

      def --wrapped main [...args: string] {
        $env.PATH = ($env.PATH | prepend (${builtins.toJSON runtime} | split row ':'))
        $env.SHADOW_ACTION_CATALOG = '${./plugins/shadow-actions/catalog.json}'
        $env.SHADOW_NOCTALIA_PLUGIN_SOURCE = '${./plugins}'
        $env.SHADOW_NOCTALIA_BASE = '${../noctalia/config.toml}'
        $env.SHADOW_NOCTALIA_LAYOUTS = '${../noctalia/layouts.toml}'
        shadow ...$args
      }
    '';
  };
  compatibility =
    name: command:
    pkgs.writeTextFile {
      inherit name;
      destination = "/bin/${name}";
      executable = true;
      text = ''
        #!${lib.getExe pkgs.nushell} --no-config-file
        def --wrapped main [...args: string] { ^${shadow}/bin/shadow ${command} ...$args }
      '';
    };
in
{
  home.packages = [
    shadow
    (compatibility "desktop-menu" "toggle")
    (compatibility "wallpaper-tag" "wallpaper")
  ];
  xdg.configFile."fish/completions/shadow.fish".text =
    builtins.replaceStrings
      [ "@jq@" ]
      [
        (lib.getExe pkgs.jq)
      ]
      (builtins.readFile ./commands/shadow.fish);
  # Retire obsolete GUI overrides when this Home Manager generation is activated.
  home.activation.noctaliaBarLayout = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${shadow}/bin/shadow layout migrate
  '';
}
