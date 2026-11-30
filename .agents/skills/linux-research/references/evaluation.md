# Evaluation and adoption decisions

## Select criteria relevant to the task

First identify hard requirements (architecture, mandatory functionality, license or
security policy, target protocols, data compatibility, delivery constraints). Mark
unknown hard requirements as unknown, not satisfied. Then compare preferences:

- Technical design: architecture, dependencies, language, protocol standards,
  isolation, resource model, integration boundaries and extensibility.
- Quality: actual functionality, accessibility, usability and UI consistency,
  performance and resource usage where measured, limitations and regressions.
- Project health: release cadence appropriate to maturity, meaningful commits,
  maintainers/contributors, governance, issue response, bus factor and licensing.
- Security/privacy: threat model, permissions, telemetry, vulnerability handling,
  update provenance, audit evidence, dependency risk and default exposure.
- Nix fit: package/module availability at pin, external inputs, reproducibility,
  declarative configuration, platform support and maintenance burden.
- Adoption cost: migration, conflicts, configuration portability, data ownership,
  rollback, support, learning curve and operational overhead.
- Direction: documented roadmap and shipped work; distinguish expected from speculative.

Use qualitative judgments with evidence unless the user requests numerical scoring.
If using scores, disclose weights and unknowns; never assign false precision. For
benchmarks report test hardware, version, workload, methodology and comparability.
Do not assume a modern stack, language, UI or a large star count is inherently superior.

## Disposition

- Adopt: strong fit and sufficiently verified maturity/availability for the next
  integration step; not a claim of local acceptance testing.
- Trial: useful candidate with a bounded, reversible evaluation plan.
- Track: promising but missing a feature, release, package, support or evidence;
  name the concrete adoption trigger.
- Hold: relevant but material compatibility, security or migration uncertainty remains.
- Reject: fails a requirement or is not worth the tradeoff for the stated use case.

Keep the existing solution as a baseline when relevant; staying with it is a valid
recommendation. For predictions state a conditional outlook, not an invented date.

## Handoff template (for substantial research)

- Candidate: canonical upstream URL, exact release/revision, status and check date.
- Why: relevant gains versus existing system and significant tradeoffs.
- Availability: package attribute/module or external source, target pin evidence,
  supported architecture and unknowns.
- Risks: dependencies, trust, permissions, data migration and conflicts.
- Next step: adoption disposition and a safe trial or migration plan, with evidence
  links. Engineering must verify implementation against the actual target.

For a watchlist, include previous and current state, confirmed changes, adoption
trigger and source links. Maintain an existing relevant watchlist under [Learning](learning.md) when durable
verified findings warrant it. Do not create a scheduling task or imply monitoring.

## Default decision gates

Apply [Credibility](credibility.md) and [Sovereignty](sovereignty.md) for material
recommendations. Keep experimental discovery broad but adoption selective. Unknown
critical permissions, provenance or data exit path must not be treated as passed.
Strong maintainer history can justify a bounded trial, not privileged trust. Report
maturity, credibility, evidence confidence and disposition independently. A low-
confidence candidate should not outrank a verified baseline just for novelty.
