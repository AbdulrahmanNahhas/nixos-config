{
  config,
  lib,
  pkgs,
  ...
}:
let
  mode = import ./rofi-mode.nix { inherit pkgs; };
  runtime = lib.makeBinPath [
    mode
    pkgs.fastfetch
    pkgs.nushell
    config.programs.rofi.finalPackage
    pkgs.libqalculate
    pkgs.wl-clipboard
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
      use ${./.}/shadow.nu
      def --wrapped main [...args: string] {
        $env.PATH = ($env.PATH | prepend (${builtins.toJSON runtime} | split row ':'))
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
      (builtins.readFile ./shadow.fish);
  # Retire obsolete GUI overrides when this Home Manager generation is activated.
  home.activation.noctaliaBarLayout = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${shadow}/bin/shadow layout migrate
  '';
  # Noctalia owns generated colors; this theme owns layout and the fallback palette.
  programs.rofi = {
    enable = true;
    plugins = [
      mode
      pkgs.rofi-calc
    ];
    theme = ./desktop.rasi;
    settings = {
      modi = "drun,run";
      show-icons = true;
      matching = "normal";
      scroll-method = 1;
      cycle = false;
      click-to-exit = true;
      kb-clear-line = "Control+a,Control+w";
      kb-move-front = "Control+Home";
      sorting-method = "fzf";
      drun-display-format = "{name}";
      disable-history = false;
    };
  };
}
