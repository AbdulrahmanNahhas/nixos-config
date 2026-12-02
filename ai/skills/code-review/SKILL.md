---
name: code-review
description: Review proposed code and configuration changes for correctness, security, regressions and missing validation. Use for diffs, pull requests and independent review of agent work.
---

# Code review

Read the intended behavior and project policy. Trace the diff through ordinary entry points, callers, persisted data, permissions, and old inputs. Check at least the failure modes made plausible by the change: retry or concurrent execution, partial mutations, incorrect error handling, unsafe defaults or missing checks. Inspect surrounding code before calling an apparent issue a defect.

Prioritize actionable findings with severity, precise locations, a concrete scenario, impact and a suitable verification. Separate confirmed defects from hypotheses and style preferences. Do not produce exploits or intrusive tests; use defensive inspection and ordinary regression fixtures. Run non-destructive targeted checks when authorized and distinguish observed results from proposed checks.

Remain read-only unless fixes are separately requested. If there are no actionable findings, say so and identify meaningful coverage gaps. Success is an independently inspectable review that helps the owner decide what to fix or accept.
