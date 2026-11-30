# Scoped package builds

Builds are authorized only as part of a scoped engineering task, not research or a
review-only request. This includes a package and its required dependencies, a
reviewed package-level test or a validator needed for the candidate. Do not build
full system closures, Home Manager activation packages, whole-system VM tests or
arbitrary sets of flake checks. No installation, activation or execution against
real data follows automatically from realization.

## Before building

- Discover the actual target attribute, Nix CLI/version, architecture, derivation
  and pinned dependency graph. Review source origin, relevant build expressions,
  patches, dependencies, builders and test behavior. Assess remote builders and
  caches against existing trust policy. Never evaluate or build unreviewed code.
- Confirm effective sandbox policy through targeted non-secret inspection of
  repository and available trusted daemon information. Client options alone do
  not prove daemon enforcement; if sandboxing or remote-builder trust cannot be
  established, block the build. Do not dump complete Nix configuration (tokens
  may be present). Never broaden trusted-users, sandbox-paths or trusted keys.
- Recognize sandbox exceptions: fixed-output fetchers can access networks; some
  derivations request relaxed isolation. Review such exceptions; do not pass
  secrets or accept unsandboxed execution. Nix build sandboxing is not a runtime
  application sandbox or proof of supply-chain integrity.
- Estimate cost using reviewed dry-run/plan if supported; check expected disk,
  downloads and compilation effort. Use reasonable resource bounds and ask if
  unusually expensive or crossing the authorized scope. Do not change daemon
  settings. A dry run may still fetch/evaluate inputs and write store metadata.

## Command patterns

For a reviewed pinned package output, adapting to actual version and attributes:

```sh
nix build --dry-run --no-link --no-update-lock-file --no-write-lock-file \
  --option allow-import-from-derivation false '.#packages.SYSTEM.PACKAGE'
nix build --no-link --no-update-lock-file --no-write-lock-file \
  --option allow-import-from-derivation false '.#packages.SYSTEM.PACKAGE'
```

Use repository-defined trusted package build commands when appropriate. Prefer
no result symlink, no profile mutation and no arbitrary input override. Some
repositories expose packages only through a host's package set; discover a
reviewed scoped entry point, not a guessed attribute. Do not create a system
closure just to access one package. Default to no IFD; if IFD is needed report
and request a specifically scoped decision, not silently relax it.

## Evidence

Report target/revision, whether realization used substitutes or local compilation
when known, test scope, result and warnings. A cache hit is realization, not local
compilation or independently executed tests. A successful derivation does not
prove desktop behavior or device compatibility. Package-level tests may run
inside reviewed isolation; runtime experiments need separate scope, disposable
state and verified isolation. No live app launch by default.
