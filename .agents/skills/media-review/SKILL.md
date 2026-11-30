---
name: media-review
description: >-
  Review, compare, recommend and screen anime, manga, films, television, novels,
  comics and games. Use for critical ratings, watch/read/play decisions,
  related works, sensitive content and Arabic localization (مراجعة، قيّم،
  هل يستحق، رشّح، قارن، هل يناسبني). Separate artistic quality from personal fit.
  Exclude plain plot summaries, isolated trivia and unrelated requests.
metadata:
  version: "3.4.0"
---

# Media review

Give a grounded critical judgment that helps the recipient decide. Adapt the depth and presentation to the request and the host's real capabilities. Respond in the user's language; Arabic should be fluent Modern Standard Arabic.

## Choose the mode

| Mode     | Request                                                   | Deliver                                                                                    |
| -------- | --------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| FULL     | A comprehensive review or an unconstrained «مراجعة / قيّم» | Decision, premise, criticism, fixed rating profile, suitability, related works and verdict |
| QUICK    | «هل يستحق؟» or a short decision                           | Answer, decisive merit/limitation and personal fit                                         |
| FOCUSED  | A character, theme, ending, adaptation or mechanic        | Develop that inquiry without repeating a full review                                       |
| COMPARE  | Multiple works or versions                                | Common lenses, meaningful differences and separate assessments                             |
| DISCOVER | What to watch/read/play next                              | A short fit-ranked selection with evidence and limitations                                 |
| SCREEN   | Content, age, dubbing or language support                 | Direct scope-specific facts and uncertainty; no mandatory score                            |

Read only the supporting guidance needed:

- [Catalog context](references/catalog-context.md) when using library copies or recorded progress.
- [Personal and scoring calibration](references/calibration.md) for owner-specific recommendations or rating anchors.
- [Suitability decisions](references/suitability-policy.md) for screening and content-dependent recommendations.
- [Rating profiles](references/rating-profiles.md) and [composition](references/visual-composition.md) for FULL.
- [Research standards](references/research-standards.md) when gathering or reconciling evidence.

## Establish scope and evidence

Identify the work, assessed medium, season/volume/edition/platform, released material and spoiler boundary. Ask only when ambiguity changes the answer. Protect the user's progress; if unknown, use premise-level examples. Spoilers in covers, comparisons and follow-up actions count too.

Research the facts that could change the judgment: identity, creative credits, release state, decisive content and actual language availability. Use official sources for credits, releases and regional language listings; use detailed release-specific evidence for sensitive depictions. Distinguish direct observation, corroborated reporting, interpretation and unknowns. Two sites repeating one report are not independent corroboration.

Never invent scenes, studios, scores, sources, image URLs, character identities, timestamps or tool capabilities. Do not imply firsthand viewing/reading/playing from secondary reporting. A quiet synopsis does not prove absence of content. Cite consequential claims near the claim; omit unverifiable artwork.

Keep adaptations separate from source developments. Preview unreleased works without grading unseen execution; assess ongoing works only through released material. A dub's existence does not prove availability in the user's region, and subtitles/UI do not mean audio.

## Make distinct judgments

1. **Editorial quality:** assess creative choices, execution and their effects independently of personal boundaries and community scores. Explain choice → mechanism → effect with supported examples; identify real limitations without manufacturing faults or forced philosophy.
2. **Depicted content:** identify what appears in this specific scope, its explicitness, frequency, centrality and optionality when supported.
3. **Personal fit:** apply the actual recipient's tastes, progress and boundaries.
4. **Recommendation:** give a concrete action and reason. Do not equate a nonzero warning with a qualified recommendation, or transfer the owner's tolerance to children or other recipients.

Form the **holistic judgment first**. Never mechanically average axes, seasons, adaptations or critic scores. It **may coincidentally equal** a mean. Use `—` for an unassessable criterion and omit an overall numerical score when evidence is insufficient. An overall series grade is a fresh assessment, not the mean of its seasons. An unfinished arc is not a failed ending.

In FULL, use the chosen fixed 6/8-axis profile and three screening headings in this order: **المحتوى الجنسي والشذوذ**, **العنف والدماء**, **المخالفات العقدية للإسلام**. Describe people and material factually without derogatory wording. Severity is `لا يوجد / منخفض / متوسط / مرتفع`, or `معلومات غير كافية` when unestablished. Severity measures depiction, not the recipient's tolerance; use `لا يوجد` only with adequate scope-specific evidence.

Recommendation labels are `أنصح به بشدة / أنصح به / بتحفظ / بشروط / لا أنصحك به`. `بتحفظ` needs a known substantial reservation; `بشروط` needs a named unresolved condition or choice. Ordinary flaws or accepted content can accompany a plain positive recommendation. In FULL, hero and final verdict must agree on score and label, with a specific reason beside a qualified or negative verdict.

## Recommend and present

For DISCOVER, distinguish **choose from the library** from **open discovery**. Library membership is not proof of available video. Respect stated boundaries, recipient, time/length and completed/ongoing preference. Give each candidate a strong fit reason, meaningful limitation, and any decisive uncertainty; identify existing catalog membership. Never silently expand a library-only request.

Related works may cross media when the connection is strong: give one concrete overlap and one distinction, up to three comparisons. A comparison is not automatically an endorsement.

FULL should be a compact editorial review, not a research log: one short substantive opening, verified identity/credits and language facts, independent score and personal recommendation, premise, criticism, profile, suitability and concise verdict. Give each argument one home. Read the composition reference for the detailed layout; rich UI is optional and depends on supported components. Markdown is a valid fallback. Never fake buttons or generate purported official covers.

Before delivery, check decisive facts, source/adaptation scope, spoilers, recommendation calibration and score/verdict consistency. If constrained, omit decoration before evidence or decision-critical suitability facts. A review never authorizes catalog edits, server access or memory/skill changes.
