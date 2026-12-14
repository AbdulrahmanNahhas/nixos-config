# Roadmap

[GUI applications](GUI-APPS.md) · [Reference links](REFERENCES.md)

**To do** contains unfinished work and evaluations. **Done** contains technologies
declared in the current configuration and completed repository milestones. A
checked configuration item records what is declared. Live acceptance has its
own checklist item when needed.

## To do

### Desktop

- [ ] Trial Heronite alongside Heroic on Niri. Import Clair Obscur, verify the existing save, cloud sync and an update, and test a separate Heronite Steam shortcut before changing the current one.
- [ ] Test the native launcher in Niri and Umbriel. Search for an app and an action through overview. Verify results and icons, category Back, Escape, confirmations and cancellation.
- [ ] Verify the two Noctalia presets on Shadow. Open the launcher over a fullscreen window and test the recorder in both layouts. Check the Main RAM widget and corners, Traditional taskbar and flyouts, and the Luciole palette after a wallpaper change.
- [ ] Test the native calculator and timed display picker on Shadow. Verify that an unconfirmed display change reverts after 15 seconds.
- [ ] Trial Hex on Niri: verify the physical Copilot key and fallback toggle, check paste into OpenCode Rune, compare Auto/CPU latency before deciding on autostart, and confirm the model survives reboot.
- [ ] Consolidate shortcuts shared by Niri, Umbriel and Noctalia. Give each action one owner and verify both sessions before dropping duplicate handlers.
- [ ] Choose the daily desktop session. Check shortcuts, displays, lock and suspend before retiring a session.
- [ ] Evaluate Zoolander and Otter Shell for a secondary session. Review NixOS packaging and test the compositor and shell together in a VM.

### Local AI

- [ ] Accept the [manual llama.cpp CUDA router](GUI-APPS.md#local-ai): test both models, 120-second sleep and reload, VRAM headroom at 8K, and NVIDIA runtime power after sleep and stop. No llama-swap or separate frontend.
- [ ] Trial Hermes separately. Use cloud for agent workflows until a local profile can meet its context and tool-calling requirements.

### Recovery and security

- [ ] Back up persistent data to an encrypted USB drive with Restic or Borg. Set retention, store recovery keys independently, and prove a restore without Shadow.
- [ ] Make and boot an independent NixOS recovery ISO. Verify that it can unlock and mount the disks and load a known-good system closure offline.
- [ ] Rehearse SOPS recipient changes, key rotation and recovery using a test secret.
- [ ] Evaluate Lanzaboote for Secure Boot after recovery is ready. Verify graphics drivers, rollback and recovery keys before enrollment.
- [ ] Evaluate Snapper for local Btrfs snapshots. Choose coverage and retention and prove file recovery.
- [ ] Evaluate systemd boot counting. Test failed-boot fallback and compatibility with the Secure Boot plan.
- [ ] Evaluate TPM-based LUKS unlock. Decide whether to require a PIN and verify independent recovery before enrollment.
- [ ] Verify the [persistence inventory](../system/storage/persistence.nix) on Shadow. Start with the parked BookOrbit app and PostgreSQL data: quiesce the writers, back up to independent encrypted storage, and restore to a separate destination. Check ownership and modes, and verify that the PostgreSQL data can be restored with a compatible version. Keep the existing mounts and data until recovery is proven.

### Maintenance and research

- [ ] Verify the indexed command workflow on Shadow. Find a package with `nix-locate` and run a command with Comma.
- [ ] Add GitHub Actions for formatting, no-build flake evaluation and Flake Checker. Confirm a pull request runs the checks with telemetry disabled.
- [ ] Evaluate treefmt-nix, nix-inspect and nix-tree for routine formatting and diagnosis. Adopt them only where they improve the workflow.
- [ ] Evaluate Userborn, overlay-backed `/etc` and nixos-init together. Check UID continuity, SOPS password provisioning, Preservation and activation hooks before migrating.
- [ ] Compare Lix with the current Nix workflow. Track Tvix and Snix as research.
- [ ] Review Flatpak v2 changes before proposing any migration or policy changes.
- [ ] Revisit bcachefs only after verifying supported kernels and independent recovery.

## Done

### NixOS and configuration

- [x] **NixOS, Nixpkgs unstable and flakes** — one pinned host with explicit [system](../configuration.nix) and [Home Manager](../home.nix) entry points.
- [x] **Nix daemon, systemd and cgroups** — daemon resource controls, systemd-oomd, the Nix daemon build slice, and scheduled store optimization. [Nix settings](../system/base/nix.nix)
- [x] **nh and Cachix** — build, test, switch and interactive cleanup. Configured binary cache trust includes nix-community and devenv. [Nix settings](../system/base/nix.nix)
- [x] **Comma, nix-index database and Flake Checker** — prebuilt command index and a local lock-file checker with telemetry disabled. [Command discovery](../home/terminal/tools.nix) · [Tool packages](../home/packages.nix)
- [x] **devenv and direnv** — project toolchains and editor environment loading. [Development environment](../home/apps/environment.nix)
- [x] **nixfmt, nixd, statix, deadnix and Gitleaks** — formatting, language tooling, static checks and a flake secret scan. [Tool packages](../home/packages.nix) · [Flake checks](../flake.nix)
- [x] **Git, GitHub CLI and Lazygit** — source control, forge commands and terminal Git UI. [System tools](../system/base/packages.nix) · [User tools](../home/packages.nix)

### Boot, storage and hardware

- [x] **Disko, LUKS, Btrfs and tmpfs** — declarative encrypted persistent storage and ephemeral root. [Disk layout](../system/storage/disks.nix)
- [x] **Preservation** — explicit system and user state retained under `/saved`. [Persistence](../system/storage/persistence.nix)
- [x] **systemd-boot and Plymouth** — EFI generation selection and graphical LUKS prompt using X-Plymouth. [Boot](../system/storage/boot.nix)
- [x] **SMART, TRIM, Btrfs scrub and zRAM** — scheduled drive maintenance and compressed swap. [Maintenance](../system/storage/maintenance.nix)
- [x] **AMD and NVIDIA PRIME** — Radeon desktop graphics, discrete NVIDIA offload, kernel-matched open modules and Razer hardware defaults. [Graphics](../system/hardware/graphics.nix) · [Hardware imports](../configuration.nix)
- [x] **fwupd, BlueZ and power-profiles-daemon** — firmware updates, Bluetooth, CPU profiles and UPower battery reporting. [Peripherals](../system/hardware/peripherals.nix) · [Bluetooth](../system/hardware/bluetooth.nix) · [Power](../system/services/power.nix)
- [x] **PipeWire, WirePlumber and RTKit** — audio/video routing, session policy and real-time scheduling. [Audio](../system/services/audio.nix)
- [x] **QEMU, KVM and VM Curator** — virtual machine runtime, AMD acceleration and a terminal VM manager. [User tools](../home/packages.nix) · [Hardware](../system/hardware/detected.nix)

### Security and networking

- [x] **SOPS, sops-nix and age** — encrypted secrets and runtime rendering. The `secret` helper handles encrypted files from the checkout. [System secrets](../system/security/secrets.nix) · [User helper](../home/secrets.nix)
- [x] **Linux hardening, IOMMU, sudo-rs, USBGuard and AppArmor** — kernel protections, DMA isolation, privilege elevation, USB authorization and confinement. [Boot settings](../system/storage/boot.nix) · [Security settings](../system/security/hardening.nix)
- [x] **GNOME Keyring and GnuPG** — login keyring and user signing/encryption tooling. [Desktop integration](../system/desktop/integration.nix) · [User tools](../home/packages.nix)
- [x] **ClamAV** — on-demand scanning and signature updates. [Scan configuration](../system/security/clamav.nix)
- [x] **NetworkManager, DNSCrypt and the NixOS firewall** — managed connections, Wi-Fi MAC privacy, encrypted DNS and inbound policy. [Network](../system/networking/networkmanager.nix) · [DNS](../system/networking/dns.nix) · [Firewall](../system/networking/firewall.nix)
- [x] **WireGuard provisioning** — declare an encrypted NetworkManager import file. [Runtime secret](../system/security/secrets.nix)

### Desktop, packaging and gaming

- [x] **Wayland, Niri, Umbriel and XWayland** — Niri is the configured default session. Umbriel is available and XWayland Satellite supports X11 clients. [Sessions](../system/desktop/session.nix) · [Umbriel](../system/desktop/umbriel.nix) · [XWayland](../system/desktop/session.nix)
- [x] **Noctalia, Noctalia Greeter and greetd** — session login, a compact launcher, wallpaper-derived themes and two desktop presets. Main uses a top bar with RAM usage and a dock. Traditional puts the launcher and apps at the left of the bottom taskbar and keeps the wallpaper clear. Both bars expose screen recording. Use `Super+Ctrl+B` to toggle layouts or `Super+Ctrl+1/2` to pick one. [Greeter](../system/desktop/session.nix) · [Shell](../home/desktop/noctalia/config.toml) · [Layouts](../home/desktop/noctalia/layouts.toml)
- [x] **Shadow Actions** — the native Noctalia plugin adds icon-bearing actions to app search and overview. Use `Super+D` or the launcher button's right-click to browse categories. Umbriel also binds Copilot to Shadow Actions; Niri uses it for the Hex trial. Type `/actions` to search just the actions. `Super+Space` opens pinned apps and normal search. [Plugin](../home/desktop/menu/plugins/shadow-actions/plugin.toml) · [Catalog](../home/desktop/menu/plugins/shadow-actions/catalog.json)
- [x] **Noctalia calculator and pickers** — native math, currencies, units, confirmation prompts and display rollback. The `desktop-menu` command also opens the native menu. [Desktop commands](../home/desktop/menu/commands/shadow.nu)
- [x] **Noctalia plugins, GPU Screen Recorder and slurp** — wallpapers, capture and recording, Nix monitoring, prayer times and Umbriel integration. `Super+W` opens local wallpapers and `Super+Ctrl+W` opens Wallhaven. [Plugin configuration](../home/desktop/noctalia/config.toml) · [Capture tools](../home/desktop/noctalia/default.nix)
- [x] **XDG portals, GVfs, dconf and MIME defaults** — file chooser, GTK fallback, screen sharing, file services and desktop associations. [System integration](../system/desktop/integration.nix) · [Associations](../home/desktop/xdg.nix)
- [x] **Fontconfig, adw-gtk3, Papirus and Bibata** — English and Arabic fonts, GTK theme, shared icon theme and cursor. [Fonts](../system/desktop/fonts.nix) · [Appearance](../home/desktop/gtk.nix)
- [x] **Flatpak, nix-flatpak, Flathub and FlatPark** — declarative remotes, permissions, updates and the FlatPark origin migration. [Manager](../system/desktop/flatpak/default.nix) · [Policy](../system/desktop/flatpak/policy.nix)
- [x] **AppImage** — system support for opening AppImages directly. [AppImage module](../system/desktop/appimage.nix)
- [x] **Proton GE, GameMode, MangoHud and Vulkan** — 32-bit graphics compatibility, game performance profiles, per-game overlay and diagnostics. [Steam and GameMode](../system/desktop/gaming.nix) · [MangoHud and Vulkan tools](../home/apps/gaming.nix)

### Terminal and development tools

- [x] **Fish, Nushell and Starship** — Fish is the login shell, Nushell runs desktop actions, and Starship supplies the prompt. [User shell](../system/base/users.nix) · [Menu runtime](../home/desktop/menu/default.nix) · [Prompt](../home/terminal/starship.nix)
- [x] **Atuin, fzf and zoxide** — local history, fuzzy selection and directory jumping. [Shell integrations](../home/terminal/tools.nix)
- [x] **Helix, Yazi and Fastfetch** — terminal editing, file navigation and a compact system summary with persistent storage usage. [Helix](../home/apps/helix.nix) · [Yazi](../home/terminal/yazi/default.nix) · [Fastfetch](../home/terminal/fastfetch/config.jsonc)
- [x] **CLI utilities** — eza, bat, fd, ripgrep, chafa, dust, duf, procs, btop, xh, curl, ouch, zip/unzip, dig, nmap, ffmpeg, usbutils, pciutils and wl-clipboard. [User tools](../home/packages.nix) · [System tools](../system/base/packages.nix)
- [x] **Bubblewrap** — non-setuid sandbox helper for user tools. [User packages](../home/packages.nix)

### Repository milestones

- [x] Make host and user modules explicit, organize documentation under `docs/`, and move SOPS ciphertext to `secrets/`.
- [x] Add repository-local agent skills and require review of each agent-created commit. [Repository guidelines](../AGENTS.md)
- [ ] **OpenCode workflow** — built-in Build and read-only Plan; no delegation. Verify `/commit` stays in the current session, permission prompts work, and existing sessions can switch to Build in the TUI, Rune and mobile. Shared skills remain available. [OpenCode configuration](../home/apps/opencode/default.nix)

## Parked

- **BookOrbit** is a disabled container draft. [System entry point](../configuration.nix)
- **OpenRazer and OpenSSH** are explicitly disabled. [OpenRazer](../system/hardware/openrazer.nix) · [SSH](../system/services/ssh.nix)
