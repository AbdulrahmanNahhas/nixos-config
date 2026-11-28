{ lib }:
let
  themePaths = [
    "xdg-config/gtk-3.0:ro"
    "xdg-config/gtk-4.0:ro"
  ];

  # Protect credentials even when broader filesystem access is granted.
  privatePaths = [
    "!/saved"
    "!/run/secrets"
    "!~/.ssh"
    "!~/.gnupg"
    "!~/.aws"
    "!~/.kube"
    "!~/.codex"
    "!xdg-config/sops"
    "!xdg-config/gh"
    "!xdg-config/BraveSoftware"
    "!xdg-config/mozilla"
    "!~/.mozilla"
    "!xdg-config/Codex"
    "!xdg-data/keyrings"
    "!xdg-run/keyring"
  ];
in
{
  appOverrides =
    app:
    let
      overrides = app.overrides or { };
    in
    lib.recursiveUpdate overrides {
      Context = {
        devices = lib.unique (lib.optional (app.gpu or true) "dri" ++ (overrides.Context.devices or [ ]));

        # Replace manifest filesystem permissions with reviewed paths.
        filesystems = [
          "!host:reset"
        ]
        ++ themePaths
        ++ (overrides.Context.filesystems or [ ])
        ++ privatePaths;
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
