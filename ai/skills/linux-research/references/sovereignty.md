# Security, privacy and digital sovereignty

Assess freedom to use, replace, migrate and continue using a technology without
unnecessary dependency on any provider. Do not confuse visible code with open
source, self-hosting with security, or a sandbox label with effective isolation.

## License and control

- Read the actual license(s) for client, server and relevant components at the
  revision. Distinguish OSI open source, source-available/restricted, mixed/open-core,
  proprietary and unknown. Public code without a license is not permission to
  redistribute or modify. Verify rights to fork, modify, redistribute and self-host.
- Identify required accounts, hosted services, proprietary APIs, paid endpoints,
  activation, update dependencies and online-only functions. Separate optional
  integrations from hard dependencies. Identify what fails if a provider exits,
  changes terms, suspends access or raises prices.
- Check local storage, readable/documented formats, export/import fidelity (including
  metadata, attachments and settings), backups, restore and alternate clients or
  providers. Prefer open protocols, interchangeable backends and local ownership.
  Do not claim portability or self-hostability just because the client is open.
- A proprietary or source-available exception is acceptable when benefits outweigh
  restrictions and a realistic exit path exists. Document residual lock-in and
  offline functionality; never present restrictions as open-source freedoms.

## Privacy and isolation

Review documented and observed data flows separately: telemetry opt-in/out,
account requirement, remote sync, network destinations, encryption and key control,
retention and third-party processors. Missing evidence means unknown, not private.
Assess actual sandbox manifests and overrides, filesystem scope, writable paths,
network, D-Bus/IPC, display protocols, devices, credentials, portals and privilege.
Prefer least privilege; distinguish app confinement from build isolation. Native
Nix packages are not automatically sandboxed at runtime. Flatpak's effective
permissions can be broad. A container does not necessarily isolate a desktop app
or a hostile workload; choose a threat-model-appropriate boundary.

For experimental code prefer a disposable VM or appropriately isolated environment
with no host secrets, real home directory, sensitive data, privileged sockets or
unnecessary network access. Do not launch experiments from research; hand off a
reviewed plan. No real personal data should be needed to establish basic viability.

## Decision evidence

For consequential comparisons explicitly state license, data ownership/export,
provider dependencies, sandbox scope, update provenance and remaining risks.
Treat open standards and a credible migration path as material advantages even
when an alternative has fewer features. Never invent a security audit or rank
vendors solely by marketing, country, or corporate size.

Reference: https://docs.flatpak.org/en/latest/sandbox-permissions.html
