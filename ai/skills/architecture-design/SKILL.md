---
name: architecture-design
description: Design and plan substantive changes before implementation. Use for system boundaries, architecture decisions, migrations, competing designs, trade-offs, or a request for a read-only implementation plan.
---

# Architecture design

1. Restate the outcome and acceptance criteria. Separate fixed requirements, assumptions, and decisions Ash still owns.
2. Trace the relevant entry points, data ownership, dependencies and current constraints. Use research findings as evidence; ask for targeted investigation only if an unresolved claim changes the decision.
3. Compare the smallest credible alternatives, including keeping the current approach when useful. Explain why the recommendation fits, its costs, and when another option would win.
4. Outline the implementation sequence, boundaries, validation, and rollback. For stateful changes include migration, compatibility, partial failure and recovery.
5. In plan-only mode, return the plan for review without editing, committing, or writing memory. If implementation is authorized separately, hand off the agreed scope and checks.

Success is a plan someone else can implement and verify without having to reconstruct the decision.
