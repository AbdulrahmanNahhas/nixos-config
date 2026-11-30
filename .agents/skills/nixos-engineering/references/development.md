# Nix development

## Source of truth

Inspect `flake.nix`, `flake.lock`, the affected module, existing analogous modules,
and relevant pinned upstream source. Prefer local source or version-matched upstream
documentation to unversioned examples. Do not fetch or install arbitrary tooling when
existing tooling is sufficient. Resolve uncertain package attributes and option types
before editing.

## Ownership and structure

- System boot, drivers, system services, networking and system-wide policy generally
  belong to NixOS modules. User applications, user services and managed dotfiles
  generally belong to Home Manager. Follow repository-specific ownership instead of
  moving an existing setting merely to match this general rule.
- Identify whether Home Manager is integrated or standalone. Do not define the same
  file with competing `home.file`, `xdg.configFile`, activation scripts or app writers.
- Prefer existing module options over ad hoc activation scripts, shell commands,
  out-of-store symlinks or overlays. Add new options only for a real abstraction.
- Use pinned package attributes; inspect existing overlay and package conventions.
  Do not add a new flake input, binary source, Flatpak remote or cache implicitly.
- Keep host-specific hardware, boot and device settings in their existing scope.
  Preserve `system.stateVersion` and `home.stateVersion`; they are compatibility
  settings, not release numbers to increment during routine upgrades.
- For generated files, edit the generator or declarative source and trace consumers.
  Preserve the generator's escaping, quoting and path semantics.
- For services, review dependencies, users/groups, persistence, restart implications,
  ports and resource use. Do not start or restart anything for validation.

## Dependency maintenance

Only when specifically requested:

1. Record the existing lock diff and intended input names; inspect `follows` and
   shared/transitive dependencies. Avoid touching an already modified lock file if
   preserving the user's changes is uncertain.
2. Check relevant upstream release notes, breaking changes and migration paths.
3. Use the installed Nix version's targeted update syntax (modern Nix:
   `nix flake update INPUT`, after confirming the input name). Never use a broad
   update for a targeted request.
4. Inspect the resulting lock diff; explain expected transitive changes and reject
   unrelated churn. Do not manually invent revisions or hashes.
5. Adapt only necessary consumers, then run pinned evaluation and affected validators.
   If no safe update path exists, report the blocker; do not roll back user edits.

## Review checks

Check option existence and types, merge/override behavior, conditional imports,
architecture constraints, dependency consistency, file ownership, and generated
output consumers. Avoid adding `mkForce`, broad `allowUnfree`, or security exceptions
without a demonstrated need and explicit scope. Keep documentation aligned where a
change alters established usage or architecture.

## Delivery and architecture decisions

Default order: Nixpkgs → upstream-maintained flake → reputable Flatpak → other
reviewed methods (community flake, overlay, local package, other distribution).
Prefer pinned sources and narrow declarative integration. Choose Flatpak earlier
when effective confinement or update provenance is demonstrably better; explain
exceptions. Verify actual app sandbox permissions independently of package format.
Prefer upstream configuration interfaces and portable formats over bespoke wrappers.
Do not add dependencies just to follow trends; document real gains and exit paths.
