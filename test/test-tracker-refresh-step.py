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
}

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

shared = ROOT / "shared" / "tracker-refresh.md"
if not shared.exists():
    failures.append("shared/tracker-refresh.md missing")

if failures:
    print("FAIL")
    for f in failures:
        print("  " + f)
    sys.exit(1)
print(f"ok: {len(FILES)} workflows carry the tracker-refresh step")
