# The Amber Atelier

One origin. Six minds. Infinite curiosity.

The Atelier is a set of portable operating instructions and skills, six OpenCode profiles, and a standalone local knowledge store. Shadow's Home Manager configuration is one deployment of it. Models, client sessions, and authentication remain with the client or provider.

| Source                                             | Owns                                                                                      |
| -------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| [SOUL.md](SOUL.md)                                 | Shared fictional identity and voice                                                       |
| [AGENTS.md](AGENTS.md)                             | Shared operating instructions; the [root AGENTS.md](../AGENTS.md) governs this repository |
| [skills/](skills/) and [templates/](templates/)    | On-demand workflows, references, fixtures and reusable templates                          |
| [OpenCode adapter](../home/apps/opencode/)         | Agent selection, permission rules, slash commands, MCP registration and Rune launcher     |
| [Amber Memory](memory/)                            | SQLite schema, CLI, stdio MCP server, operations and retention                            |
| [Architecture and decisions](docs/architecture.md) | Rationale, interoperability, verification and roadmap                                     |

## Everyday use

Ruby is the default in new OpenCode sessions. The picker offers the six siblings; legacy **Build** and **Plan** are hidden. Use **Onyx** or `/build` for implementation, and `/plan` for Ruby's read-only planning mode. Quartz researches evidence; Ruby owns the recommendation and plan.

| Agent               | Typical use                                                                                         | Model preference       | Skill access                                                                        |
| ------------------- | --------------------------------------------------------------------------------------------------- | ---------------------- | ----------------------------------------------------------------------------------- |
| Ruby — Architect    | General work, complex decisions, design and coordination. Handles small authorized changes herself. | GPT-6.2 Sol · medium   | All available skills; start with `architecture-design` for substantial design work. |
| Onyx — Builder      | Implement agreed changes, debug and verify Linux and infrastructure work.                           | GPT-6.2 Sol · high     | `nixos-engineering`, `nixos-validation`                                             |
| Quartz — Scholar    | Investigate claims, scientific evidence and technology alternatives.                                | GPT-6.2 Sol · high     | `deep-research`, `linux-research`                                                   |
| Obsidian — Guardian | Independently review correctness, security and verification.                                        | GPT-6.2 Sol · high     | `code-review`, `skill-engineering`                                                  |
| Opal — Dreamer      | Media, creativity, spoiler-aware recommendations and relaxed conversation.                          | GPT-6.1 Terra · low    | `media-review`                                                                      |
| Celestine — Sage    | Education, languages, philosophy and approved personal knowledge.                                   | GPT-6.1 Terra · medium | `memory-management`, `deep-research`                                                |

The [persona files](../home/apps/opencode/agents/) define identity and role. [Skills](skills/), commands, permissions and memory define capabilities. [models.nix](../home/apps/opencode/models.nix) defines the siblings' replaceable model preferences. Command-specific model overrides live in their Markdown frontmatter.

To turn a document into memory, select **Celestine** in Rune, attach the file (or provide its path), and ask her to identify what she can read and propose specific records with their sources. Approve only the records you want saved, then check them with `/recall`. Celestine can open files by path but has no file editing, directory search, or shell access. Global protected-path rules and access prompts for files outside the workspace still apply. Opal can look up existing Amber records but cannot write them.

| Intelligence tier | Starting model                                   | Workflow                                                 |
| ----------------- | ------------------------------------------------ | -------------------------------------------------------- |
| Fast              | GPT-6 Luna · low; DeepSeek V4.1 Flash Free · low | `/quick`, `/remember`, `/recall`; DeepSeek for `/commit` |
| Expressive        | GPT-6.1 Terra                                    | Opal and Celestine                                       |
| Balanced          | GPT-6.2 Sol                                      | Ruby, Onyx, Quartz, Obsidian, and `/improve`             |
| Advanced          | GPT-6.2 Astra · high                             | Opt in with `/architect`                                 |

These are starting preferences, not benchmarks. An alternate model family for Obsidian's second opinion is an opt-in experiment. Run `opencode models` for the available catalog. A manually selected primary keeps its session model until it is changed. Delegation uses the child's assigned model. A slash command with an agent or model override can switch the **current session**, not just one turn. After `/plan`, use `/build`, pick a sibling manually, or start a new session. Check the model picker when returning from a fast or advanced command. All configured models are remote; choose an appropriate model before exposing private context. Free catalog entries can change.

### Commands

| Command          | Use it to                                                                     |
| ---------------- | ----------------------------------------------------------------------------- |
| `/quick`         | Handle a small task with Ruby and Luna without delegation.                    |
| `/plan`          | Ask read-only Ruby for options, implementation steps and acceptance checks.   |
| `/build`         | Switch to Onyx to implement and verify an agreed change.                      |
| `/research`      | Switch to Quartz for a sourced investigation.                                 |
| `/architect`     | Ask Ruby with Astra to reason through a consequential design decision.        |
| `/team`          | Explicitly ask Ruby to coordinate the few siblings needed for a complex task. |
| `/review`        | Ask Obsidian for an independent read-only review.                             |
| `/validate`      | Ask Onyx to run proportionate, non-destructive checks.                        |
| `/update`        | Investigate versions and compatibility before updating.                       |
| `/commit`        | Ask Ruby to propose the exact commit and wait for approval before making it.  |
| `/handoff`       | Prepare a compact context transfer for review.                                |
| `/learn`         | Research a subject and propose durable knowledge.                             |
| `/remember`      | Ask Celestine to prepare and save specifically approved knowledge.            |
| `/recall`        | Ask Celestine to retrieve relevant records read-only.                         |
| `/memory-review` | Find outdated, duplicate, contradictory or unsupported records.               |
| `/forget`        | Resolve a record and prepare the operator-only hard-deletion command.         |
| `/skill-review`  | Ask Obsidian to review a skill or capability without editing it.              |
| `/improve`       | Ask Ruby for a bounded, evidence-backed Atelier improvement proposal.         |

For complex work, Ruby can gather Quartz's research and relevant prior decisions from Celestine, hand off agreed implementation to Onyx, and ask Obsidian for an independent review before delivering the result. Simple requests can stay with one sibling. `/team` authorizes coordination within your request, not broader edits, commits, or durable writes.

## Shadow installation and checks

The new declarative files must be visible to Git-backed flakes. Review them first. If the additions are still untracked, mark the new source files for inclusion and stage the reviewed directory-to-symlink replacement separately:

```sh
cd /saved/nixos-config
git add -N -- ai home/apps/ai/memory.nix home/apps/opencode
git add -- .agents/skills
git diff --cached --stat
nix flake check --no-build --no-write-lock-file
nix build --no-link .#amber-memory
nix build --no-link .#checks.x86_64-linux.amber-atelier
```

`git add -N` records intent without staging the new file contents. The second `git add` stages the old skill paths' removals and the replacement symlink. Neither command commits. Do not stage unrelated changes or runtime databases.

Use the [normal Shadow activation workflow](../README.md#change-and-validate). Home Manager is integrated into the NixOS configuration:

```sh
nh os build /saved/nixos-config
nh os test --ask /saved/nixos-config
# Once the temporary activation works:
nh os switch --ask /saved/nixos-config
```

`build` does not activate. `test` activates without changing the boot default. `switch` activates and makes the configuration the boot default. Check outstanding Home Manager file collisions and reconcile any global `opencode.jsonc` overrides.

In Rune, verify Ruby in a **new** session, confirm only the six siblings appear, run `/plan`, and inspect the model picker after switching to another sibling. Enable the agent picker in Rune if it is hidden. Rune uses the same configuration as the CLI when they connect to the same OpenCode service. Useful checks:

```sh
opencode --version
opencode api get /api/info
opencode debug agents
opencode mcp list
amber-memory health
```

Use `opencode reload` if an active OpenCode client shows stale configuration after activation. The default DB path is passed to the server as an absolute argument, so Rune does not need shell environment propagation. Configure a different path with `amberAtelier.memory.database`; add persistence separately if it is outside an existing persistent filesystem. See the [memory operating guide](memory/README.md) for all record and backup commands.
