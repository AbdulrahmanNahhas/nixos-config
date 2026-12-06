---
name: nixos-validation
description: Validate a declarative change to Shadow's NixOS flake, Home Manager modules, or generated desktop configuration.
---

# Validate changes on Shadow

1. Inspect the worktree and index. Follow the module from `configuration.nix`
   or `home.nix` to its consumers. Include newly referenced source files in Git
   before flake evaluation so the Git-backed flake can see them.
2. Check edited Nix files with Amber's offline Nix format check if available,
   or run `nixfmt --check` in the authorized project environment. Run
   `git diff --check` on the relevant changes. Use
   `nix flake check --no-build --no-write-lock-file` for cross-module changes.
   The offline format check does not evaluate the flake. Keep existing lock
   edits separate from your work.
3. Validate Noctalia with `noctalia config validate PATH`. Validate
   Niri with `niri validate --config PATH`. For Niri, copy the source KDL files
   and the generated `~/.config/niri/noctalia.kdl` into one scratch directory
   so relative includes resolve. Use the source Noctalia TOML rather than
   opening the live secret-rendered configuration.
4. If evaluation fails to reach the Nix daemon, check
   `nix store ping --store daemon` and report the environment failure. Leave
   daemon restarts, full builds, activation and live acceptance to Ash.
