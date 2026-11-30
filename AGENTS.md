# Shadow repository instructions

[Machine and workflow](README.md) · [Task checklist](docs/ROADMAP.md) ·
[System and tools inventory](docs/REFERENCES.md)

## Start here

- This flake manages one Razer Blade 14, host `shadow`, account `aqua`.
  Read the relevant entry point, module and nearest `AGENTS.md` before editing.
  Inspect staged, unstaged and untracked changes and preserve unrelated work.
- Keep imports explicit in [configuration.nix](configuration.nix) and
  [home.nix](home.nix). Use `system/` for machine settings, `home/` for user
  settings and `gaming/` for the existing cross-layer gaming features. Keep
  scripts and assets beside their owner. Use small files and use a feature's
  `default.nix` when it has several files.
- Keep detected hardware, disk layout and persistence in their existing
  [hardware](system/hardware/detected.nix),
  [disk](system/storage/disks.nix) and
  [persistence](system/storage/persistence.nix) modules. Wire Home Manager from
  `configuration.nix`.
- Use `nixfmt` for Nix, English for code and commits, and fish-compatible
  commands in handoffs. Use the declared project environment and prefer
  prebuilt packages. Put scratch files in `/tmp`.
- Work in Ash's language. Lead with the action or result, ask when ambiguity
  materially changes the task, and give a short update about once a minute
  during longer work.

## Check and commit

- Establish a bug with a failing check or source evidence. Fix the cause and
  run the narrowest meaningful check. Use `git diff --check`, local Markdown
  links, `nixfmt --check` on changed Nix and the owning validators for TOML/KDL.
  Use `nix flake check --no-build` for broader module evaluation.
- Follow the [NixOS validation skill](.agents/skills/nixos-validation/SKILL.md)
  for generated configuration and evaluation caveats. Run checks against the
  intended changes and report failures and any unverified behavior.
- Ash runs full builds, package builds and `nh os test` / `nh os switch` in his
  terminal. Boot, storage, GPU, network and persistence changes need a
  temporary activation and host verification before switching.
- Commit only when asked. Review the staged diff and use focused
  `<scope>: <imperative description>` commits. Ask before pushing, publishing,
  modifying unrelated work, rewriting history, changing active services or
  settings, or running destructive operations.

## Keep facts with their owner

- [README.md](README.md) owns stable layout, normal workflow and essential
  persistence, secrets and recovery guidance.
- [docs/REFERENCES.md](docs/REFERENCES.md) owns the declared tool inventory.
  Include purpose, interface, management source and status for selected tools.
  Verify framework claims upstream and distinguish declarations, trials and
  live acceptance.
- [docs/GUI-APPS.md](docs/GUI-APPS.md) maps application roles and defaults.
- [docs/ROADMAP.md](docs/ROADMAP.md) tracks major work. Write action-led items
  with a completion criterion. Move items to Done once that criterion is met.
- Update only the documents that own a changed fact. Keep application lists and
  work logs out of the README. Repo-local skills live in
  [`.agents/skills/`](.agents/skills/). Media review is maintained in
  `~/Documents/Agents/skills/media-review`. Refresh the local runtime copy from
  that source when updating it.

## Protect persistent state

- `secrets/` holds SOPS ciphertext. Keep plaintext, keys and tokens out of
  Git, build inputs and tool output. Use runtime secret paths.
- Root is tmpfs. Review backing data and mount behavior before changing
  persistence. Ask before changing persisted data, system or credential
  settings, activating a configuration, running GC or moving projects.
- Disko formatting and installation are destructive. Use file checks and
  evaluation for routine validation.
