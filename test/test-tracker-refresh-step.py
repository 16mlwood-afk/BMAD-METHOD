#!/usr/bin/env python3
"""Pins the opt-in tracker-refresh first step in the fork's sprint-status readers.

Expected behaviour (owner approval 6 Dec 2026, ask OA-20261206-011): if the bmm config key
tracker_refresh_command is set, run it from the project root; exit 0 continues, any non-zero
(3 = stale) HALTs with "tracker could not be refreshed: <output>"; unset does nothing.
Where a workflow writes status, it must say status comes from merged PRs carrying a
`Story: <epic>-<story>` line. These are prose workflows, so the test checks the text each
agent will follow.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent / "custom" / "workflows"
IMPL = ROOT / "4-implementation"

# file -> must also carry the Story: PR-body note (it writes a status)
FILES = {
    IMPL / "dev-story" / "workflow.md": True,
    IMPL / "code-review" / "instructions.xml": True,
    IMPL / "sprint-planning" / "instructions.md": True,
    IMPL / "create-story" / "instructions.xml": True,
    IMPL / "sprint-status" / "instructions.md": True,
    # old-style command pair (workflow.yaml + instructions.xml); workflow.md above is the skills port source
    IMPL / "dev-story" / "instructions.xml": True,
}

# These five must ship from the fork lane (SYNC_DIRS), never be reference-synced from a project.
LANE_DIRS = ["code-review", "sprint-planning", "create-story", "dev-story", "sprint-status"]

REQUIRED = [
    "tracker_refresh_command",
    "absent or empty, do nothing",
    "Exit 0",
    "non-zero",
    "tracker could not be refreshed",
    "Never read a stale tracker silently",
]
STORY_NOTE = "Story: "

failures = []
for path, writes in FILES.items():
    text = path.read_text()
    for needle in REQUIRED:
        if needle not in text:
            failures.append(f"{path.relative_to(ROOT)}: missing '{needle}'")
    if writes and STORY_NOTE not in text:
        failures.append(f"{path.relative_to(ROOT)}: missing the 'Story: ' PR-body note")

sync = (ROOT.parent.parent / "sync-bmad-workflows.sh").read_text()


def array_body(name):
    start = sync.index(name + "=(")
    return sync[start : sync.index("\n)", start)]


sync_dirs = array_body("SYNC_DIRS")
upstream_dirs = array_body("UPSTREAM_WORKFLOW_DIRS")
for d in LANE_DIRS:
    entry = f'"4-implementation/{d}"'
    code_in_sync = [l for l in sync_dirs.splitlines() if entry in l and not l.lstrip().startswith("#")]
    code_in_upstream = [l for l in upstream_dirs.splitlines() if entry in l and not l.lstrip().startswith("#")]
    if not code_in_sync:
        failures.append(f"sync-bmad-workflows.sh: {d} not in SYNC_DIRS")
    if code_in_upstream:
        failures.append(f"sync-bmad-workflows.sh: {d} still in UPSTREAM_WORKFLOW_DIRS (would clobber the fork copy)")
for d in ("dev-story",):
    for f in ("workflow.yaml", "instructions.xml"):
        if not (IMPL / d / f).exists():
            failures.append(f"{d}/{f} missing (old-style command needs it)")

shared = ROOT / "shared" / "tracker-refresh.md"
if not shared.exists():
    failures.append("shared/tracker-refresh.md missing")

if failures:
    print("FAIL")
    for f in failures:
        print("  " + f)
    sys.exit(1)
print(f"ok: {len(FILES)} workflows carry the tracker-refresh step")
