# Migration and replacement

For changes involving a desktop, package source, service, Nix implementation,
secret integration, hardware or other major component, distinguish adding an
optional alternative from replacing the current owner. Research when needed.

- Identify existing functionality and dependencies: user workflows, configuration,
  protocols, data formats, persistent state, hotkeys, theming, service ordering,
  autostart, permissions and hardware requirements. Preserve behavior unless the
  user requests change. Identify incompatibilities and unavoidable differences.
- Verify upstream versions, package availability at the exact pin, supported
  architecture, required inputs, module options and the upstream upgrade guide.
  Use a separate authorized dependency change if required. An upstream release
  or merged Nixpkgs PR does not establish availability at the local lock revision.
- Plan ownership transfer and coexistence, conflicts, backups and rollback before
  editing. Do not remove user data, old generations, backup material or encrypted
  secrets. Do not perform destructive state/schema migrations in this workflow.
- Make a coherent declarative candidate, remove obsolete references only within
  the requested scope, and check imports, packages, services and generated outputs.
  Preserve intentional fallbacks. Document any new mutable state or manual steps.
- Validate the candidate using native validators and pinned evaluation. Report
  unavailable runtime evidence and give an operator-controlled acceptance and
  rollback checklist. A generation rollback does not necessarily restore mutable
  data or databases; identify these explicitly.
- Update stale project knowledge and applicable skill guidance under
  [Learning](learning.md); never use a migration to change permissions or policy.
