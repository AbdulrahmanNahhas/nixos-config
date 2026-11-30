# Roadmap

[Project guide](../README.md) · [System and tools inventory](REFERENCES.md)

## To do

### Desktop

- [ ] Test Noctalia's launcher from Niri and Umbriel overview. Type an app name and an action, open each result, and check Escape and the confirmation prompt.
- [ ] Replace the remaining Rofi-only calculator and timed display confirmation. Verify the native pickers, then remove the redundant Rofi menu, native helpers and build wiring.
- [ ] Choose Niri or Umbriel as Shadow's daily session. Verify shortcuts, display handling, lock and suspend before retiring a session. Evaluate Zoolander and [Otter Shell](https://github.com/PikaOS-Linux/otter-shell) in a VM before considering either for Shadow.

### Recovery and security

- [ ] Back up persistent data to an encrypted USB drive. Choose [Restic](https://restic.readthedocs.io/) or [Borg](https://www.borgbackup.org/), set retention and prove a restore without Shadow.
- [ ] Make and boot an independent [NixOS recovery ISO](https://nix.dev/tutorials/nixos/building-bootable-iso-image). Verify it can unlock and mount the disks and access a known-good system closure offline.
- [ ] Rehearse SOPS recipient changes, key rotation and recovery with a test secret.
- [ ] Evaluate [Lanzaboote](https://nix-community.github.io/lanzaboote/) for Secure Boot after recovery is ready. Verify drivers, rollback and independent key recovery before enrollment.
- [ ] Decide whether to add [Snapper](https://github.com/openSUSE/snapper), [boot counting](https://systemd.io/AUTOMATIC_BOOT_ASSESSMENT/) or [TPM-assisted unlock](https://www.freedesktop.org/software/systemd/man/latest/systemd-cryptenroll.html). Evaluate file recovery, failed-boot fallback and independent LUKS recovery for the respective changes.

### Configuration maintenance

- [ ] Add [Comma](https://github.com/nix-community/comma) and verify package lookup and a command run against the configured [nix-index database](https://github.com/nix-community/nix-index-database).
- [ ] Add GitHub Actions for formatting, no-build flake evaluation and [Flake Checker](https://github.com/DeterminateSystems/flake-checker) with telemetry disabled. Confirm the checks run on a pull request.
- [ ] Keep the Rust exercises and tests out of the installed menu source. Verify edits to the exercises leave the menu derivation unchanged.
- [ ] Consolidate overlapping Niri, Umbriel and Noctalia controls. Keep a clear owner for each shortcut and verify both sessions before dropping duplicate handlers.
- [ ] Trace persistence back to the owning features. Check profile mounts and Flatpak paths for overlap before changing storage declarations.
- [ ] Decide whether [treefmt-nix](https://github.com/numtide/treefmt-nix), [nix-inspect](https://github.com/bluskript/nix-inspect) and [nix-tree](https://github.com/utdemir/nix-tree) improve routine formatting and diagnosis enough to maintain them.
- [ ] Evaluate [Userborn](https://github.com/NixOS/nixpkgs/blob/nixos-unstable/nixos/modules/services/system/userborn.nix), [overlay-backed `/etc`](https://github.com/NixOS/nixpkgs/blob/nixos-unstable/nixos/modules/system/etc/etc.nix) and [nixos-init](https://github.com/NixOS/nixpkgs/blob/nixos-unstable/nixos/modules/system/activation/nixos-init.nix) together. Verify UID continuity, SOPS password provisioning, Preservation and activation hooks before migrating.
- [ ] Compare [Lix](https://lix.systems/add-to-config/) with the current Nix setup. Keep [Tvix](https://code.tvl.fyi/about/tvix) and [Snix](https://snix.dev/about/) as research topics.
- [ ] Revisit [bcachefs](https://nixos.org/manual/nixos/unstable/release-notes.html) only after verifying supported kernels and independent recovery.

## Done

- [x] Declare Shadow as a single pinned NixOS flake with explicit system and Home Manager entry files.
- [x] Declare encrypted Btrfs storage, ephemeral root and explicit persistent state.
- [x] Declare SOPS-backed credentials and document age key provisioning and recovery.
- [x] Move project documentation into `docs/` and use `secrets/` for SOPS ciphertext.
