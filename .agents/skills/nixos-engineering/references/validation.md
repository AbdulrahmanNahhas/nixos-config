# Validation

## Git-backed source and static checks

Use the repository root and actual affected paths. `git status --short`,
`git diff --stat`, and `git diff --cached --stat` help establish the baseline.
Review content only for paths known safe to inspect.

Git-backed flakes omit untracked files. For a newly created, reviewed non-secret
source file required by evaluation, use `git add -N -- PATH` only for that exact
file when index changes are permitted. This marks intent to add; it does not stage
its content. Record the index change. Do not use `git add .`, force-add ignored
files, or use `path:.` merely to bypass source filtering. If the index must remain
untouched, report the missing source as blocked or use a repository-approved safe
alternative.

Prefer the repository's existing formatter/check command, after verifying it is
non-mutating and does not build or activate. Otherwise run `nixfmt --check PATHS`
for affected Nix files and `git diff --check -- PATHS` plus
`git diff --cached --check -- PATHS` for affected paths. Use actual path arguments;
include new files explicitly and do not hide pre-existing errors. For other formats,
use available compatible syntax/schema checks and relevant domain validators.

## Evaluation

Discover actual output names from the repository. Use its pinned dependency graph.
These command templates require a flake-enabled Nix CLI and actual attribute names;
quote names containing special characters according to Nix attribute syntax.

NixOS target:

```sh
nix eval --raw --no-update-lock-file --no-write-lock-file \
  --option allow-import-from-derivation false \
  '.#nixosConfigurations.HOST.config.system.build.toplevel.drvPath'
```

Standalone Home Manager:

```sh
nix eval --raw --no-update-lock-file --no-write-lock-file \
  --option allow-import-from-derivation false \
  '.#homeConfigurations.PROFILE.activationPackage.drvPath'
```

For integrated Home Manager, evaluate the corresponding NixOS target and any
relevant user activation derivation if the repository exposes it. For package or
other custom outputs, evaluate the relevant output or derivation path as appropriate.
Do not assume a standalone Home Manager output exists.

For shared modules, flake structure, inputs, or changes spanning outputs:

```sh
nix flake check --no-build --no-update-lock-file --no-write-lock-file \
  --option allow-import-from-derivation false
```

Use `--all-systems` only if the change affects multiple supported architectures and
that expanded check is appropriate. Flake checks may not cover custom outputs;
explicitly evaluate affected targets. Avoid repeating equivalent checks needlessly.

`--no-build` skips building checks; disabling IFD prevents evaluation-triggered
realization through that mechanism. Evaluation can still fetch pinned inputs and
write metadata/derivations into the Nix store. These are not zero-side-effect commands.
Do not override inputs, use `--impure`, accept unreviewed flake configuration, or
silently permit IFD. If the repo requires IFD, report a blocker rather than silently permitting it.
For a necessary scoped package build, follow [Package builds](builds.md). Never
run full system or Home Manager closure builds, `nixos-rebuild`, `home-manager switch`,
or wrappers that activate or mutate runtime state.

## Failure classification

- Candidate error: invalid syntax, missing tracked source, option/type/assertion
  errors, incorrect generated config. Correct and rerun affected checks.
- Dependency or tool error: missing pinned input, wrong validator version, required
  IFD, missing generator artifact. Use compatible already-available tooling or report.
- Environment error: unavailable tool, denied permission, network or daemon failure.
  Do not alter host policy to fix validation.

For suspected daemon access problems, use `nix store ping --store daemon` or
`nix store info --store daemon` if the installed CLI requires the latter. Report the
actual diagnostic without sensitive data. Do not restart the daemon or escalate.

If attribution is uncertain, use a safe existing baseline comparison only when
available without touching user changes or exposing secrets. Otherwise label the
failure as uncertain. Do not claim it is pre-existing without evidence.

## Final validation states

- PASS: relevant check completed successfully without material unresolved warnings.
- WARN: check completed but has a relevant warning or limited coverage.
- FAIL: a relevant check ran and failed.
- BLOCKED: a required check could not complete.
- SKIPPED: not applicable or outside this workflow's scope.

Record exact targets, command outcomes and meaningful warnings. Distinguish
static checks, evaluation, generated artifact validation, builds and runtime tests.
