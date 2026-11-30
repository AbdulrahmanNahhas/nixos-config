# Catalog context

## Authority and discovery

Nahhasio's PostgreSQL database on the homelab is canonical. The owner's Agents repository retains copies for offline reference; these are intentionally useful even when the server is unavailable. Reading the copies does not authorize a refresh or live access.

When a workspace or the user provides `data/media/snapshots.yaml`, use it to locate the relevant copy and its source/profile contract. Do not assume the skill's install directory contains private data, search unrelated home directories, or depend on a particular agent's memory database. If copies aren't available, say so only when it affects the answer, then use supplied context and appropriate research.

In that repository, `python3 scripts/catalogs/media.py query --title "Frieren"` returns matching records as JSON. `--status not_watched` selects entries recorded as not watched; `--limit 5` bounds output. Commands require the project's declared Python environment. A host may instead read the relevant YAML/Markdown directly. Never require a terminal when the host lacks one.

## Field meanings

- Source/profile/timestamp travel with each result. Current copies use the **family** viewing account; this is not proof that Ash personally watched or enjoyed the work.
- `catalog_score` is Nahhasio's editorial score. It is not a family/personal grade or this review's independent score.
- Recorded progress counts released units represented by the snapshot. Work-level counts can mean episodes, films, specials or seasons; preserve that meaning, rather than comparing unlike counts.
- Catalog membership is not ownership, installed video, licensing or current streaming availability. An upcoming snapshot entry is not evidence of current release status.
- Missing progress is unknown, not zero. Missing IDs remain absent; title/year matches are lookup candidates, not authority to merge work identities.
- Existing copies may overlap by category. Do not combine their progress or mistake two matching rows for separate installments.

## Recommendation intent

**From the library:** select only supplied catalog candidates, identify the family profile and meaningful snapshot uncertainty, and research suitability/current availability separately. If no candidate meets the constraints, explain that before offering an explicitly labeled outside-library alternative.

**Open discovery:** candidates may be outside the catalog; identify known membership without excluding a work solely because the family has recorded it as watched. Ask about Ash's own progress only if it changes the recommendation.

Do not imply a fresh server read. Preserve copied files during ordinary reviews. A newly researched correction or personal reaction belongs in the reply unless a separate edit is requested; it must not silently overwrite the snapshot or propagate to PostgreSQL.
