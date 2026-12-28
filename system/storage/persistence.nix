{
  config,
  lib,
  username,
  ...
}:
let
  flatpakApps = import ../desktop/flatpak/apps.nix;

  private = directory: {
    inherit directory;
    mode = "0700";
  };

  withTrash = directory: {
    inherit directory;
    mountOptions = [ "x-gvfs-trash" ];
  };
in
{
  preservation = {
    enable = true;

    preserveAt."/saved" = {
      # System files
      files = [
        {
          file = "/etc/machine-id";
          inInitrd = true;
          how = "symlink";
          configureParent = true;
        }
        {
          file = "/var/lib/systemd/random-seed";
          how = "symlink";
          inInitrd = true;
          configureParent = true;
        }
      ]
      ++ lib.optionals config.services.openssh.enable [
        {
          file = "/etc/ssh/ssh_host_ed25519_key";
          how = "symlink";
          configureParent = true;
        }
        {
          file = "/etc/ssh/ssh_host_ed25519_key.pub";
          how = "symlink";
          configureParent = true;
        }
      ];

      # System directories
      directories = [
        # Core system state
        {
          directory = "/var/lib/nixos";
          inInitrd = true;
        }
        "/var/lib/systemd/timers"
        "/var/lib/btrfs"
        "/var/lib/power-profiles-daemon"

        # Hardware and firmware
        {
          directory = "/etc/lact";
          mode = "0700";
        }
        {
          directory = "/var/lib/bluetooth";
          user = "root";
          group = "root";
          mode = "0700";
        }
        {
          directory = "/var/lib/smartmontools";
          user = "root";
          group = "root";
          mode = "0700";
        }
        {
          directory = "/var/lib/fwupd";
          user = "root";
          group = "root";
          mode = "0755";
        }

        # Networking
        {
          directory = "/var/lib/NetworkManager";
          user = "root";
          group = "root";
          mode = "0755";
        }
        {
          directory = "/etc/NetworkManager/system-connections";
          user = "root";
          group = "root";
          mode = "0700";
        }
        {
          directory = "/var/lib/iwd";
          user = "root";
          group = "root";
          mode = "0700";
        }
        {
          # Systemd manages the public link and runtime owner.
          directory = "/var/lib/private/dnscrypt-proxy";
          user = "root";
          group = "root";
          mode = "0755";
        }

        # Security
        {
          directory = "/var/lib/clamav";
          user = "clamav";
          group = "clamav";
          mode = "0755";
        }

        # Flatpak installations, runtimes and remotes
        "/var/lib/flatpak"

        # Parked BookOrbit: app data and PostgreSQL cluster. Keep until a verified
        # encrypted restore; test the database with a compatible PostgreSQL version.
        "/var/lib/bookorbit"

        # System logs
        {
          directory = "/var/log/journal";
          user = "root";
          group = "systemd-journal";
          mode = "2755";
        }
      ];

      users.${username} = {
        commonMountOptions = [ "x-gvfs-hide" ];

        directories =
          map withTrash [
            # Personal files
            "Books"
            "Desktop"
            "Documents"
            "Music"
            "Pictures"
            "Projects"
            "Public"
            "Templates"
            "Videos"
          ]
          ++ [
            # Application caches
            # Keep large caches and extracted AppImages off the root tmpfs.
            (private ".cache")

            # Identity and credentials
            (private ".ssh")
            (private ".gnupg")
            (private ".config/sops")
            (private ".config/gh")
            (private ".local/share/keyrings")

            # Proton VPN CLI preferences; credentials live in the keyring.
            (private ".config/Proton")

            # Steam libraries and client state
            ".local/share/Steam"
            ".steam"

            # UMU runtime
            ".local/share/umu"

            # Heronite settings, library and store sessions
            (private ".config/heronite")
            (private ".local/share/heronite")

            (private ".config/ludusavi")

            # OpenCode and Rune profiles
            (private ".config/opencode")
            (private ".local/share/opencode")
            (private ".local/state/opencode")
            (private ".config/rune-opencode.stable")
            (private ".local/share/rune-opencode.stable")
            (private ".local/share/rune-opencode")
            # Retain data from the old Amber default path for recovery.
            (private ".local/share/amber-atelier")

            # Hex configuration, speech recognition models and application data
            (private ".config/hex")
            (private ".local/share/hex")

            # Editors and IDEs
            ".config/zed"
            ".local/share/zed"
            ".config/delta"
            ".local/share/delta"

            # Development tools and package stores
            ".local/state/nix"
            ".local/share/pnpm"
            ".cargo/registry"
            ".cargo/git"
            ".config/espflash"
            ".npm"
            {
              directory = ".local/share/direnv";
              user = username;
              group = "users";
              mode = "0700";
            }
            {
              directory = ".local/share/devenv";
              user = username;
              group = "users";
              mode = "0700";
            }

            # Shell and command history
            (private ".local/share/fish")
            (private ".config/atuin")
            (private ".local/share/atuin")

            # Browser and web applications
            (private ".config/mozilla")
            ".local/share/applications"

            # dconf replaces its database atomically; persist the directory.
            ".config/dconf"

            # Sinty display profiles, desktop preferences and application data.
            (private ".config/singularity")
            (private ".local/share/singularity")

            # Nod
            ".nod-desktop"

            # COSMIC application state, Luciole and Noctalia
            ".config/cosmic"
            ".local/state/cosmic"
            ".config/luciole"
            ".local/state/luciole"
            {
              directory = ".local/state/noctalia";
              user = username;
              group = "users";
              mode = "0755";
            }
            ".local/share/noctalia"

            # Audio settings
            ".local/state/wireplumber"
            ".local/state/pipewire"

            # Evolution profiles, local mail and calendars (not declared here)
            ".config/evolution"
            ".local/share/evolution"

            # Media applications
            (private ".local/state/nahhasio")
            (private ".config/sonora")
            (private ".local/share/sonora")

            # Retain profiles for apps no longer declared.
            ".config/obsidian"
            ".local/share/Anki2"

            # Dux Edit settings, session and unsaved drafts.
            (private ".config/dux/edit")
            (private ".local/state/dux/edit")

            # Virtualization
            (private ".config/vm-curator")

            # OpenRazer (driver disabled) and Polychromatic user state
            ".config/openrazer"
            ".local/share/openrazer"
            ".config/polychromatic"
            ".local/share/polychromatic"
          ]
          # Flatpak application data
          ++ map (appId: private ".var/app/${appId}") (
            builtins.attrNames (lib.filterAttrs (_: app: app.persist or true) flatpakApps)
          );
      };
    };
  };

  systemd.tmpfiles.rules = [
    "d /saved/games 0755 ${username} users -"
    "d /saved/models 0755 ${username} users -"
  ];

  systemd.tmpfiles.settings.preservation = {
    # Retain the former Amber database and personal library for recovery.
    "/saved/ai-memory".d = {
      user = username;
      group = "users";
      mode = "0700";
    };

    # Private systemd service state
    "/saved/var/lib/private".d = {
      user = "root";
      group = "root";
      mode = "0700";
    };
    "/var/lib/private".d = {
      user = "root";
      group = "root";
      mode = "0700";
    };

    # Home directory structure
    "/home/${username}/.config".d = {
      user = username;
      group = "users";
      mode = "0755";
    };
    "/home/${username}/.config/dconf".d = lib.mkForce {
      user = username;
      group = "users";
      mode = "0755";
    };
    "/home/${username}/.local".d = {
      user = username;
      group = "users";
      mode = "0755";
    };
    "/home/${username}/.local/share".d = {
      user = username;
      group = "users";
      mode = "0755";
    };
    "/home/${username}/.local/state".d = {
      user = username;
      group = "users";
      mode = "0755";
    };

    # Noctalia-generated theme files
    "/home/${username}/.config/niri".d = {
      user = username;
      group = "users";
      mode = "0755";
    };
    "/home/${username}/.config/niri/noctalia.kdl".f = {
      user = username;
      group = "users";
      mode = "0644";
    };
    "/home/${username}/.config/ghostty".d = {
      user = username;
      group = "users";
      mode = "0755";
    };
    "/home/${username}/.config/ghostty/themes".d = {
      user = username;
      group = "users";
      mode = "0755";
    };
    "/home/${username}/.config/ghostty/themes/noctalia".f = {
      user = username;
      group = "users";
      mode = "0644";
    };

    # Flatpak directory structure
    "/home/${username}/.var".d = {
      user = username;
      group = "users";
      mode = "0755";
    };
    "/home/${username}/.var/app".d = {
      user = username;
      group = "users";
      mode = "0755";
    };

    # Out-of-store secrets
    "/saved/secrets".d = {
      user = username;
      group = "users";
      mode = "0700";
    };
    "/saved/secrets/nix.conf".z = {
      user = username;
      group = "users";
      mode = "0600";
    };
    "/saved/secrets/github-token".z = {
      user = username;
      group = "users";
      mode = "0600";
    };
    "/saved/secrets/Passwords.kdbx".z = {
      user = username;
      group = "users";
      mode = "0600";
    };

    # NetworkManager profile permissions
    "/saved/etc/NetworkManager/system-connections".d = {
      user = "root";
      group = "root";
      mode = lib.mkForce "0700";
    };
    "/saved/etc/NetworkManager/system-connections".Z = {
      user = "root";
      group = "root";
      mode = "-";
    };

    # SOPS identities
    "/saved/var/lib/sops-nix".d = {
      user = "root";
      group = "root";
      mode = "0700";
    };
    "/saved/var/lib/sops-nix/key.txt".z = {
      user = "root";
      group = "root";
      mode = "0400";
    };
    "/saved/var/lib/sops-nix/recipient.txt".z = {
      user = "root";
      group = "root";
      mode = "0444";
    };

    # SSH host key permissions
    "/saved/etc/ssh/ssh_host_ed25519_key".z = lib.mkIf config.services.openssh.enable {
      user = "root";
      group = "root";
      mode = "0600";
    };

    "/saved/etc/ssh/ssh_host_ed25519_key.pub".z = lib.mkIf config.services.openssh.enable {
      user = "root";
      group = "root";
      mode = "0644";
    };
  };

  # Commit the temporary machine ID to persistent storage.
  systemd.services.systemd-machine-id-commit = {
    unitConfig.ConditionPathIsMountPoint = [
      "/saved/etc/machine-id"
    ];
    serviceConfig.ExecStart = [
      "systemd-machine-id-setup --commit --root /saved"
    ];
  };
}
