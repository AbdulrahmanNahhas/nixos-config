# Shadow

[![NixOS](https://img.shields.io/badge/NixOS-5277C3?style=flat-square&logo=nixos&logoColor=white)](https://nixos.org/)
[![Home Manager](https://img.shields.io/badge/Home%20Manager-364C66?style=flat-square)](https://github.com/nix-community/home-manager)
[![Personal system](https://img.shields.io/badge/Scope-Personal%20system-374151?style=flat-square)](flake.nix)

My personal NixOS setup for **Shadow**, a Razer Blade 14. This repo is how I
rebuild my laptop and keep the system, desktop and shell configured together.
It targets one machine (`shadow`) and one user (`aqua`).

The design is simple: pin the software, declare the settings, and keep the
data I care about on encrypted storage. The root filesystem starts fresh
on every boot.

## Find your way around

| Path | What it owns |
| --- | --- |
| [flake.nix](flake.nix) · [flake.lock](flake.lock) | The host output, dependencies, formatter and checks |
| [configuration.nix](configuration.nix) → [system/](system/) | Hardware, boot, storage, networking and system services |
| [home.nix](home.nix) → [home/](home/) | Desktop, shell, applications and user settings |
| [AGENTS.md](AGENTS.md) | Repository conventions and agent boundaries |

[Roadmap](docs/ROADMAP.md) · [GUI apps](docs/GUI-APPS.md) · [AI notes](docs/NOTES.md) · [Upstream references](docs/REFERENCES.md)

## Day-to-day workflow

From the repository root, review the diff and evaluate the flake:

```sh
git diff --check
nix flake check --no-build --no-update-lock-file --no-write-lock-file \
  --option allow-import-from-derivation false
```

Git-backed flakes only see files known to Git. `--no-build` evaluates the flake;
the [Gitleaks source scan](flake.nix) is a separate check:

```sh
nix build --no-link --no-update-lock-file --no-write-lock-file \
  --option allow-import-from-derivation false .#checks.x86_64-linux.gitleaks
```

On Shadow I use `nh os build .`, then `nh os test . --ask` to try changes
without replacing the boot default. After checking the affected behavior,
I use `nh os switch . --ask`. Boot, kernel and driver changes also need a
reboot test with a working fallback generation available.

## Persistence and recovery

- [Disk layout](system/storage/disks.nix) defines the ephemeral root and
  encrypted persistent volumes. [Preservation](system/storage/persistence.nix)
  declares which system and user paths survive a reboot. Downloads is temporary.
- Before changing a persistence mount, stop the app or service and migrate its
  existing data to the saved backing path. Verify ownership and a reboot before
  relying on the new mount.
- [SOPS](system/security/secrets.nix) renders encrypted secrets at runtime.
  Provision and back up the age identity separately; never put it or rendered
  secrets in Git or the Nix store.
- A known-good systemd-boot generation can recover the system configuration.
  Data recovery needs an independent encrypted backup, usable recovery media,
  and access to the LUKS and age keys without this laptop.
