let
  gtkTheme = {
    origin = "flathub";
    persist = false;
    gpu = false;
  };
in
(import ./craft.nix)
// {
  "app.drey.EarTag".overrides.Context = {
    filesystems = [
      "xdg-music"
      "xdg-download"
    ];
    shared = [ "!network" ];
  };

  "com.github.ADBeveridge.Raider" = { };
  "com.github.johnfactotum.Foliate".overrides.Context.filesystems = [
    "xdg-run/speech-dispatcher:ro"
  ];

  "com.heroicgameslauncher.hgl".overrides = {
    Context = {
      # Games may still need X11, shared IPC and controller devices.
      sockets = [
        "wayland"
        "x11"
        "pulseaudio"
      ];
      shared = [
        "ipc"
        "network"
      ];
      devices = [ "input" ];
      filesystems = [
        "/run/udev:ro"
        "/saved/games/heroic"
        "~/.steam"
        "xdg-data/Steam"
        "xdg-config/MangoHud:ro"
      ];
    };
    "Session Bus Policy"."com.feralinteractive.GameMode" = "talk";
  };

  "com.nuvio.media.desktop" = {
    origin = "flatpark";
    overrides.Context = {
      sockets = [
        "x11"
        "pulseaudio"
      ];
      shared = [
        "network"
        "ipc"
      ];
      filesystems = [ "xdg-download" ];
    };
  };

  "cx.modal.Reflection".origin = "flathub-beta";
  "dev.geopjr.Tuba" = { };

  "io.github.diegopvlk.Cine".overrides.Context = {
    filesystems = [
      "xdg-videos"
      "xdg-pictures/Cine Screenshots:create"
      "xdg-run/gvfs"
      "xdg-run/gvfsd"
      "xdg-run/pipewire-0:ro"
    ];
    shared = [ "!network" ];
  };

  "io.gitlab.adhami3310.Impression".overrides.Context.filesystems = [ "xdg-pictures" ];
  "io.gitlab.news_flash.NewsFlash" = { };
  "io.gitlab.theevilskeleton.Upscaler".overrides.Context = {
    filesystems = [ "xdg-pictures" ];
    shared = [ "!network" ];
  };

  "io.nahhasio.Linux" = {
    origin = "nahhasio-alpha";
    overrides.Context = {
      sockets = [
        "wayland"
        "pulseaudio"
      ];
      shared = [ "network" ];
      filesystems = [ "xdg-videos/nahhasio:create" ];
    };
  };

  "org.freedesktop.Platform.VulkanLayer.MangoHud" = {
    origin = "flathub";
    # Match Heroic's runtime; review when its runtime branch changes.
    ref = "org.freedesktop.Platform.VulkanLayer.MangoHud//26.08";
    persist = false;
    gpu = false;
  };

  "org.gnome.Fractal" = { };
  "org.gnome.World.Secrets" = { };
  "org.gnome.gitlab.YaLTeR.VideoTrimmer" = { };

  "org.gtk.Gtk3theme.adw-gtk3" = gtkTheme;
  "org.gtk.Gtk3theme.adw-gtk3-dark" = gtkTheme;

  "org.ladybird.Ladybird" = {
    flatpakref = "https://flatpak.ladybird.org/ladybird.flatpakref";
    sha256 = "11yvglmzxaxzhlkiy2qvybvas2djl8rzzcad1j86dksb528csr3q";
    overrides.Context = {
      sockets = [
        "wayland"
        "pulseaudio"
      ];
      shared = [ "network" ];
      filesystems = [ "xdg-download" ];
    };
  };

  "org.signal.Signal" = {
    origin = "flathub";
    overrides = {
      Environment.ELECTRON_OZONE_PLATFORM_HINT = "wayland";
      Context = {
        sockets = [ "pulseaudio" ];
        filesystems = [ "xdg-download" ];
      };
    };
  };

  "org.telegram.desktop" = { };
}
