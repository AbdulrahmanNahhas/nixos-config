# Entries use Flathub Verified unless a source is specified. GPU access and
# profile persistence are opt-out.
let
  runtimeExtension = {
    origin = "flathub";
    persist = false;
    gpu = false;
  };
in
{
  # AI & productivity

  # Update the release URL and hash together; Nod does not follow the timer.
  "io.n8n.Nod" = {
    bundle = {
      url = "https://github.com/n8n-io/nod/releases/download/nod-v0.11.0/nod-linux-x64.flatpak";
      sha256 = "2e2f184353786309a9be3a52352b0d03f0881ae2b76678b45276703de14e1d00";
    };
    overrides = {
      Environment.ELECTRON_OZONE_PLATFORM_HINT = "wayland";
      Context = {
        sockets = [
          "wayland"
          "pulseaudio"
        ];
        shared = [
          "network"
          "ipc"
        ];
        devices = [ "kvm" ]; # Nod's private QEMU VM.
        filesystems = [
          "~/.nod-desktop:create"
          "xdg-download"
        ];
      };
      # Allow Electron to store credentials in GNOME Keyring.
      "Session Bus Policy"."org.freedesktop.secrets" = "talk";
    };
  };

  "cx.modal.Reflection".origin = "flathub-beta";
  "com.danklinux.dankcalendar" = { };
  "com.github.jeromerobert.pdfarranger" = { };

  # Reading & web

  # Foliate connects to the host text-to-speech service.
  "com.github.johnfactotum.Foliate".overrides.Context.filesystems = [
    "xdg-run/speech-dispatcher:ro"
  ];

  # The hash pins the descriptor, not the version from Ladybird's remote.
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

  "io.gitlab.news_flash.NewsFlash" = { };

  # Communication & social

  "dev.geopjr.Tuba" = { };
  "org.gnome.Fractal" = { };
  "org.telegram.desktop" = { };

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

  # Media & creativity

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

  "app.drey.EarTag".overrides.Context = {
    filesystems = [
      "xdg-music"
      "xdg-download"
    ];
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

  "io.gitlab.theevilskeleton.Upscaler".overrides.Context = {
    filesystems = [ "xdg-pictures" ];
    shared = [ "!network" ];
  };

  "org.gnome.gitlab.YaLTeR.VideoTrimmer" = { };

  # Gaming

  "com.heroicgameslauncher.hgl".overrides = {
    # Games can require X11, shared IPC and controller devices.
    Context = {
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

  "org.freedesktop.Platform.VulkanLayer.MangoHud" = runtimeExtension // {
    # Match Heroic's runtime ABI.
    branch = "26.08";
  };

  # Utilities & privacy

  "com.github.ADBeveridge.Raider" = { };
  "io.github.ilya_zlobintsev.LACT".overrides = {
    Context.filesystems = [ "/run/lactd.sock" ];
    # NixOS provides lactd; disallow launching the bundled host installer.
    "Session Bus Policy"."org.freedesktop.Flatpak" = "none";
    "System Bus Policy"."org.freedesktop.systemd1" = "none";
  };
  "io.gitlab.adhami3310.Impression".overrides.Context.filesystems = [ "xdg-pictures" ];
  "org.gnome.World.Secrets" = { };

  # Appearance

  "org.gtk.Gtk3theme.adw-gtk3" = runtimeExtension;
  "org.gtk.Gtk3theme.adw-gtk3-dark" = runtimeExtension;
}
