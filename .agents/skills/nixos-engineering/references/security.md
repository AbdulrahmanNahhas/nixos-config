# Security and diagnostics

## Secrets and generated data

- Identify the repository's existing secret-management integration without opening
  decrypted values. Use non-secret metadata, option declarations and public templates.
- Treat live secret-rendered files, credential-bearing environment variables, private
  keys, tokens and sensitive logs as prohibited inputs to this workflow. Do not dump
  environments, broad config trees, or raw evaluated attribute sets.
- Do not place plaintext secrets in Nix source, command arguments, derivation inputs,
  the store, Git, temporary files, or reports. Use existing runtime secret paths and
  appropriate ownership/mode options rather than inventing a new secret mechanism.
- Before evaluation, determine whether candidate sources or generators might embed
  secrets in store paths or diagnostic output. If unsafe or uncertain, stop that step.
- Use private temporary directories for non-secret candidate artifacts. Clean up only
  paths created for this task. If accidental exposure is discovered, stop, do not
  reproduce the value, and tell the operator where the exposure occurred and what requires review.

## Service and networking changes

Review intended exposure, interfaces, firewall rules, authentication, service users,
permissions, persistent data and compatibility with current dependencies. Preserve
least privilege; never disable verification or widen exposure merely to make a test
pass. Do not change boot settings, disk layouts, remote access, firewall policy or
service state on the live host. Declarative edits in these areas require explicit
scope and a clear handoff explaining the potential operational impact.

## Troubleshooting

Separate candidate configuration failures from environmental issues. Prefer targeted
non-mutating checks and version information. Inspect specific logs only if authorized
and known safe; redact diagnostic summaries. Do not run broad secret discovery,
privileged commands, daemon restarts, network reconfiguration, system upgrades or
activation. If a failure requires those actions, give the operator the exact blocker and
propose the smallest appropriate manual next step.

Skill instructions are behavioral guidance, not enforcement. Restrict agent tool
permissions separately; do not grant sudo or access to decrypted secret paths merely
because this skill is installed.

## Runtime isolation and user control

Review app/service permissions, actual effective confinement, filesystem and IPC
access, network, device access, credentials, telemetry and persistent data.
Prefer portal-mediated access and dedicated service accounts or suitable isolation;
choose the least privilege that works. Nix packages do not inherently confine apps;
Flatpak manifests/overrides may grant broad access. Avoid blanket hardening that
breaks required functionality; validate changes rather than assuming more flags
mean more security. For experimental projects, prefer a disposable isolated trial
without real data, secrets or privileged host mounts. Never start trials or apply
live permission overrides without the appropriate runtime authorization.

Prefer local-first data, open protocols and replaceable components. Source-available
or closed components require a scoped rationale and exit plan; do not silently add
required cloud accounts, proprietary APIs or provider-controlled data formats.
