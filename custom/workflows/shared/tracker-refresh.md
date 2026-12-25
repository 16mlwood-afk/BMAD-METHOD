---
name: tracker-refresh
contract_version: 1
description: 'Optional per-project step that regenerates sprint-status.yaml from merged work before an implementation workflow reads it. Opt-in via the bmm config key tracker_refresh_command; unset means no effect. Referenced by dev-story, code-review and sprint-planning.'
---

# Tracker refresh — read a derived tracker, never a hand-typed one

**Why.** A sprint tracker typed by hand drifts from reality (inventory app, 6 Dec 2026: Epic 12 stories still `ready-for-dev` after they merged; the tracker changed once in 613 commits). A project can derive status from merged pull requests instead; this step makes the workflows run that derivation before they read the tracker.

**Opt-in config key.** `tracker_refresh_command` in `{project-root}/_bmad/bmm/config.yaml` (project-scoped). The sync backfills only keys listed in the fork's config defaults and this key is deliberately NOT listed, so an unset key stays unset. Example: `tracker_refresh_command: "npm run bmad:tracker"`.

## The step (first step of every workflow that reads sprint-status.yaml)

1. Read `tracker_refresh_command` from the bmm config. Absent, empty or whitespace: do nothing and continue (today's behaviour).
2. Otherwise run it from `{project-root}`.
3. Exit 0: continue. Any non-zero exit (convention: 3 = tracker is stale): HALT with `tracker could not be refreshed: <command output>`. Never read a stale tracker silently and never fall back to the existing file.

## Writing status when a refresh command is set

With a refresh command set, status comes from merged PRs whose body carries a line `Story: <epic>-<story>` (for example `Story: 12-3`), not from hand edits. The dev agent therefore must put that line in its PR body. A status a workflow writes into sprint-status.yaml is overwritten by the next refresh unless a merged PR says the same thing. Without the key, workflows write status exactly as before.

## Interaction with the sprint-apply gate

This step only runs a project command. It writes no sprint-execution artifact itself and drops no `.sprint-apply-pending.json` marker, so it does not touch the correct-course sprint-apply gate.
