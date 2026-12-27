# Shadow

Declarative NixOS configuration for host `shadow` and Home Manager user `aqua`.

## Principles

- Prioritize simplicity, performance, privacy, security and maintainability.
- Prefer modern, native, actively maintained open-source software.
- Fix root causes; avoid unnecessary complexity and dependencies.
- Work autonomously within the requested scope.

## Configuration

- Trace active imports from `configuration.nix` and `home.nix`.
- Keep system modules in `system/` and user modules in `home/`.
- Prefer existing upstream options over custom implementations.
- Follow existing conventions and format Nix changes with `nixfmt`.
- Avoid unrelated changes and unnecessary input updates.

## Software

- Prefer Nixpkgs, reviewed flakes, Flatpak, then custom packaging.
- Verify upstream releases, pinned versions, compatibility and maintenance.
- Always check configuration, data, state and persistence requirements.
- Keep experimental components isolated, optional and reversible.
- Preserve established defaults unless a replacement is requested.
- Distinguish measured performance from architectural expectations.

## Persistence & Security

Shadow uses an ephemeral root filesystem.

- Declare necessary persistence for every software or service integration.
- Preserve user data and consider migrations before changing storage paths.
- Avoid persisting unnecessary caches and temporary files.
- Use the existing SOPS mechanism.
- Never decrypt secrets, inspect secret contents or expose credentials.
- Do not weaken security controls to bypass problems.

## Validation & Permissions

- Review Git status before editing and the final diff before handoff.
- Perform lightweight checks and targeted evaluation by default.
- Prevent evaluation-triggered builds with
  `--option allow-import-from-derivation false`.
- Build only when requested; Ash generally handles builds locally.
- Disk-space optimization requests authorize routine garbage collection
  and safe cache cleanup. Preserve user data and rollback options.
- Activation, privileged administration, live service changes,
  destructive operations and external workspace changes require
  explicit authorization unless already covered by the request.
- Do not request approval twice for the same authorized operation.
- Report actual results, skipped checks and remaining host verification.

## Temporary Fixes

Mark temporary workarounds at their implementation site:

```
# TODO: TEMPORARY FIX — Description and removal condition.
```

Include the upstream issue when available. Review relevant markers
during updates and maintenance. Remove fixes only after verifying
they are no longer necessary.

## Documentation

- [README.md](README.md) — system overview, workflow and recovery.
- [ROADMAP.md](docs/ROADMAP.md) — plans, experiments and milestones.
- [GUI-APPS.md](docs/GUI-APPS.md) — graphical application inventory.
- [NOTES.md](docs/NOTES.md) — AI-only context and technical observations.
- [REFERENCES.md](docs/REFERENCES.md) — upstream resources.

Update relevant documentation only. Treat Nix configuration and
`flake.lock` as the source of truth. Distinguish implementation
from verified runtime behavior.

## Git

- Preserve unrelated staged, unstaged and untracked changes.
- Commit when requested, without additional confirmation.
- Use English messages: `<scope>: <imperative description>`.
- Report the commit hash.
- Pushing, publishing and history modifications require authorization.
