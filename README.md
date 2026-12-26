# Shadow

Ash's declarative NixOS and Home Manager configuration for a Razer Blade 14
(`RZ09-0530`, x86_64 Linux). One machine, one user: host `shadow`, account `aqua`.

[Roadmap](docs/ROADMAP.md) · [GUI apps](docs/GUI-APPS.md) · [Reference links](docs/REFERENCES.md)

## Find the configuration

| Path                                              | Responsibility                                                                                   |
| ------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| [flake.nix](flake.nix) / [flake.lock](flake.lock) | Dependencies, pinned revisions, host output, formatter and checks                                |
| [configuration.nix](configuration.nix)            | Explicit system imports and Home Manager wiring                                                  |
| [home.nix](home.nix)                              | Explicit user imports, identity and defaults                                                     |
| [system/](system/)                                | Base, hardware, storage, networking, security, desktop and services                              |
| [home/desktop/](home/desktop/)                    | Desktop behavior, appearance and integration                                                     |
| [home/terminal/](home/terminal/)                  | Shell, terminal and terminal navigation                                                          |
| [home/apps/](home/apps/)                          | Applications, editors and development integration                                                |
| [home/packages.nix](home/packages.nix)            | User packages without dedicated configuration                                                    |
| [secrets/](secrets/)                              | SOPS ciphertext                                                                                  |
| [AGENTS.md](AGENTS.md)                            | Repository working rules                                                                         |
| [/saved/AI](/saved/AI/README.md)                    | Shared agent instructions, identity and skills                                                    |

Start with the two root entry files. Related settings live together; scripts,
styles and icons stay beside their feature. Disabled imports are drafts, not
active features. The configuration is the source of truth for the roadmap.

## Change and validate

Work from `/saved/nixos-config`. Inspect existing changes before editing:

```sh
git status --short
git diff
nix fmt
git diff --check
git diff --cached --check
nix flake check --no-build --no-update-lock-file --no-write-lock-file \
  --option allow-import-from-derivation false
nh os build /saved/nixos-config
```

The flake check catches broken imports and referenced files that Git cannot
see. Use `git add -N -- <path>` for reviewed new source files. Add `--offline`
to the flake check to use cached inputs only. Builds do not activate a configuration.

`--no-build` does not run the Gitleaks source scan. Before publishing, run the
scan explicitly; it checks the Git-filtered source snapshot, not Git history:

```sh
nix build --no-link --no-update-lock-file --no-write-lock-file \
  --option allow-import-from-derivation false .#checks.x86_64-linux.gitleaks
```

A remote with multiple push URLs sends a push to all of them; verify the
destinations before publishing, and check both if one push fails.

After reviewing the diff and successful build, temporarily activate when ready:

```sh
nh os test /saved/nixos-config --ask
```

Check the affected behavior while keeping an authenticated terminal and a
known-good boot generation available. After acceptance, make it persistent:

```sh
nh os switch /saved/nixos-config --ask
```

Boot, kernel and driver changes require a reboot test. A build or temporary
activation does not establish boot, suspend/resume or recovery acceptance.

For dependency updates, select inputs deliberately, inspect `flake.lock`, and
repeat validation. Flatpak applications follow their declared remotes separately;
their versions are not pinned or rolled back by the NixOS generation.
To add an app or change its permissions, edit the
[Flatpak catalog](system/desktop/flatpak/apps.nix). Shared sandbox rules live in
[policy.nix](system/desktop/flatpak/policy.nix), and remotes and update scheduling
live in [default.nix](system/desktop/flatpak/default.nix).

## Persistence and secrets

Root is temporary. `/nix`, `/saved`, encrypted disk swap and the EFI partition
survive reboot. [Disk layout](system/storage/disks.nix) owns mounts;
[persistence](system/storage/persistence.nix) owns retained state.
**Downloads is temporary.** Store work in persistent locations.

Before adding or changing a persistence mount, stop the owning application or
service and migrate existing data into the saved backing directory. An empty
backing directory can hide the original data. Verify ownership, writes and
survival across reboot. Flatpak profile selection comes from the
[app catalog](system/desktop/flatpak/apps.nix); external libraries need their own
persistent location. A per-user Flatpak installation can take precedence over a
managed system copy; verify the intended installation before retiring a test copy.

Before first activating Proton VPN persistence, disconnect Proton VPN and copy
`~/.config/Proton/` into `/saved/home/aqua/.config/Proton/` with user ownership
and mode `0700` on the destination directory. The old `Shadow-BG-20` connection
was imported into NetworkManager separately; remove that saved connection after
checking Proton with `protonvpn status`.

See [GUI applications](docs/GUI-APPS.md) for app-specific migrations. Before
activating a change that removes a persistence mount, verify that the retained
data can be restored from an independent encrypted backup. Keep parked
BookOrbit state until that restore has been checked; see
[persistence ownership](system/storage/persistence.nix).

Commit encrypted secrets only. The deployment age identity belongs at
`/saved/var/lib/sops-nix/key.txt`; provision it independently before deploying
secret consumers. Back it up separately: generating another identity cannot
decrypt existing ciphertext. Secrets are rendered under `/run/secrets`.

The [secret helper](home/secrets.nix) supports `secret list`, `secret status`,
`secret add`, `secret add-token` and `secret edit`. Declare consumers in
[system secrets](system/security/secrets.nix), use runtime file paths, and keep
plaintext out of Git and the Nix store.

## Recovery

A temporary test activation leaves the previous boot default in place. For a
failed boot, choose a known-good generation in systemd-boot. Preserve a usable
generation before cleanup and retain independent installation/recovery media.

Generations restore system configuration and packages. Persistence retains
selected state across reboots. Neither replaces an independent data backup.
Keep age and LUKS recovery material usable without this laptop and prove a restore.
Never use Disko installation or formatting commands as a validation step.
