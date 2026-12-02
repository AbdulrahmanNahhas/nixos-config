---
name: git-workflow
description: Inspect and organize Git changes, prepare atomic commits, and handle staging, branches or remote synchronization without losing user work. Use for commit review, repository handoff and authorized Git operations.
---

# Git workflow

1. Read repository policy. Inspect status and branch, staged and unstaged diffs separately, relevant untracked files, and recent commit subjects. Never read credentials to check whether they are sensitive; isolate suspect paths and use an established redacting scanner when available.
2. Group changes by purpose. Account for partial staging, renames, untracked dependencies and related tests. Check whether each proposed change makes sense independently. Use explicit files or hunks; never sweep the index or untracked work into a commit.
3. Present intended files, exact diff, proposed message and actual verification. Obtain explicit approval of that exact commit where policy requires it (always on Shadow). Recheck the diff and index immediately before making any change. Stop for renewed approval if the diff changed. If isolation is unsafe or ambiguous, leave the index untouched and explain the blocker.
4. Make only the approved commit. Respect hooks. Verify the commit hash, diff and final status; report unrelated remaining changes. Do not edit source to facilitate a commit.
5. For branches or sync, report the current branch, upstream and divergence before acting. Working-tree changes, remote writes and history changes have separate authorization. Never infer permission to push from permission to commit.

Success means the approved diff is the committed diff and unrelated work keeps its original staging.
