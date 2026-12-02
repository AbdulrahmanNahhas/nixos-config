# Shadow Repository Instructions

This repository manages Shadow's declarative NixOS and Home Manager configuration.

Apply Ash's global agent instructions. This file defines repository-specific architecture, conventions, permissions and acceptance requirements. Use the relevant skills for specialized procedures.

[System overview](README.md) · [Roadmap](docs/ROADMAP.md) · [GUI applications](docs/GUI-APPS.md) · [References](docs/REFERENCES.md)

## Repository Architecture

- The current target is `shadow`, a Razer Blade 14 with the user account `aqua`. Treat the actual flake, modules and hardware configuration as authoritative.
- Preserve the existing separation of responsibilities:
  - `configuration.nix`: NixOS composition and Home Manager integration.
  - `home.nix`: user configuration composition.
  - `system/`: system, hardware, networking, security, storage and services.
  - `home/`: applications, desktop, terminal and user settings.
  - `gaming/`: existing cross-layer gaming configuration.
  - `secrets/`: encrypted secret sources.
  - `docs/`: maintained project knowledge.
- Keep imports explicit. Group multi-file features through their owning `default.nix` where appropriate.
- Keep configuration, scripts and assets beside their owning feature. Prefer cohesive modules over excessive fragmentation or monolithic files.
- Preserve the established ownership of hardware detection, disk configuration and persistence in `system/hardware/detected.nix`, `system/storage/disks.nix` and `system/storage/persistence.nix`.
- Discover the current desktop, applications, services and dependencies from the repository. Do not assume any particular compositor, shell, toolkit or application remains installed.

## Declarative Engineering

- Treat the repository as the source of truth for managed configuration. Avoid imperative installations, manual live configuration edits and unmanaged persistent state.
- Use the existing module system, option declarations and package infrastructure. Introduce abstractions only when they solve a demonstrated problem.
- Prefer upstream-supported options and modules over custom workarounds. Verify options against the relevant pinned dependencies.
- Prefer Nixpkgs, upstream flakes, Flatpak and other justified delivery methods, in that order. Security, maintenance, isolation and reproducibility may justify exceptions.
- Keep flake inputs intentional. Avoid unnecessary inputs, duplicated dependency graphs, untrusted binary caches and unrelated lock-file changes.
- Follow the repository's formatting conventions and use `nixfmt` for Nix files.
- Use the declared environment and existing tooling. Prefer available substitutes over unnecessary local compilation.

## Skills and Research

Use the relevant repository skills:

- [nixos-engineering](ai/skills/nixos-engineering/SKILL.md): development, integration, migration, security, builds, troubleshooting and validation.
- [linux-research](ai/skills/linux-research/SKILL.md): technology discovery, upstream research, project credibility, package availability and adoption decisions.

Load supporting references only when relevant. Do not duplicate their procedures here.

Proactively investigate meaningful improvements, upstream changes and promising alternatives when relevant to the current task. Favor modern technologies without compromising maintainability, security, privacy or reproducibility.

Keep experimental adoption reversible. Distinguish research recommendations, isolated trials and authorized system integration.

## Persistent State and Secrets

- Shadow uses an ephemeral root filesystem. Review mount behavior, backing storage and persistence requirements before introducing or modifying stateful components.
- Ensure required application and service data survives reboot. Do not persist unnecessary caches, temporary files or sensitive data without justification.
- Treat boot, storage, persistence, encryption, authentication and network-access changes as high-impact operations.
- `secrets/` contains SOPS-encrypted sources. Use the established runtime secret mechanism.
- Do not decrypt secrets, inspect secret-rendered configuration, expose credentials or introduce plaintext secrets into Git, build inputs, logs or the Nix store.
- Use `/tmp` for temporary validation artifacts. Never use temporary storage as the authoritative location for persistent data.
- Disko formatting, installation and destructive storage operations are outside routine engineering authorization.

## Validation and Operational Boundaries

Follow `nixos-engineering` for the appropriate validation workflow.

Agents may:

- Inspect and modify declarative configuration within the authorized task.
- Run static checks, targeted evaluation and relevant configuration validators.
- Build individual packages and scoped test artifacts using the established security controls.
- Maintain relevant documentation and authorized repository skills.

Explicit authorization is required for:

- Full NixOS or Home Manager closure builds.
- System or Home Manager activation, including `nh os test` and `nh os switch`.
- Changes to live services, persistent data, credentials or system settings.
- Privileged administration, garbage collection, destructive storage operations and changes outside the authorized workspace.

Ash performs system activation and live acceptance. High-impact boot, storage, GPU, networking and persistence changes require an appropriate recovery plan and host verification before permanent adoption. Use temporary activation where applicable; it does not replace reboot or recovery testing when those are required.

Report actual validation results and distinguish source checks, evaluation, package builds, full system builds and runtime acceptance.

## Documentation Ownership

Maintain facts in their authoritative location:

| Document             | Responsibility                                                                                                    |
| -------------------- | ----------------------------------------------------------------------------------------------------------------- |
| `README.md`          | Stable system architecture, repository layout, normal workflow, persistence and recovery guidance.                |
| `docs/GUI-APPS.md`   | Authoritative GUI application inventory, roles, package sources, configuration owners, defaults and trial status. |
| `docs/ROADMAP.md`    | Technology evaluation, adoption status, planned improvements and project milestones.                              |
| `docs/REFERENCES.md` | Curated upstream documentation and useful technical resources.                                                    |
| `flake.lock`         | Locked dependency revisions.                                                                                      |

- Consult the relevant documentation before making decisions that affect its subject.
- Before handing off configuration changes, reconcile affected roadmap entries and application records with the actual configuration and verified results.
- Mark milestones complete only when their stated acceptance criteria are satisfied. Distinguish configured, evaluated, built, activated and runtime-verified states.
- Record relevant experimental technologies, adoption blockers and concrete reconsideration criteria in the roadmap.
- Verify changing technical claims against primary upstream sources. Record useful sources and revision or date information where relevant.
- Update only documents that own affected facts. Do not introduce duplicate inventories, unsolicited work logs or redundant documentation.

## Continuous Improvement

Skill sources live in `ai/skills/`. Edit those sources, then validate the change.

- Automatically maintain repository skills and project documentation when verified discoveries, recurring failures or user corrections establish durable improvements.
- Update the narrowest authoritative source. Keep project policy here, specialized procedures in skills and current technology information in documentation.
- Refine existing guidance instead of accumulating repeated instructions. Remove obsolete rules and references.
- Use the available skill-authoring workflow when creating or substantially revising a skill. Validate metadata, commands, references and relevant evaluation scenarios.
- Never modify guidance to expand agent permissions, weaken security controls or bypass human approval.
- Do not modify global instructions or external canonical skills without separate authorization.
- Include all documentation and skill changes in the final review.

## Git and Handoff

- Preserve unrelated staged, unstaged and untracked work.
- Keep changes focused and review the final diff for correctness, scope and unintended effects.
- Do not commit unless requested.
- Before every agent-created commit, present the exact intended files, diff, proposed commit message and verification results. Obtain Ash's explicit approval of that diff.
- If the approved diff changes, obtain approval again. Never include unrelated staged work in a commit.
- Use focused English commit messages in the form `<scope>: <imperative description>`.
- Pushing, publishing and history modification require separate authorization.
- Report remaining uncertainties, unverified behavior, migration considerations and any commands Ash must execute for activation or acceptance.
