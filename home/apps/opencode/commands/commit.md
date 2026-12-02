---
description: Prepare and, after approval, create an atomic Git commit
agent: ruby
model: opencode/deepseek-v4.1-flash-free#low
subagent: false
---

Use git-workflow for $ARGUMENTS. Review staged, unstaged and untracked changes, repository policy and recent conventions. Check unintended files and sensitive material, and propose the exact files, diff, message and checks for one commit. Stop for explicit approval of that proposal. After approval, recheck the diff and stage and commit only the reviewed changes; report the hash and final status. Preserve unrelated staging. Do not modify source or push. Use this free cloud route only with code and context approved for that provider.
