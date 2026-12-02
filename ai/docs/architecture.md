# Atelier architecture and decisions

Decisions and compatibility checked December 1–2, 2026.

## Source and deployment

Git stores identities, instructions, skill source, code and tests. Deployed Home Manager files are immutable snapshots. Edit the repository source, never the deployed copy. `.agents/skills` points into `ai/skills` for this checkout, and Home Manager exposes that source in the shared user skill location. [Agent Skills](https://agentskills.io/specification) defines the portable entry point. References and test fixtures use relative links. The four original skills remain intact; `nixos-validation` is a short operator entry point, while `nixos-engineering` still owns the detailed engineering/validation policy. General source synthesis lives in `deep-research`; Linux install and adoption judgments remain in `linux-research`.

OpenCode CLI 2.4.1, the Rune AppImage (embedded build `0.0.0-dev-520`), and [Home Manager at `5f5abf5`](https://github.com/nix-community/home-manager/blob/5f5abf5eb8de62d954232f3797b5bf4505656b91/modules/programs/opencode.nix) are the compatibility baseline. OpenCode uses Home Manager's context and recursive agent/command options plus native V2 `instructions`, ordered `permissions` and `mcp.servers`. See [OpenCode agents](https://opencode.ai/docs/agents/), [commands](https://opencode.ai/docs/commands/), [permissions](https://opencode.ai/docs/permissions/) and [MCP](https://opencode.ai/docs/mcp-servers/). The server exposes all primary-capable profiles and Ruby is the default. Rune's [composer picker](https://github.com/anomalyco/opencode-rune/blob/dev/apps/desktop/src/session/composer/pickers/mod.rs) reads the active agents from OpenCode; the [desktop setting](https://github.com/anomalyco/opencode-rune/blob/dev/features/settings/src/lib.rs) shows it by default. Verify the installed GUI after activation. OpenCode's built-in profiles are separate from the six siblings.

Ruby can delegate to the five siblings; only Ruby can initiate Atelier delegation. The graph deliberately has one level. A child receives a bounded brief and uses its assigned model preference from `home/apps/opencode/models.nix`; without a preference, OpenCode inherits the parent's model. Keep research (Quartz), architectural decisions (Ruby), authorized implementation (Onyx), and independent review (Obsidian) distinct. Ruby loads skills on demand; the other siblings have skill allowlists at the OpenCode tool boundary, not filesystem access restrictions derived from skills.

Build and Plan are hidden from ordinary primary-agent selection. Build remains addressable for legacy sessions. `/plan` reuses the hidden Plan profile as a Ruby planning mode, with shell, edits, delegation and memory writes denied; it runs in the current session to keep context. `/build` switches to Onyx when implementation is authorized. The internal maintenance agents remain intact. General and Explore are not primary choices and Atelier delegation is limited to the five sibling IDs.

Codex and Delta receive shared instructions and SOUL as context. They are generic clients; OpenCode profiles and permissions do not transfer. Zed's existing Codex ACP integration remains in place.

## Storage choice

| Considered | What fits | Why not the foundation |
| --- | --- | --- |
| [Basic Memory](https://github.com/basicmachines-co/basic-memory) (AGPL-3.0) | Active local Markdown knowledge base with SQLite search and exportable notes | Its file/graph, indexing and optional semantic/cloud design solve a bigger problem. Amber needs one controlled record schema, optimistic versions, and accountable approval, backup and purge. Reconsider for a human-edited Markdown library. |
| [MCP reference memory server](https://github.com/modelcontextprotocol/servers/tree/main/src/memory) (MIT for this component) | Local portable graph data and a small tool surface | The graph API does not provide the requested structured provenance, record revisions, SQLite transactions and tested restore workflow. |
| [Mem0](https://github.com/mem0ai/mem0) (Apache-2.0) | Active multi-provider memory retrieval, self-hosting | Model-driven memory extraction and vector infrastructure are beyond this approval-first lexical phase. Reconsider only after retrieval benchmarks show meaningful gaps. |
| SQLite + Python + [MCP Python SDK](https://github.com/modelcontextprotocol/python-sdk) | One local file, SQLite-native backup, stable interchange and typed tools | Needs a small maintained domain layer. The CLI uses the stdlib; pinned Nixpkgs supplies MCP SDK 2.3.0 and its dependencies. |

Upstream release and recent commit samples showed multiple human contributors to Basic Memory (v1.0.0) and Mem0 (v2.2.1), and active reference-server releases (v2.6.0). Of these, only the reference memory server was available as a top-level package in Shadow's Nixpkgs pin. None was installed or independently security-audited. SQLite's [FTS5](https://sqlite.org/fts5.html), [WAL](https://sqlite.org/wal.html) and [backup](https://sqlite.org/backup.html) support the required work without a daemon. The SDK's stdio server is started on demand by the client. Keep active databases off network shares.

## Client and privacy boundary

The shipped OpenCode adapter configures only Amber Memory in addition to the pre-existing web-search preference; no external knowledge integrations are installed. Browser/technical documentation, media sites and Git services can be used via existing client capabilities when authorized. Add a dedicated integration only if evidence shows repeated benefit and the data path is understood.

[Codex MCP](https://developers.openai.com/codex/mcp) and [Zed MCP](https://zed.dev/docs/ai/mcp) both accept a stdio command. [ACP](https://agentclientprotocol.com/protocol/session-setup) has MCP server negotiation, but passing a Zed context server to a specific external agent depends on its handshake and integration. Use the direct Codex registration for Codex ACP; native Zed uses its own context server settings. The [memory guide](../memory/README.md) shows opt-in read-only registrations. No Codex or Zed settings are changed to auto-connect memory.

OpenCode rules gate OpenCode actions, not same-user processes or outbound traffic. Shell approval can allow arbitrary code with the account's rights. Project and user overrides can change effective agent rules, and automatic approval defeats interactive prompts. Use once-only approvals, understand the active client, and keep sensitive knowledge in a separate database not registered with agents. A localhost MCP server still returns data to the selected model. Retained conversation logs, provider copies and backups have separate lifecycles.

## Verification scope

The package check exercises local CRUD, concurrent first-open and writes, FTS consistency, private paths, version conflicts, permanent record deletion, export, backup/restore and the real MCP stdio protocol. The flake check validates the profile and command inventory, skill structure and local references, and the settings against Nixpkgs' OpenCode 2.4.1 JSON schema. An isolated OpenCode instance and a synthetic loopback model verified six selectable profiles and their model variants, shared instructions, Ruby's default, command discovery, and the read-only `/plan` route. Rejecting an MCP write left zero records; approving once created one. Opal's write tools were absent when advertised as native MCP tools. The tests did not call a cloud model or measure model quality.

The [Agent Skills authoring and evaluation guidance](https://agentskills.io/skill-creation/evaluating-skills) informs the acceptance fixtures. The local check covers this repository's needs without fetching and running an external validator. Adoption of a prompt-evaluation framework can wait until repeated manual comparisons are hard to reproduce. Rune rendering, Zed/ACP MCP handoff, user activation and reboot persistence still need acceptance on Shadow.

Shadow's live service reported `0.0.0-dev-1381` while the shell CLI reported `2.4.1`. The isolated smoke test uses the CLI's server, so check the server Rune is connected to before treating its behavior as identical.

## Improvement sequence

1. **Accept on Shadow:** verify graphical picker, permission prompts, discovery, persistence across reboot and compatible ACP workflows with disposable data.
2. **Measure on real use:** exercise the [behavior fixtures](../tests/behavior.md) and existing skill cases with the same model and inputs; track failures with evidence before changing skills. Paid model comparisons require approval.
3. **Choose a backup cadence:** trial manual backup/restore first. Add retention and a timer only after Ash selects a persistent private destination and retention policy.
4. **Expand selectively:** use approved examples to decide whether lexical retrieval needs multilingual normalization, better ranking or local embeddings. Consider self-hosted access only with authentication, authorization, encrypted transport and a migration/rollback story; do not share the database over NFS.
