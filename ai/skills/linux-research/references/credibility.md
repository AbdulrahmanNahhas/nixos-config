# Project credibility and development health

Favor genuinely maintained projects over attractive but shallow announcements.
AI-assisted code and solo development are neither disqualifiers nor quality proof.
Do not assert that a project is vibe-coded or AI-generated without direct evidence.
Judge implementation, engineering process, maintainer track record and actual use.

## Collect proportionate evidence

For consequential recommendations inspect, where publicly available:

- Canonical repository and original history: project age, forks, imported history,
  archive status and relevant release branches. Repo creation date alone is weak.
- Activity over 30/90/365 days where useful: representative meaningful changes,
  feature delivery, fixes, reviews, issue response and releases. Exclude bot-only
  dependency bumps, formatting noise, generated commits and automated mirrors.
  Inspect sample diffs and dates rather than relying on aggregate commit counts.
- Maintainer credibility: attributable contributions to related projects, past
  maintained releases, expertise and follow-through. Do not infer private identity
  or substitute fame, employer, or follower count for evidence.
- Technical substance: actual implemented core features versus mockups or TODOs;
  coherent architecture, dependency hygiene, error handling, tests/CI results,
  documentation and build/release reproducibility. Inspect representative source
  rather than claiming a full audit. A successful CI badge alone is insufficient.
- Maintenance: issue/PR responsiveness, handling of regressions, release cadence
  appropriate to maturity, packaging, active contributors and bus factor. Separate
  core contributors from one-off edits and bots. Identify practical succession risk.
- Adoption: downstream packages, integrations, credible independent usage and
  feedback. Stars, forks, download counts and social hype are weak signals alone.
- Provenance: release artifacts, source/license, ownership changes, security policy,
  incident response and suspicious discrepancies. Avoid unverified allegations.

## Interpret maturity and confidence independently

Maturity: concept / prototype / alpha / beta / stable / maintenance / archived
(use upstream labels with qualification if necessary).
Credibility: strong / credible / unproven / concerning, with reasons.
Confidence: high / medium / low, tied to evidence coverage and recency.

A three-month-old project with only a few superficial updates and no credible
maintainer or technical evidence is normally Track (low confidence) or Hold if
its risks are material. Do not pad a recommended shortlist with such projects.
A new project with substantive implementation and a known maintainer's verified
history, or a capable new maintainer's demonstrated work, can merit Trial despite
its age. A mature stable tool may need few changes; evaluate maintenance needs
and responsiveness instead of using an arbitrary inactivity cutoff. For privileged
components, security-sensitive services and irreplaceable data, require much more
than maintainer reputation or excitement before recommending Adopt.

If there is no meaningful evidence of activity, say what was checked and what was
unavailable. Distinguish an unproven project from one demonstrably abandoned.
For each Track candidate name a concrete trigger (e.g. working release, completed
core functionality, sustained maintenance, packaging, permissions improvement).

Useful methodological source: https://www.chaoss.community/kb/metrics-model-starter-project-health/
