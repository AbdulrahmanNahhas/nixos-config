# Amber Memory

Amber Memory stores **approved durable knowledge** in SQLite. It is installed as `amber-memory` (operator CLI) and `amber-memory-mcp` (local stdio server). Each uses the same validation, schema and versioned records. Read-only MCP is the server default; OpenCode allows search, get, list and history without prompts, and opts into create, update and archive with interactive approval rules. Set `amberAtelier.memory.allowAgentWrites = false` for a read-only OpenCode service. Hard deletion, backup, restore, export and integrity checks are operator-only.

## Store and retrieve

Use an owned, private local directory. Default: `${XDG_DATA_HOME:-$HOME/.local/share}/amber-atelier/memory.sqlite3`. Shadow configures `/saved/ai-memory/memory.sqlite3` for OpenCode and exports it as `AMBER_MEMORY_DB` for new login sessions. The previous database under the default home directory is not moved automatically. `--database /absolute/path` selects a CLI store explicitly. Don't use a checkout or Nix store as a data location. For sensitive records, use a separate unregistered DB in a 0700 directory and decide explicitly which clients and models may see it. Namespaces and tags do not isolate data. Standard filesystem permissions do not isolate processes running as your own account.

## Shared personal library

`--library-root` (Home Manager: `amberAtelier.memory.libraryRoot`) optionally gives the adapter a separate file interface. On Shadow it is `/saved/ai-memory`. Use records for durable preferences and pointers, and files for actual collections such as games or a tech radar. New collections do not need new tools.

- `library_list` and `library_read` expose supported UTF-8 data files up to 1 MiB using relative paths. Formats: YAML, JSON, JSONL, TOML, Markdown, plain text, CSV and TSV. Listings are sorted and paginated per directory; `truncated` signals the pagination cap. Use a smaller subdirectory for large collections.
- `library_write` is available only in write-enabled mode. Create with a null revision or replace using the SHA-256 from the read. The server checks JSON/JSONL, TOML and YAML syntax, rejects duplicate keys in JSON, and rejects stale revisions. Writes publish atomically; an identical update leaves the original unchanged. If a folder is busy, retry; after a conflict or an unconfirmed durability error, reread first. Collection-specific semantics and schemas still need their own checks. Directory locks coordinate MCP calls, not external editors.
- No delete, move, symlink traversal, executable files, database files or hidden paths. Do not store credentials or other sensitive material in the exposed collection tree: the tool cannot tell whether ordinary Markdown or YAML contains a secret. The SQLite backup/export commands cover records, not library files.

Use a private, versioned backup of the collection tree separately from SQLite backups. Do not place backup exports or private notes inside the registered library root merely because it is persistent: supported files there are eligible for prompt-free reads in OpenCode.

```fish
printf '%s\n' '{"kind":"decision","title":"Fixture decision","content":"Use the documented backup method.","provenance":"user","project":"example","tags":["storage"]}' | amber-memory create
amber-memory search "backup method" --project example --tag storage
amber-memory list --verification unverified --limit 5
amber-memory get UUID
amber-memory history UUID --limit 3
printf '%s\n' '{"content":"Updated decision."}' | amber-memory update UUID --version 1
amber-memory archive UUID --version 2
amber-memory unarchive UUID --version 3
amber-memory health
```

Replace `UUID` and versions with values from `get`. Search treats input as literal words joined by AND, with BM25 weighting for title, body, tags and project. Archived records require `--status archived`. Results are summaries; retrieve the full record selectively. Search also supports namespace, kind, verification, recency and pagination. If the version changes, reread and reconcile before retrying instead of overwriting blindly.

Records can represent facts, preferences, decisions, research, solutions, lessons, project knowledge, evaluations, media preferences, progress and known problems. `provenance` records user statements, external claims, agent observations or inferences; it does not verify them. Mark verified only with a source and verification date. Review dates are reminders for humans, not automatic expiration. Revisions keep prior full versions; do not put text in a record that should not survive a later update. The database is plaintext unless the underlying storage is encrypted.

## Back up, restore, export and forget

Use a private backed-up destination, outside the project. Files are created with 0600 permissions and existing destinations are never overwritten. Backup uses SQLite's online backup API; do not copy the main file and omit its active WAL. Restore to a new path and verify it before any deliberate cutover.

```fish
amber-memory backup /absolute/private-backup/amber-2026-12-01.sqlite3
amber-memory export /absolute/private-backup/amber-2026-12-01.json
amber-memory --database /absolute/private-restore/memory.sqlite3 restore /absolute/private-backup/amber-2026-12-01.sqlite3
amber-memory --database /absolute/private-restore/memory.sqlite3 health
amber-memory delete UUID --version 4 --confirm UUID
```

JSON export includes records **and revisions**, with a format/version marker. It is for interoperability; SQLite backup is the supported lossless application restore path. Keep exports and backups private and select a retention policy before making regular copies.

Delete removes the current record, revision rows and FTS index entries in a transaction. SQLite and FTS5 secure deletion are enabled. The CLI attempts to truncate the WAL and reports when a reader prevented it. This is not guaranteed forensic erasure: filesystem snapshots, storage layers, external backups, exports, logs and previous disclosure may still hold data. Review and remove retained copies through their own authorized workflows. Archival is reversible and does not erase anything.

## Other clients

Use the **shared** DB's correct absolute path and an absolute executable visible to the client (with a Home Manager profile, usually `/etc/profiles/per-user/aqua/bin/amber-memory-mcp` on Shadow). For a different computer, use the platform's installed binary and database paths. The MCP side does not take arbitrary filesystem or SQL input from models.

For Codex, optional operator registration (writes Codex's mutable client configuration):

```fish
codex mcp add amber -- /absolute/path/to/amber-memory-mcp --database /absolute/path/to/memory.sqlite3
codex mcp list
```

For native Zed, add this opt-in entry to its settings:

```json
{
  "context_servers": {
    "amber": {
      "command": "/absolute/path/to/amber-memory-mcp",
      "args": ["--database", "/absolute/path/to/memory.sqlite3"]
    }
  }
}
```

These examples are read-only; OpenCode's permission rules do not apply to other clients. Do not select automatic approval or add `--allow-writes` to another client until you understand how it requests and persists approvals. Codex through Zed uses Codex's own config; verify discovery with your ACP client version. There is no remote listener or required background process.
