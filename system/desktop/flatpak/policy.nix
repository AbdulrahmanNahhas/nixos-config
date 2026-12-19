{ lib }:
let
  # Per-app filesystem resets also clear the global grants and denials.
  # Keep the paths common to both policies here.
  themePaths = [
    "xdg-config/gtk-3.0:ro"
    "xdg-config/gtk-4.0:ro"
  ];

  # Deny broad access to private data; an app may grant a specific child path.
  privatePaths = [
    "!/saved"
    "!/run/secrets"
    "!~/.ssh"
    "!~/.gnupg"
    "!~/.aws"
    "!~/.kube"
    "!xdg-config/sops"
    "!xdg-config/gh"
    "!xdg-config/BraveSoftware"
    "!xdg-config/mozilla"
    "!~/.mozilla"
    "!xdg-data/keyrings"
    "!xdg-run/keyring"
  ];
in
{
  # Start from an explicit filesystem allowlist, not the upstream manifest.
  appOverrides =
    app:
    let
      overrides = app.overrides or { };
      context = overrides.Context or { };
    in
    overrides
    // {
      Context = context // {
        devices = lib.unique (lib.optional (app.gpu or true) "dri" ++ (context.devices or [ ]));
        filesystems = [ "!host:reset" ] ++ themePaths ++ (context.filesystems or [ ]) ++ privatePaths;
      };
    };

  global = {
    Environment.XCURSOR_PATH = "/run/host/user-share/icons:/run/host/share/icons";

    "Session Bus Policy" = {
      "org.freedesktop.secrets" = "none";
      "org.kde.kwalletd" = "none";
      "org.kde.kwalletd5" = "none";
      "org.kde.kwalletd6" = "none";
    };

    Context = {
      filesystems = [
        "!host"
        "!home"
      ]
      ++ themePaths
      ++ privatePaths;
      sockets = [
        "wayland"
        "!x11"
        "!fallback-x11"
        "!session-bus"
        "!system-bus"
        "!ssh-auth"
        "!gpg-agent"
      ];
      devices = [
        "!all"
        "!input"
        "!usb"
        "!kvm"
        "!shm"
      ];
      shared = [ "!ipc" ];
    };
  };
}
