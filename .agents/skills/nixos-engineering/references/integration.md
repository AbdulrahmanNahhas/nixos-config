# Component integration and validation

Use for compositors, desktop shells, panels, launchers, display managers, terminals,
fonts, themes, audio, GPU, peripherals, power management, managed application files,
services and other integrations. The method is independent of any named project.

## Discover the integration graph

- Trace Nix modules and package selection to exact component versions, config sources,
  generated files, runtime consumers and mutable application state. Check whether the
  system or user configuration owns each resource.
- Determine format, schema, include/merge order, paths, generator inputs and expected
  outputs. Inspect only safe source files. Detect competing writers, duplicate
  bindings, missing paths, architecture and protocol/driver compatibility.
- Verify the candidate version's native validator and syntax from repository scripts,
  pinned source or version-matched CLI documentation. Do not guess `validate`,
  `check`, or `--dry-run` behavior. Confirm it does not launch or reload the program,
  write live files, access secrets or execute untrusted code before invoking it.

## Validate the candidate

1. Prefer existing audited non-mutating checks. Validate every affected configuration
   format with the narrowest adequate check; native schema/semantic checks are stronger
   than generic parsing. If a tool is unavailable, use a safe weaker check and report
   precisely what remains blocked. Do not install software just to validate. A reviewed pinned validator package
   may be realized under [Package builds](builds.md) and invoked with safe explicit
   candidate paths when its execution has been reviewed.
2. Use explicit paths; avoid defaults that read a live configuration. If necessary,
   create a private scratch directory with `mktemp -d` and preserve the complete
   include tree, names, ordering and expected relative paths. Check symlinks and
   absolute includes before access. Do not copy broad live config directories.
3. Use safely generated candidate artifacts when possible; scoped reviewed package
   builds are allowed under the build gate, never unreviewed code execution. Reuse existing generated files only when known non-secret and
   proven compatible with the candidate. Never replace missing includes with empty
   files to make a check pass. Mark stale or missing artifacts as limited/blocked.
4. Inspect exit status and warnings: unknown keys, deprecations and silently ignored
   settings matter. Do not claim full semantic validation from parsing alone.
5. Clean only temporary paths created for this task. Do not change live configuration.

## Hardware and runtime-sensitive changes

Confirm target architecture, kernel/driver compatibility, protocol, device/session
ownership and prerequisites from safe repository metadata or authorized diagnostics.
The agent host may not have the same GPU, display, peripherals or kernel. Report
runtime-only checks (session startup, suspend, visual behavior, latency, audio, GPU,
service health, device access) separately for the operator. Never simulate measured
performance or infer compatibility solely from successful evaluation.

## Repository-specific recipes

Use a maintained validator inventory if present. It may record exact commands,
source roots, generated artifacts, safety constraints and known limitations. Recheck
its applicability whenever a component is replaced. A removed component must not
trigger a validation step. Do not assume all TOML or KDL tools share CLI semantics.
