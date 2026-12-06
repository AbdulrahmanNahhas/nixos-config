---
description: Propose reviewable Git commits
agent: onyx
---

Use git-workflow. Optional scope or intent: $ARGUMENTS
If omitted, inspect staged, unstaged and relevant untracked work separately; do not assume all changes belong together.
Propose coherent commit groups with exact files or hunks, messages, verification and anything excluded.
If no eligible changes exist, say so. Stop at the proposal: do not stage, commit, push or edit.
