# System context — optional mutable repository knowledge

Use only if existing docs do not already cover this information. Link from AGENTS.md
if useful; do not replace existing instructions. The two skills do not depend on this
file or any fixed repository layout. Current sources remain authoritative.

## Standing preferences

- Explore bleeding-edge, alpha and emerging projects; require genuine development
  evidence and credible maintainability. Prefer reversible isolated trials.
- Nixpkgs → upstream-maintained flakes → reputable Flatpak → other reviewed methods;
  justify exceptions for security or fit.
- Prefer open source, local-first operation, minimal telemetry, user-controlled data,
  open protocols, portable exports and provider independence. Source-available or
  proprietary exceptions are acceptable when justified with a credible exit path.
- Prefer sandboxing and least privilege. Scoped reviewed package builds allowed;
  no full NixOS/HM closure builds, system activation, privilege escalation or live
  mutations. Actual tool permissions must enforce these boundaries separately.
- Proactive scouting at meaningful decisions. Automatically maintain relevant docs
  and permitted skill files using evidence-driven learning; never expand authority.

## Repository orientation (verify before use)

The supplied tree on 2026-11-30 has root AGENTS.md, README.md, flake.nix,
flake.lock, configuration.nix and home.nix; home/, system/ and gaming/ organize
modules. Read actual imports before assuming ownership. Existing docs include:

| Document           | Suggested use, subject to actual content                           |
| ------------------ | ------------------------------------------------------------------ |
| docs/GUI-APPS.md   | App inventory, packaging and relevant app decisions                |
| docs/REFERENCES.md | Durable upstream links and verified integration/validation recipes |
| docs/ROADMAP.md    | Planned improvements, Track/Trial decisions and adoption triggers  |

Do not create duplicate docs by default. Discover actual contents and conventions
before writing. Keep secrets and secret-rendered files out of research, notes and
unnecessary inspection; do not decrypt encrypted files.

## Validator inventory (maintain only as applicable)

| Component                    | Pinned version/source | Candidate path and native validator | Constraints / checked date |
| ---------------------------- | --------------------- | ----------------------------------- | -------------------------- |
| Discover from current source |                       |                                     |                            |

Historical recipes from the original skill, not verified against the current repo:

- Noctalia: `noctalia config validate PATH` on safe source TOML; never live
  secret-rendered configuration. Check actual validator version and includes.
- Niri: `niri validate --config PATH` on candidate root with relative KDL includes
  preserved in private scratch. Use generated Noctalia KDL only when known safe,
  necessary and compatible. Stale/missing artifacts limit validation.

Delete obsolete entries after migration; never let this inventory force validation
of a removed component. Discover validators for replacement components.

## Optional roadmap/watchlist fields

Project | canonical URL | maturity | credibility/confidence | current evidence and
check date | availability at pin | decision | reconsideration trigger.
Use the existing roadmap rather than creating a redundant tracker.
