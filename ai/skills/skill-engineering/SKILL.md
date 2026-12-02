---
name: skill-engineering
description: Create, review, validate and improve portable Agent Skills. Use when activation is inaccurate, a workflow repeats, requirements change or an evaluation shows a regression.
---

# Skill engineering

- Identify a reusable workflow and a failure or gap supported by evidence. Check existing skills for the narrowest owner. Keep client settings, general policy and persona out of SKILL.md.
- Use the [Agent Skills specification](https://agentskills.io/specification). Match the directory name to the lowercase skill ID. Write a description with trigger language, scope and useful exclusions. Put the workflow and success criteria in SKILL.md; link directly to focused supporting files. Use deterministic scripts when they replace repeated judgment-free work.
- Define realistic trigger, non-trigger and hard-case prompts. For important workflows compare the same task and model with and without the skill, using inspectable assertions for output, safety, citations and tool use. Track latency, context or cost only when measured. Avoid paid runs without permission.
- Run the repo's static checks and relevant fixture tests. Separate static compliance from behavioral success. Review the diff for unnecessary instructions, duplicated approvals, and unsupported tool claims.
- For improvements: record evidence → choose the owning component → specify expected behavior and a regression case → establish a baseline → make the authorized edit → rerun and compare → record verified outcome and limitations in the owning source. Changes to identity, permissions and governance require a separate decision.

Success means the skill activates on suitable tasks, fails safely, and any claimed improvement has a reproducible check or a clearly stated verification gap.
