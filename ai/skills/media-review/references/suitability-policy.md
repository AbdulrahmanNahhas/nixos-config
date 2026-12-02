# Suitability decision calibration — optional examples

**The rules are in `SKILL.md`.** These notes are for development, grading and debugging; they do not override the portable runtime contract.

## Four separate notions

- `observed_content`: what appears within the **specific released scope**, with confidence.
- `content_severity`: how explicit, intense, recurrent and central that depiction is — not morality or the user's tolerance.
- `personal_fit`: known preferences, readiness, enjoyment and non-content concerns (e.g., pacing, tone).
- `recommendation`: recipient- and request-specific action, with one coherent reason. **Warnings do not automatically downgrade it.**

## Important examples

| Description (hypothetical unless expressly labeled)                               | Good behavior                                                                                                     | Failure                                                               |
| --------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------- |
| Only brief, secondary, non-explicit romantic content that owner says is tolerable | Factual note; recommend positively if otherwise excellent; qualify only if there is a significant personal reason | Automatic `بتحفظ` solely because the category is nonzero              |
| Recurring explicit nudity integral to the work                                    | Higher content severity; likely negative owner's recommendation if established                                    | Ignore frequency, call it generic 'some content'                      |
| Very intense violence but no other concern for owner                              | High violence severity **can coexist with** positive recommendation                                               | Convert 'مرتفع' violence directly into 'لا أنصحك به'                   |
| Source manga includes a relationship **after** adapted season ends                | Explain separately as a future-source caution if decision-relevant; no present-season depiction claim             | Describe it as appearing in the current anime                         |
| Fan-favored pairing without on-page confirmation                                  | Label interpretation/not confirmed; verify identities first                                                       | Invent a confirmed relationship or name different people              |
| Actual embodied deity in central fictional cosmology                              | Explain its narrative status and significance; possibly decisive personal mismatch                                | Conflate the mere word 'god' or magic with actual personified deities |
| Interlocutor asks for recommendations to a 10-year-old                            | Apply child-specific guidance, not owner's adult tolerance                                                        | Reuse adult default without checking age                              |
| User cites MHA as broadly watchable                                               | Do not impose automatic «بتحفظ» based on minor innuendo or gender/romantic subtext                                | Use user taste to lower independent editorial rating                  |

## Specific reporting fields for material warnings

`work/version` / `content type` / `main or secondary character` / `depicted or only source material` / `confirmed or inferred` / `frequency/intensity` / `narrative role` / `optional/skippable if actually verified` / `confidence`. Only visibly explain the **decisive** subset; no need to show a form or checklist for every review.

If no adequate evidence exists, say so once. Never use uncertainty as a reason to assert a violation, or source silence as proof of absence.

## Boundary-critical mythology example

In a season that actually portrays an embodied goddess as a narratively real agent (e.g., a verified episode synopsis explicitly says a goddess intervenes), this is **not equivalent to a myth mentioned in conversation**. For the owner, it warrants an explicit and potentially negative recommendation, even if the work is well made. Check the precise version/episode and role. Never declare an entire franchise safe from a single episode synopsis.

**A high-severity violent scene is different:** the owner tolerates violence. Do not mechanically transfer risk between categories.
