# Nix ecosystem availability and delivery

## Establish the target

When available, inspect safe portions of flake.nix, flake.lock, relevant package/module
sources, Nix implementation/version, target architecture and repository package policy.
Resolve follows and transitive input nodes rather than guessing from lock node names.
Do not confuse the running system, registry alias, latest channel and repository pin.
If the target is not known, explicitly qualify pin-level findings as unverified.

## Availability ladder

For each significant candidate determine the strongest verified state:

| State              | Evidence                                                                 |
| ------------------ | ------------------------------------------------------------------------ |
| Upstream exists    | Official source/release and supported platforms                          |
| Packaging proposed | Open or draft package/module PR; not yet integrated                      |
| Merged             | Actual merge commit and target branch                                    |
| Channel available  | Relevant branch/channel contains change; check build status separately   |
| Pin available      | Exact locked revision contains compatible attribute/module               |
| Local alternative  | Reviewed external flake, overlay, package or supported delivery route    |
| Tested             | Explicit evidence of evaluation/build/runtime testing; state which level |

These are evidence labels, not mutually exclusive guarantees. A package can be at a
pin but broken, unsupported, unfree, unavailable for the architecture, or uncached.
Check actual attribute, version, license, meta flags, dependencies and module support.
A binary cache hit is not a runtime compatibility test.

## Research paths

- Package/options search: https://search.nixos.org/ ; Home Manager versioned docs and
  source at https://github.com/nix-community/home-manager ; Nixpkgs source at
  https://github.com/NixOS/nixpkgs and https://nixos.org/manual/nixpkgs/unstable/ .
- Track merged PRs with their actual commits, https://status.nixos.org/ and relevant
  Hydra build results at https://hydra.nixos.org/ . Community tools such as
  https://nixpk.gs/pr-tracker/ and https://repology.org/ are useful leads; verify
  availability at the pin independently.
- Discover upstream flakes, community repositories (including NUR), and official
  distribution routes. Search external registries only when relevant and accessible.
  Check the canonical repo and exact revision rather than trusting a flake listing.
- Use already available trusted local source or read-only remote source inspection.
  `nix search` can evaluate Nix expressions; do not use it on unreviewed remote flakes.
  For trusted pinned local sources, read-only evaluation may be used only if authorized
  by the research scope and known safe; otherwise hand evaluation to engineering.

## Delivery and supply-chain review

Compare Nixpkgs native package/module, maintained upstream flake, reviewed community
flake, scoped overlay/local packaging, and other supported formats such as Flatpak
when relevant. Default order: Nixpkgs → upstream-maintained flakes → reputable Flatpak → other
reviewed routes (including community flakes, overlays or local packaging). Assess
trust, provenance, updates, effective sandbox permissions, reproducibility, disk/build
cost and integration. Deviate when security or fit materially improves; explain why.
Nix build isolation is not runtime app confinement. Verify Flatpak publisher/remote,
app ID, permissions and overrides. A preference is not a security guarantee.

For external flakes review source identity, pinned revision, license, flake inputs and
follows, transitive dependencies, module behavior, overlays, binary caches, trusted
keys and required nixConfig. Never accept unreviewed flake configuration, use an
untrusted cache, or execute a third-party installer just to inspect it. State what
would need review before use. Do not promise an exact installation snippet without
verifying output names and version-specific docs; use clearly marked examples if needed.
