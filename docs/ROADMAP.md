# Roadmap

Checked items are milestones already configured in Shadow. Trials and pending
host checks stay open until accepted. Individual GUI apps live in [GUI Apps](GUI-APPS.md).

## Trials

- [ ] **Umbriel** — alternate Wayland session. Compare shortcuts, displays, lock and suspend with Niri.
- [ ] **Sinty / Singularity** — experimental desktop with bundled apps; greeter disabled. Test session login and everyday workflows before considering it for daily use.
- [ ] **Local AI** — parked llama.cpp CUDA profile. If resumed, test model switching, sleep/reload and GPU idle power before trying a local agent.
- [ ] **Zoolander + Otter Shell** — evaluate packaging and try together in a VM.

## To do

### Desktop and terminal

- [ ] Verify Ghostty transparency and Starship rendering when toggling Niri between half and full width. Check an empty prompt, a long path and a dirty Git repo.
- [ ] Give shared Niri, Umbriel and Noctalia shortcuts one owner. Verify both sessions and choose the daily session.
- [ ] Verify Noctalia search, action confirmations, bar/dock toggle, recording, and wallpaper-driven app palettes. Check calculator and 15-second display rollback.

### Recovery and security

- [ ] Back up persistent data to encrypted USB storage with Restic or Borg. Set retention and prove a restore without Shadow.
- [ ] Boot an independent recovery ISO and verify disk unlock, mounts and access to a known-good closure offline.
- [ ] Audit retained state, starting with parked BookOrbit and PostgreSQL. Restore to a separate destination and verify ownership, modes and database version compatibility before removing mounts.
- [ ] Rehearse SOPS recipient changes, key rotation and recovery with a test secret.
- [ ] **Secure Boot** — evaluate Lanzaboote after recovery is proven. Verify GPU drivers, recovery keys and rollback before enrollment.
- [ ] **Boot counting** — test automatic fallback and Secure Boot compatibility.
- [ ] **TPM unlock** — decide whether to require a PIN and prove independent LUKS recovery first.
- [ ] **Btrfs snapshots** — evaluate Snapper, choose coverage and retention, and prove file recovery.
- [ ] Verify VPN connect/disconnect, settings after reboot, DNS and kill switch. DNSCrypt remains the system resolver.

### Maintenance and research

- [ ] Simplify the module layout feature by feature and compare affected options before and after each move.
- [ ] Verify the installed command index using `nix-locate` and Comma.
- [ ] Add PR checks for formatting, no-build flake evaluation and Flake Checker with telemetry disabled.
- [ ] Evaluate treefmt-nix, nix-inspect and nix-tree for recurring maintenance tasks.
- [ ] Review Userborn, overlay-backed `/etc` and nixos-init together: UID continuity, SOPS passwords, Preservation and activation hooks.
- [ ] Compare Lix with the current Nix workflow; track Tvix and Snix.
- [ ] Review Flatpak v2 before proposing a migration.
- [ ] Revisit bcachefs once kernel support and independent recovery are verified.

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
- [x] **Proton VPN CLI** — official client with the Proton VPN + WireGuard Noctalia widget. Proton preferences are persisted in `.config/Proton`; GNOME Keyring retains sign-in state. The old manual WireGuard import is no longer provisioned. [Client](../home/packages.nix) · [Widget](../home/desktop/noctalia/config.toml)

### Desktop, packaging and gaming

- [x] **Wayland, Niri and XWayland** — Niri is the default session; XWayland Satellite supports X11 clients. [Sessions](../system/desktop/session.nix)
- [x] **Noctalia, Noctalia Greeter and greetd** — session login, a compact launcher, wallpaper-derived themes, a top bar with RAM usage and screen recording, and a bottom dock. `Super+Ctrl+B` hides or restores both surfaces together. [Greeter](../system/desktop/session.nix) · [Shell](../home/desktop/noctalia/config.toml)
- [x] **Shadow Actions** — the native Noctalia plugin adds icon-bearing actions to app search and overview. Use `Super+D` or the launcher button's right-click to browse categories. Type `/actions` to search just the actions. `Super+Space` opens pinned apps and normal search. [Plugin](../home/desktop/menu/plugins/shadow-actions/plugin.toml) · [Catalog](../home/desktop/menu/plugins/shadow-actions/catalog.json)
- [x] **Noctalia calculator and pickers** — native math, currencies, units, confirmation prompts and display rollback. The `desktop-menu` command also opens the native menu. [Desktop commands](../home/desktop/menu/commands/main.fish)
- [x] **Noctalia plugins, GPU Screen Recorder and slurp** — wallpapers, capture and recording, Nix monitoring, prayer times and Umbriel integration. `Super+W` opens local wallpapers and `Super+Ctrl+W` opens Wallhaven. [Plugin configuration](../home/desktop/noctalia/config.toml) · [Capture tools](../home/desktop/noctalia/default.nix)
- [x] **XDG portals, GVfs, dconf and MIME defaults** — file chooser, GTK fallback, screen sharing, file services and desktop associations. [System integration](../system/desktop/integration.nix) · [Associations](../home/desktop/xdg.nix)
- [x] **Fontconfig, adw-gtk3, Colloid and Bibata** — English and Arabic fonts, GTK theme, original app icons, Colloid files and accent-colored folders, and Adwaita system icons. [Fonts](../system/desktop/fonts.nix) · [Appearance](../home/desktop/gtk.nix)
- [x] **Flatpak, nix-flatpak, Flathub and FlatPark** — declarative remotes, permissions, updates and the FlatPark origin migration. [Manager](../system/desktop/flatpak/default.nix) · [Policy](../system/desktop/flatpak/policy.nix)
- [x] **AppImage** — system support for opening AppImages directly. [AppImage module](../system/desktop/appimage.nix)
- [x] **Proton GE, GameMode, MangoHud and Vulkan** — 32-bit graphics compatibility, game performance profiles, per-game overlay and diagnostics. [Steam and GameMode](../system/desktop/gaming.nix) · [MangoHud and Vulkan tools](../home/apps/gaming.nix)

### Terminal and development tools

- [x] **Fish and Starship** — Fish is the login shell and runs desktop actions. Starship supplies the prompt. [User shell](../system/base/users.nix) · [Menu runtime](../home/desktop/menu/default.nix) · [Prompt](../home/terminal/starship.nix)
- [x] **Ghostty** — GPU-rendered terminal with Fish integration and Noctalia theming. [Terminal](../home/terminal/ghostty/default.nix)
- [x] **Atuin, fzf and zoxide** — local history, fuzzy selection and directory jumping. [Shell integrations](../home/terminal/tools.nix)
- [x] **Helix, Yazi and Fastfetch** — terminal editing, file navigation and a compact system summary with persistent storage usage. [Helix](../home/apps/helix.nix) · [Yazi](../home/terminal/yazi/default.nix) · [Fastfetch](../home/terminal/fastfetch/config.jsonc)
- [x] **CLI utilities** — eza, bat, fd, ripgrep, chafa, dust, duf, procs, btop, xh, curl, ouch, zip/unzip, dig, nmap, ffmpeg, usbutils, pciutils and wl-clipboard. [User tools](../home/packages.nix) · [System tools](../system/base/packages.nix)
- [x] **Bubblewrap** — non-setuid sandbox helper for user tools. [User packages](../home/packages.nix)

## Parked · disabled by design

- [ ] **BookOrbit** is a disabled container draft. [System entry point](../configuration.nix)
- [ ] **OpenRazer and OpenSSH** are explicitly disabled. [OpenRazer](../system/hardware/openrazer.nix) · [SSH](../system/services/ssh.nix)
