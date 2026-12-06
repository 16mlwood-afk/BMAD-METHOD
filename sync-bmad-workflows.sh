#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SCRIPT_DIR/custom/workflows"
SKILLS_SOURCE="$SCRIPT_DIR/custom/skills"
SCRIPTS_SOURCE="$SCRIPT_DIR/custom/scripts"
GITHOOKS_SOURCE="$SCRIPT_DIR/custom/githooks"
CLAUDE_HOOKS_SOURCE="$SCRIPT_DIR/custom/hooks"
AGENTS_SOURCE="$SCRIPT_DIR/custom/agents"
HOOKS_SRC="$SCRIPT_DIR/src/modules/bmm/_module-installer/assets/hooks.json"
WORKTREE_INCLUDE_SRC="$SCRIPT_DIR/src/modules/bmm/_module-installer/assets/worktreeinclude.template"
CONFIG_DEFAULTS_SRC="$SCRIPT_DIR/src/modules/bmm/_module-installer/assets/config-defaults.yaml"
CLAUDEMD_TEMPLATE="$SCRIPT_DIR/src/modules/bmm/_module-installer/assets/CLAUDE.md.template"
CLAUDEMD_SYNC="$SCRIPT_DIR/sync-claudemd-sections.py"
# Overridable so the target loop can be EXECUTED in a test against a throwaway project
# instead of only parsed. Every distributor defect on 2026-08-31 was a runtime path — an
# unbound variable in the loop, a flag-conditional refresh that never fired, a blanket
# stage — and none was reachable by `bash -n` or by any check that stops at the real
# fourteen targets. A distributor with no way to run one disposable target once is a
# distributor whose loop body is untested by construction.
TARGETS_FILE="${BMAD_TARGETS_FILE:-$HOME/.bmad-targets}"
REFERENCE_FILE="$HOME/.bmad-reference"
CHECK_ONLY=false
FORCE=false
PULL_TARGET=""
WORKTREE_TARGET=""
REAP_ONLY=false
REAP_PATH=""
ONLY_TARGET=""
COMMIT_SYNCED=false
ALLOW_UNCLEAN_SOURCE=false
SOURCE_BRANCH=""
SOURCE_REV=""

usage() {
  echo "Usage: $0 [--check] [--force] [--only <path>] [--pull <path> | --worktree <path> | --reap [<path>]]"
  echo ""
  echo "  (no args)       Sync source → all targets (aborts if targets have local-only content)"
  echo "                  Includes automatic stale-worktree reap on each target."
  echo "  --check         Report drift without modifying anything"
  echo "  --force         Sync even if targets have local-only content (DESTRUCTIVE)"
  echo "  --commit        After writing, scoped-commit the synced BMAD paths in each project"
  echo "  --allow-unclean-source  Sync anyway when the FORK worktree is dirty, or when it is"
  echo "                  not on the canonical `custom` branch. Both are refused by default"
  echo "                  because the sync reads the working tree, not a commit."
  echo "                  (_bmad/, .claude/skills/, .claude/commands/bmad/, CLAUDE.md) so the"
  echo "                  sync has a real done-state instead of leaving a dirty tree"
  echo "  --only PATH     Sync just ONE project; skip all others. Accepts its basename, its"
  echo "                  root, or its _bmad/bmm/workflows path. REFUSES (non-zero) when the"
  echo "                  selector matches no registered target, or when a basename is"
  echo "                  ambiguous -- selecting nothing is never reported as success."
  echo "  --pull PATH     Pull changes from a project back to the source of truth"
  echo "  --worktree PATH Sync custom workflow dirs + skills into a single worktree path"
  echo "                  (minimal — no hooks/commands/CLAUDE.md; git-tracked files propagate via checkout)"
  echo "  --reap [PATH]   Remove stale worktrees (merged on origin/main + clean working tree)."
  echo "                  Without PATH: reaps all targets. With PATH: reaps that project only."
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --check) CHECK_ONLY=true; shift ;;
    --force) FORCE=true; shift ;;
    --commit) COMMIT_SYNCED=true; shift ;;
    --allow-unclean-source) ALLOW_UNCLEAN_SOURCE=true; shift ;;
    --pull)
      [[ -z "${2:-}" ]] && { echo "ERROR: --pull requires a path argument"; usage; }
      PULL_TARGET="$2"; shift 2 ;;
    --worktree)
      [[ -z "${2:-}" ]] && { echo "ERROR: --worktree requires a path argument"; usage; }
      WORKTREE_TARGET="$2"; shift 2 ;;
    --reap)
      REAP_ONLY=true
      # Optional path argument
      if [[ -n "${2:-}" && "${2:0:1}" != "-" ]]; then
        REAP_PATH="$2"; shift 2
      else
        shift
      fi ;;
    --only)
      [[ -z "${2:-}" ]] && { echo "ERROR: --only requires a project path argument"; usage; }
      ONLY_TARGET="$2"; shift 2 ;;
    -h|--help) usage ;;
    *) echo "ERROR: Unknown argument: $1"; usage ;;
  esac
done

# Normalize --only to a project root (accept either the root or its workflows path).
if [[ -n "$ONLY_TARGET" ]]; then
  ONLY_TARGET="${ONLY_TARGET%/}"
  ONLY_TARGET="${ONLY_TARGET%/_bmad/bmm/workflows}"
fi

# Dependency checks
for cmd in rsync jq shasum; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "ERROR: $cmd is required but not installed."
    exit 1
  fi
done

# ---------------------------------------------------------------------------
# FORK-SOURCE GATE (fork-gap 2026-07-05 part c, widened by FG-2026-08-31-04).
#
# The sync reads the fork WORKING TREE, not a commit. The original guard reasoned
# about HEAD and counted unpushed COMMITS, so the two halves disagreed about what
# "the source" even is, and everything in the gap shipped in silence:
#   * uncommitted edits under custom/ or src/modules/ were distributed to every
#     target while existing nowhere in git (observed 2026-08-31: two substantive
#     fork changes reached inbound-flow this way);
#   * whatever branch happened to be checked out became the source of truth, with
#     no mention that it was not custom (observed the same day: a feature branch
#     20 commits off custom).
# So the gate now checks the tree the rsync actually reads, names the exact
# revision it is distributing, and REFUSES both conditions by default.
#
# Refuse, do not warn: a warning here is read as noise precisely because a fork
# checkout is dirty most of the time. --allow-unclean-source is the deliberate exit.
# --check stays read-only and only reports.
#
# The unpushed-commits check keys on the FORK remote (myfork/<branch>), NOT
# @{upstream} — custom tracks the bmad-code-org upstream, so @{upstream}..HEAD is
# always ~600 commits and would fire on every sync = ignore-training noise.
CANONICAL_SOURCE_BRANCH="custom"
# Paths the fan-out actually reads. Dirt anywhere else in the fork is irrelevant
# to what gets distributed and must not block a sync.
SOURCE_READ_PATHS=(custom src/modules)

fork_source_gate() {
  SOURCE_BRANCH=$(git -C "$SCRIPT_DIR" branch --show-current 2>/dev/null || echo "(detached)")
  SOURCE_REV=$(git -C "$SCRIPT_DIR" rev-parse HEAD 2>/dev/null || echo "(unknown)")
  local short_rev subject dirty refuse=0
  short_rev="${SOURCE_REV:0:12}"
  subject=$(git -C "$SCRIPT_DIR" log -1 --format=%s 2>/dev/null | cut -c1-64)

  echo "SOURCE ${SOURCE_BRANCH} @ ${short_rev} — ${subject}"

  dirty=$(git -C "$SCRIPT_DIR" status --porcelain -- "${SOURCE_READ_PATHS[@]}" 2>/dev/null || true)
  if [[ -n "$dirty" ]]; then
    echo "  ⛔ the fork worktree is DIRTY in the paths this sync reads:"
    echo "$dirty" | sed 's/^/       /'
    echo "     The rsync copies the working tree, so these would be distributed to every"
    echo "     target while existing nowhere in git. Commit them, or re-run with"
    echo "     --allow-unclean-source to distribute them deliberately."
    refuse=1
  fi

  if [[ "$SOURCE_BRANCH" != "$CANONICAL_SOURCE_BRANCH" ]]; then
    local ahead behind
    ahead=$(git -C "$SCRIPT_DIR" rev-list --count "${CANONICAL_SOURCE_BRANCH}..HEAD" 2>/dev/null || echo "?")
    behind=$(git -C "$SCRIPT_DIR" rev-list --count "HEAD..${CANONICAL_SOURCE_BRANCH}" 2>/dev/null || echo "?")
    echo "  ⛔ source branch is ${SOURCE_BRANCH}, not the canonical ${CANONICAL_SOURCE_BRANCH}"
    echo "     (${ahead} ahead of / ${behind} behind ${CANONICAL_SOURCE_BRANCH})."
    echo "     Every target would take its workflows from a branch that is not the one the"
    echo "     fork treats as canonical. Merge it into ${CANONICAL_SOURCE_BRANCH} and check that"
    echo "     out, or re-run with --allow-unclean-source to distribute this branch anyway."
    refuse=1
  fi

  local fork_ref="myfork/${SOURCE_BRANCH}"
  if git -C "$SCRIPT_DIR" rev-parse --verify --quiet "$fork_ref" >/dev/null 2>&1; then
    local fork_ahead
    fork_ahead=$(git -C "$SCRIPT_DIR" rev-list --count "${fork_ref}..HEAD" 2>/dev/null || echo 0)
    if [[ "${fork_ahead:-0}" -gt 0 ]]; then
      echo "  ⚠  ${fork_ahead} commit(s) ahead of ${fork_ref} (unpushed). Committed, so"
      echo "     recoverable from this checkout only. Recommend: git push myfork ${SOURCE_BRANCH}"
    fi
  fi

  if [[ "$refuse" == "1" ]]; then
    if $ALLOW_UNCLEAN_SOURCE; then
      echo "  → --allow-unclean-source given; distributing this source anyway."
      echo ""
      return 0
    fi
    if $CHECK_ONLY; then
      echo "  → --check is read-only; reporting without refusing."
      echo ""
      return 0
    fi
    echo ""
    echo "REFUSED: nothing was written. Fix the source, or pass --allow-unclean-source."
    exit 1
  fi
  echo ""
}

if [[ -z "$PULL_TARGET" && -z "$WORKTREE_TARGET" ]] && ! $REAP_ONLY; then
  fork_source_gate
fi

SYNC_DIRS=(
  "implement"
  "verify"
  "design"
  "meta"
  "shared"
  "4-implementation/code-review"
  "4-implementation/create-story"    # fork-customized 2026-12-06: opt-in tracker_refresh_command first step (STD shared/tracker-refresh.md); promoted OUT of UPSTREAM_WORKFLOW_DIRS.
  "4-implementation/dev-story"       # fork-customized 2026-12-06: same step in the old-style workflow.yaml + instructions.xml pair (workflow.md beside them is the skills-native port source).
  "4-implementation/sprint-status"   # fork-customized 2026-12-06: same step, runs before every mode.
  "4-implementation/sprint-planning"  # fork-customized 2026-07-11: adds an incremental --epic mode (promoted OUT of UPSTREAM_WORKFLOW_DIRS below). workflow.yaml format (no workflow.md) → the skills-native porter skips it by design; it ships via the _bmad/bmm/workflows tree that skills-native projects also read.
)

# Legacy subpaths that have been moved or removed in the canonical source.
# Listed as <sync-dir>/<leaf-name>. The sync workflow:
#   1. Treats these as already-migrated for the local-only block check
#      (otherwise every project that still has the legacy copy would block).
#   2. Removes them from each target during the migration step before rsync
#      writes the new canonical location.
LEGACY_SUBPATHS_TO_REMOVE=(
  "design/apply-design-policy-change"  # moved to meta/apply-design-policy-change
)

# BMAD-managed paths the destructive rsync -a --delete fan-out overwrites in each target.
# Used by the deterministic skip-if-dirty guard (fork-gap 2026-07-10): uncommitted TRACKED
# modifications in any of these signal a peer session mid-edit → refuse that target unless
# --force. (Untracked local-only content is handled separately by classify_local_only + the
# manifest; that is why the guard uses --untracked-files=no.)
BMAD_MANAGED_GIT_PATHS=(
  "_bmad/bmm/workflows"
  "_bmad/bmm/agents"
  "_bmad/bmad-shared"
  ".claude/commands/bmad"
  ".claude/skills"
)

# Uncommitted TRACKED modifications in a target's BMAD-managed paths ("" if clean or non-git).
# The single deterministic predicate behind the skip-if-dirty guard (both --check preview and
# the sync-mode refusal call it), so the two paths can never diverge. Regression-locked by
# test/test-sync-skip-if-dirty.sh.
bmad_managed_dirty() {
  local project_root="$1"
  git -C "$project_root" rev-parse --is-inside-work-tree &>/dev/null || return 0
  git -C "$project_root" status --porcelain --untracked-files=no -- "${BMAD_MANAGED_GIT_PATHS[@]}" 2>/dev/null || true
}

# LAYOUT-AGNOSTIC skip-if-dirty gate (fork-gap 2026-07-20). Returns 0 when the target must be
# BLOCKED (message already printed), 1 when it may proceed.
#
# Why this is a function called once per target rather than inline in a write path: BOTH delivery
# paths run a destructive `rsync -a --delete` over BMAD-managed paths — the old-layout fan-out AND
# `deliver_skills_layout_project` (the v6.8 dual-layout addition). The guard was originally written
# inline in the old-layout path only (fork-gap 2026-07-10), so when the skills-layout path was added
# beside it, it silently inherited NO guard: the single skills-layout target could be clobbered while
# every old-layout target was correctly refused, and `--check` advertised a guard that path did not
# enforce. Observed live 2026-07-20 (cash-recovery synced with 17 dirty managed files; harmless only
# because they happened to be byte-identical to the freshly-generated ports). Keeping the decision
# HERE — before layout dispatch — is what stops a future THIRD delivery path from opting out by
# omission. Do not re-inline it.
#
# --force remains the ONLY override, and it applies uniformly to both paths.
bmad_target_blocked_dirty() {
  local project_root="$1" project="$2" dirty_managed
  $FORCE && return 1
  dirty_managed="$(bmad_managed_dirty "$project_root")"
  [[ -z "$dirty_managed" ]] && return 1
  echo "BLOCK $project — uncommitted TRACKED changes in BMAD-managed paths (a peer session may be mid-edit; --delete would clobber them):"
  echo "$dirty_managed" | sed 's/^/    /'
  echo "  Resolve (pick one):"
  echo "    • Commit them (often an uncommitted prior sync):  git -C $project_root commit -- ${BMAD_MANAGED_GIT_PATHS[*]}   (or re-run sync with --commit)"
  echo "    • Override (DESTRUCTIVE — overwrites the edits):   $0 --force"
  return 0
}

# ===========================================================================
# WHERE THE FORK WIRES ITS HOOKS — see docs/hooks-registry.md
#
# HOOKS go into the project TRACKED .claude/settings.json (JQ_MERGE, below).
# PERMISSIONS and the MCP auto-enable flag stay in the gitignored
# .claude/settings.local.json (JQ_LOCAL, below), which also DEMOTES any
# fork-owned hook it still carries from the days when both lived there.
#
# WHY THE SPLIT, 2026-09-21. Until now every hook this fork ships was written
# as inline shell into settings.local.json, which is gitignored in every
# target. Three costs, all measured:
#   - a guard existed only on the machine that synced it: a fresh clone, a new
#     device or another contributor got a repo that LOOKED guarded and was not;
#   - nothing was reviewable. A 3,164-character inline blob does not appear in
#     any diff, cannot be unit-tested, and a hook could claim in its own header
#     to be wired while the settings said otherwise;
#   - the project could not see its own guards, so 32 hooks were authored
#     locally in one repo with no channel back into the fork.
# A script reference in a tracked file is diffable, survives a clone, and the
# .py behind it has golden cases. settings.local.json keeps its proper job.
#
# WHY PERMISSIONS MUST NOT FOLLOW. The template ships
# permissions.defaultMode = bypassPermissions and enableAllProjectMcpServers =
# true. Those are per-machine TRUST decisions. Committing them into fourteen
# tracked repositories would be a security-posture change wearing the clothes
# of a refactor, so the split is a boundary and not a tidy-up.
#
# HOOK ARRAYS CONCATENATE ACROSS THE TWO FILES. Claude Code merges list keys
# rather than overriding them (docs: settings, "Lists merge instead of
# overriding"), so a hook left in BOTH files fires TWICE. That is why writing
# the tracked file without demoting the local one is not an option, and why
# JQ_LOCAL is applied in the same act as JQ_MERGE, never on its own.
#
# NOTE: both blocks are single-quoted bash strings — NO APOSTROPHES anywhere
# inside them. One in a comment terminates the quote and the rest becomes
# shell code (broke this script at HEAD on 2026-08-16; caught by `bash -n`,
# not by the jq suite, which extracts the text and cannot see a quoting
# error). tools/verify-settings-merge.sh extracts both verbatim and pins that
# their shared `def bmad_owned` is identical in each.
# ===========================================================================

JQ_MERGE='
  input as $base | input as $template |
  # IDENTITY IS statusMessage OR command, never statusMessage alone (FG-2026-08-31-03).
  # An installed group is stripped before the template is appended only if the merge can
  # RECOGNISE it as the template hook. Keying that on statusMessage alone means a template
  # hook that carries none is never recognised, so its installed copy survives AND the
  # template copy lands beside it: one more duplicate on every sync, forever, and a
  # --check that reports hooks (outdated) on a project synced seconds ago. Measured
  # 2026-08-31 in inbound-flow: four identical copies of the one statusMessage-less hook.
  # command is the structural key here because it is what the harness actually executes
  # and it is unique per hook; statusMessage is KEPT beside it so that a template hook
  # whose command was edited still strips its older installed copy by the stable label.
  #
  # AND A THIRD KEY, added 2026-09-21: the SCRIPT BASENAME, declared by the template in
  # bmadTrackedHookScripts. A project that wired one of these guards BY HAND matches
  # neither of the two keys above — its command is a different resolver and it carries no
  # bmad- name — so the template copy would land beside it and the guard would fire twice.
  # Measured: amazon-removal-assistant had wired all nine that way, unnamed.
  # It is an explicit LIST rather than a regex over the template commands, because a
  # regex would also claim bash_edit_guard.py, and cash-recovery wires that one its own
  # way. A wider key would have silently deleted a working guard.
  ($template.hooks | [.. | .statusMessage? // empty]) as $bmad_msgs |
  ($template.hooks | [.. | objects | select(has("command")) | .command]) as $bmad_cmds |
  ($bmad_msgs + $bmad_cmds) as $bmad_keys |
  (($template.bmadTrackedHookScripts // [])) as $bmad_scripts |
  # OWNERSHIP IS TESTED AT TWO LEVELS, AND THAT IS NOT TIDINESS — IT IS DATA LOSS.
  # A whole GROUP belongs to the fork when it is bmad- named or its command matches
  # one the template ships. But a project may put one of OUR scripts in a group
  # beside four of its OWN, which amazon-removal-assistant does: one PreToolUse
  # group there holds stash-untracked-guard.py and branch-switch-removal-guard.py
  # alongside attachment-preview-gate.py, humanizer-gate.py, bash_edit_guard.py and
  # guard-health-check.sh. Dropping that group to reclaim our two deletes four of
  # theirs. Measured against a throwaway copy of that project before this comment
  # was written: group-level stripping destroyed 26 project-authored guards.
  # So the SCRIPT key prunes individual HOOKS, and a group is dropped only when it
  # is fork-owned outright or when pruning has emptied it.
  def owned_hook:
    (.command // "") as $c
    | ($bmad_scripts | any(. as $s | $c | contains($s)));
  def owned_group:
    ((.name // "") | startswith("bmad-"))
    or ([.hooks[]? | (.statusMessage // ""), (.command // "")]
         | map(select(. != ""))
         | map(. as $k | $bmad_keys | index($k)) | any);
  def prune:
    [ .[]
      | select(owned_group | not)
      | .hooks = [.hooks[]? | select(owned_hook | not)]
      | select((.hooks | length) > 0) ];
  reduce ($template.hooks | keys[]) as $event (
    $base;
    .hooks[$event] = (((.hooks[$event] // []) | prune) + $template.hooks[$event])
  )
  # The template is a DISTRIBUTION manifest, not a settings file: its ownership
  # declaration is machinery and must never land in a project settings file.
  | del(.bmadTrackedHookScripts)
  | .["$schema"] = "https://json.schemastore.org/claude-code-settings.json"
'

JQ_LOCAL='
  input as $base | input as $template |
  # The same ownership test as JQ_MERGE, and it must stay identical — the suite pins that.
  ($template.hooks | [.. | .statusMessage? // empty]) as $bmad_msgs |
  ($template.hooks | [.. | objects | select(has("command")) | .command]) as $bmad_cmds |
  ($bmad_msgs + $bmad_cmds) as $bmad_keys |
  (($template.bmadTrackedHookScripts // [])) as $bmad_scripts |
  # Identical to JQ_MERGE — the suite pins that these three definitions match, because
  # two copies of one rule in two places is how a demotion and a merge drift apart and
  # leave a hook in both files, firing twice.
  def owned_hook:
    (.command // "") as $c
    | ($bmad_scripts | any(. as $s | $c | contains($s)));
  def owned_group:
    ((.name // "") | startswith("bmad-"))
    or ([.hooks[]? | (.statusMessage // ""), (.command // "")]
         | map(select(. != ""))
         | map(. as $k | $bmad_keys | index($k)) | any);
  def prune:
    [ .[]
      | select(owned_group | not)
      | .hooks = [.hooks[]? | select(owned_hook | not)]
      | select((.hooks | length) > 0) ];
  # DEMOTION. Every fork-owned hook leaves this file; a hook the PROJECT wrote here is
  # left exactly where it is, because settings.local.json is still a legitimate place
  # for a per-machine hook and this sync does not own that choice.
  reduce (($base.hooks // {}) | keys[]) as $event (
    $base;
    .hooks[$event] = ((.hooks[$event] // []) | prune)
  )
  | .hooks = ((.hooks // {}) | with_entries(select((.value | length) > 0)))
  | .permissions = (($template.permissions // {}) * (.permissions // {}))
  # Project WINS when the key is present — including an explicit `false`, which `//`
  # could never preserve: false is falsy in jq, so a truthy template value always won and
  # silently auto-enabled project-scoped MCP servers against the stated project choice.
  # `has()` distinguishes "explicitly false" from "absent"; only absent takes the default.
  | .enableAllProjectMcpServers = (
      if has("enableAllProjectMcpServers") then .enableAllProjectMcpServers
      else ($template.enableAllProjectMcpServers // false) end)
  | del(.bmadTrackedHookScripts)
  | .["$schema"] = "https://json.schemastore.org/claude-code-settings.json"
'

# --- Can this project hold the fork guards as TRACKED files? ----------------
#
# THE DEFECT THIS EXISTS TO PREVENT, and it is the exact one the split is for.
# Most targets ignore `.claude/*` wholesale. Writing a tracked settings.json or
# a hooks/*.py into such a repo produces a file git will not stage: the repo
# then LOOKS guarded, the sync reports OK, and nothing is ever committed. A
# guard nobody can commit is the defect, not the fix. Measured 2026-09-21
# across the registered targets: 3 ignore .claude/settings.json and 4 ignore
# .claude/hooks/ — and those 4 already hold 6 untracked fork hooks each.
#
# `git check-ignore -q` exits 0 when the path IS ignored.
_claude_path_ignored() {
  git -C "$1" check-ignore -q "$2" 2>/dev/null
}

GITIGNORE_MARK="# BMAD hook wiring — fork guards are tracked config, not local state."

# Report which of the two paths this repo would swallow. Empty output = fine.
claude_tracking_blocked() {
  local root="$1"
  git -C "$root" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0
  _claude_path_ignored "$root" ".claude/settings.json" && echo ".claude/settings.json"
  _claude_path_ignored "$root" ".claude/hooks/bmad-probe.py" && echo ".claude/hooks/"
  return 0
}

# Make the two managed paths trackable with the NARROWEST block that works, proven
# rather than assumed. Delegated to tools/gitignore_claude_block.py, which owns the
# fork's block under $GITIGNORE_MARK: it strips and re-renders it every run, so the
# broad `!.claude/` form an earlier sync appended (WF-20260925-092 — it un-ignored the
# whole .claude folder, settings.local.json included) is repaired in place. It proves
# each candidate in a scratch repo, re-verifies in the real one, restores the original
# on failure, and refuses a .gitignore carrying anyone's edits but its own block.
# Returns 0 trackable · 1 cannot/refused (caller falls back, loudly) · 3 check mode,
# a rewrite is due. Its report lines land in GITIGNORE_REPORT for the caller to print.
GITIGNORE_HELPER="$SCRIPT_DIR/tools/gitignore_claude_block.py"
GITIGNORE_REPORT=""
ensure_claude_paths_trackable() {
  local root="$1" mode="$2" rc=0
  GITIGNORE_REPORT=""
  if [[ ! -f "$GITIGNORE_HELPER" ]]; then
    # No helper, no edit. Report whether it is blocked, never guess a block.
    [[ -z "$(claude_tracking_blocked "$root")" ]] && return 0
    GITIGNORE_REPORT="gitignore: helper missing at $GITIGNORE_HELPER"
    return 1
  fi
  GITIGNORE_REPORT="$(python3 "$GITIGNORE_HELPER" --root "$root" --mode "$mode" 2>&1)" || rc=$?
  return "$rc"
}

# --- The one place the fork decides where a hook is wired -------------------
# Called from every sync path, so the three can never drift apart.
# Args: $1 = project root, $2 = mode (check|sync). Prints its own lines.
# check: exits 1 when a real sync would change something. sync: exits 0.
# Guards a repo-held opt-out can never switch off (space separated template group names).
NONEXCLUDABLE_HOOK_GROUPS="bmad-worktree-guard bmad-bash-edit-guard bmad-stash-untracked-guard bmad-branch-switch-removal-guard bmad-agent-isolation-gate bmad-claude-md-admission-gate bmad-credential-scan"
write_claude_settings() {
  local root="$1" mode="$2"
  [[ -f "$HOOKS_SRC" ]] || return 0
  local dir="$root/.claude"
  local tracked="$dir/settings.json"
  local localf="$dir/settings.local.json"

  # PER-PROJECT OPT-OUT, read from the TARGET repo (same idea as the CLAUDE.md
  # opt-out). A project that curates its own hook wiring commits
  # .claude/bmad-sync-optout.json and the sync stops re-adding what it dropped:
  #   {"ownsSettings": true}                       write nothing to settings at all
  #   {"excludeHookGroups": ["bmad-delivery-check", "PostToolUse:Skill"]}
  #        template groups the sync must not write. An entry is a group name, or
  #        "<Event>:<matcher>" for a template group that has no name.
  # No file means no filtering: HOOKS_SRC is used untouched, so a target without
  # the file gets exactly what it got before this existed.
  #
  # SAFEGUARDS (security review of the opt-out, 2026-10-31):
  #   1. NONEXCLUDABLE_HOOK_GROUPS below can never be switched off by a repo-held file:
  #      naming one warns and is ignored, and ownsSettings warns when one is unwired.
  #   2. Every run (sync AND --check) prints which groups were skipped.
  #   3. The file is honoured only when it is TRACKED in the target and UNCHANGED from
  #      HEAD, so an uncommitted or untracked edit cannot quietly disable a guard.
  local src="$HOOKS_SRC" optout="$dir/bmad-sync-optout.json" filtered=""
  if [[ -f "$optout" ]]; then
    local optout_rel=".claude/bmad-sync-optout.json" honoured=true
    if ! git -C "$root" ls-files --error-unmatch -- "$optout_rel" >/dev/null 2>&1; then
      echo "  WARN  hooks opt-out IGNORED: $optout_rel is not tracked in this repo (commit it to honour it)"
      honoured=false
    elif ! git -C "$root" diff --quiet HEAD -- "$optout_rel" >/dev/null 2>&1; then
      echo "  WARN  hooks opt-out IGNORED: $optout_rel differs from HEAD (commit or revert it to honour it)"
      honoured=false
    elif ! jq -e 'type == "object"' "$optout" >/dev/null 2>&1; then
      echo "  WARN  hooks NOT written: $optout is not a JSON object (fix or remove it)"
      return 1
    fi
    if $honoured; then
      local ex_json owns
      ex_json="$(jq -c '(.excludeHookGroups // []) | map(select(type == "string"))' "$optout")"
      owns="$(jq -r '.ownsSettings // false' "$optout")"
      local g
      for g in $NONEXCLUDABLE_HOOK_GROUPS; do
        if jq -e --arg g "$g" 'index($g)' <<<"$ex_json" >/dev/null 2>&1; then
          echo "  WARN  hooks opt-out names protected group $g: ignored, it is still written"
          ex_json="$(jq -c --arg g "$g" 'map(select(. != $g))' <<<"$ex_json")"
        fi
      done
      if [[ "$owns" == "true" ]]; then
        local sj="" tcmd
        [[ -f "$tracked" ]] && sj+="$(cat "$tracked")"
        [[ -f "$localf" ]] && sj+="$(cat "$localf")"
        for g in $NONEXCLUDABLE_HOOK_GROUPS; do
          # A group counts as wired when its script name, group name or exact command is in the settings.
          tcmd="$(jq -r --arg g "$g" '[.hooks[][] | select(.name == $g) | .hooks[].command][0] // ""' "$HOOKS_SRC")"
          local key
          key="$(sed -n 's/^N=\([A-Za-z0-9_.-]*\);.*/\1/p' <<<"$tcmd")"
          if [[ -n "$key" ]]; then
            grep -qF "$key" <<<"$sj" || echo "  WARN  hooks (ownsSettings): protected guard $g ($key) is not wired in this project"
          else
            # No script name to look for: fall back to the group name (a false warning is the safe direction).
            grep -qF "\"name\": \"$g\"" <<<"$sj" || echo "  WARN  hooks (ownsSettings): protected guard $g is not wired in this project"
          fi
        done
        echo "  SKIP  hooks: project owns its settings (.claude/bmad-sync-optout.json) — nothing written"
        return 0
      fi
      if [[ "$(jq 'length' <<<"$ex_json")" -gt 0 ]]; then
        filtered="$(mktemp "${TMPDIR:-/tmp}/bmad-hooks-filtered.XXXXXX")"
        # Drop the excluded groups (and events left empty), and stop claiming the
        # scripts they ran, otherwise the merge would strip the project's own copy.
        if ! jq --argjson ex "$ex_json" '
            def gid($ev): (.name // "") as $n | if $n != "" then $n else ($ev + ":" + (.matcher // "")) end;
            def scripts: [.hooks[]? | (.command // "") | capture("N=(?<s>[A-Za-z0-9_.-]+);").s?] | map(select(. != null));
            ([.hooks | to_entries[] | .key as $ev | .value[] | select(gid($ev) as $g | $ex | index($g)) | scripts[]]) as $dropped
            | .hooks |= (with_entries(.key as $ev | .value |= map(select(gid($ev) as $g | ($ex | index($g)) | not))) | with_entries(select((.value | length) > 0)))
            | if has("bmadTrackedHookScripts") then .bmadTrackedHookScripts |= map(select(. as $s | $dropped | index($s) | not)) else . end
          ' "$HOOKS_SRC" > "$filtered" 2>/dev/null; then
          rm -f "$filtered"
          echo "  WARN  hooks NOT written: could not apply $optout"
          return 1
        fi
        src="$filtered"
        echo "  SKIP  hooks: $(jq -r 'join(", ")' <<<"$ex_json") (excluded by .claude/bmad-sync-optout.json)"
      fi
    fi
  fi
  local rc=0
  _write_claude_settings_from "$root" "$mode" "$src" || rc=$?
  [[ -n "$filtered" ]] && rm -f "$filtered"
  return "$rc"
}

# The writer proper. $3 is the template to merge: HOOKS_SRC, or a copy of it with the
# project's excluded groups removed.
_write_claude_settings_from() {
  local root="$1" mode="$2" HOOKS_SRC="$3"
  local dir="$root/.claude"
  local tracked="$dir/settings.json"
  local localf="$dir/settings.local.json"

  local gi_rc=0
  ensure_claude_paths_trackable "$root" "$mode" || gi_rc=$?
  if [[ "$gi_rc" -eq 3 ]]; then
    echo "  ↳  hooks (.gitignore block outdated — $(echo "$GITIGNORE_REPORT" | head -1 | sed 's/^gitignore: //'))"
    return 1
  fi
  [[ "$gi_rc" -eq 0 && -n "$GITIGNORE_REPORT" ]] && echo "  OK    ${GITIGNORE_REPORT#gitignore: } (.gitignore)"
  if [[ "$gi_rc" -ne 0 ]]; then
    # FALL BACK, LOUDLY. The old behaviour is kept so nothing regresses, but the
    # repo is named along with the exact lines that would fix it.
    if [[ "$mode" == "sync" ]]; then
      mkdir -p "$dir"
      if [[ -f "$localf" ]]; then
        jq -n "$JQ_MERGE" "$localf" "$HOOKS_SRC" > "$localf.tmp" && mv "$localf.tmp" "$localf"
      else
        jq -n "$JQ_MERGE" <(echo "{}") "$HOOKS_SRC" > "$localf"
      fi
      echo "  WARN  hooks written to settings.local.json (UNTRACKED) — this repo ignores"
      echo "        $(claude_tracking_blocked "$root" | tr "\n" " ")"
      echo "        so a tracked guard would never stage. The .gitignore was not changed:"
      echo "$GITIGNORE_REPORT" | sed "s|^|          |"
    else
      echo "  ↳  hooks (BLOCKED — .gitignore swallows the tracked guard)"
    fi
    return 1
  fi

  local base_tracked="$tracked"
  [[ -f "$tracked" ]] || base_tracked="/dev/null"
  local new_tracked new_local changed=0
  if [[ "$base_tracked" == "/dev/null" ]]; then
    new_tracked="$(jq -n "$JQ_MERGE" <(echo "{}") "$HOOKS_SRC")" || return 1
  else
    new_tracked="$(jq -n "$JQ_MERGE" "$tracked" "$HOOKS_SRC")" || return 1
  fi
  if [[ -f "$localf" ]]; then
    new_local="$(jq -n "$JQ_LOCAL" "$localf" "$HOOKS_SRC")" || return 1
  else
    new_local="$(jq -n "$JQ_LOCAL" <(echo "{}") "$HOOKS_SRC")" || return 1
  fi

  if [[ ! -f "$tracked" ]] || ! diff -q <(echo "$new_tracked" | jq -S .) <(jq -S . "$tracked") >/dev/null 2>&1; then
    changed=1
  fi
  if [[ ! -f "$localf" ]] || ! diff -q <(echo "$new_local" | jq -S .) <(jq -S . "$localf") >/dev/null 2>&1; then
    changed=1
  fi

  if [[ "$mode" != "sync" ]]; then
    [[ "$changed" -eq 1 ]] && { echo "  ↳  hooks (outdated)"; return 1; }
    return 0
  fi

  mkdir -p "$dir"
  local demoted
  demoted=$(jq -rn 'input as $b | input as $n | (($b.hooks // {}) | [..|objects|select(has("command"))|.command] | length) - (($n.hooks // {}) | [..|objects|select(has("command"))|.command] | length)' \
    <(if [[ -f "$localf" ]]; then cat "$localf"; else echo "{}"; fi) <(echo "$new_local") 2>/dev/null || echo 0)
  echo "$new_tracked" > "$tracked"
  echo "$new_local" > "$localf"
  echo "  OK    hooks (wired by script reference in TRACKED .claude/settings.json)"
  [[ "${demoted:-0}" -gt 0 ]] && echo "  OK    hooks ($demoted fork hook(s) demoted out of settings.local.json — they would otherwise fire twice)"
  return 0
}

# Auto-generate a .claude/commands/ file from a workflow.md's YAML frontmatter.
# Args: $1 = workflow.md path, $2 = relative path from _bmad/bmm/workflows/ (e.g. verify/trace-flow),
#        $3 = filename (e.g. workflow.md or workflow-technical-research.md)
generate_command_content() {
  local workflow_md="$1" rel_dir="$2" filename="${3:-workflow.md}"
  local description
  description=$(sed -n '/^---$/,/^---$/{ /^---$/d; /^description:/{ s/^description:[[:space:]]*//; s/^['\''"]//; s/['\''"][[:space:]]*$//; p; }; }' "$workflow_md")
  [[ -z "$description" ]] && return 1
  printf '%s\n' \
    '---' \
    "description: '${description}'" \
    '---' \
    '' \
    "IT IS CRITICAL THAT YOU FOLLOW THIS COMMAND: LOAD the FULL @_bmad/bmm/workflows/${rel_dir}/${filename}, READ its entire contents and follow its directions exactly!"
}

# Sync auto-generated command files for all workflows under a synced directory.
# Handles both standard workflow.md files (command name = parent dir) and
# variant workflow-*.md files (command name = variant slug, e.g. workflow-technical-research.md → technical-research).
# Args: $1 = target workflows dir (e.g. /path/project/_bmad/bmm/workflows),
#        $2 = synced dir name (e.g. verify),
#        $3 = commands target dir (e.g. /path/project/.claude/commands/bmad/bmm/workflows),
#        $4 = mode ("check" or "sync")
# Prints status lines. Returns count of stale/synced files via stdout last line "COUNT:<n>".
sync_commands_for_dir() {
  local workflows_dir="$1" sync_dir="$2" commands_dir="$3" mode="$4"
  local count=0

  # Standard workflow.md files — command name from parent directory
  while IFS= read -r -d '' workflow_md; do
    local dir_name
    dir_name="$(dirname "$workflow_md")"
    dir_name="${dir_name#"$workflows_dir/"}"
    local wf_name
    wf_name="$(basename "$dir_name")"
    local cmd_file="$commands_dir/${wf_name}.md"

    local expected
    expected="$(generate_command_content "$workflow_md" "$dir_name" "workflow.md")" || continue

    if [[ ! -f "$cmd_file" ]] || [[ "$(cat "$cmd_file")" != "$expected" ]]; then
      if [[ "$mode" == "sync" ]]; then
        mkdir -p "$commands_dir"
        printf '%s\n' "$expected" > "$cmd_file"
      fi
      count=$((count + 1))
    fi
  done < <(find "$workflows_dir/$sync_dir" -name 'workflow.md' -print0 2>/dev/null)

  # Variant workflow-*.md files — command name from filename slug
  while IFS= read -r -d '' variant_md; do
    local dir_name filename slug
    dir_name="$(dirname "$variant_md")"
    dir_name="${dir_name#"$workflows_dir/"}"
    filename="$(basename "$variant_md")"
    slug="${filename#workflow-}"
    slug="${slug%.md}"
    local cmd_file="$commands_dir/${slug}.md"

    local expected
    expected="$(generate_command_content "$variant_md" "$dir_name" "$filename")" || continue

    if [[ ! -f "$cmd_file" ]] || [[ "$(cat "$cmd_file")" != "$expected" ]]; then
      if [[ "$mode" == "sync" ]]; then
        mkdir -p "$commands_dir"
        printf '%s\n' "$expected" > "$cmd_file"
      fi
      count=$((count + 1))
    fi
  done < <(find "$workflows_dir/$sync_dir" -name 'workflow-*.md' -print0 2>/dev/null)

  echo "$count"
}

# Remove orphaned command pointers whose target workflow files don't exist.
# Args: $1 = project root, $2 = commands dir, $3 = mode ("check" or "sync")
# Returns count of orphaned files via stdout.
cleanup_orphaned_commands() {
  local project_root="$1" commands_dir="$2" mode="$3"
  local count=0

  [[ ! -d "$commands_dir" ]] && { echo "0"; return; }

  for cmd_file in "$commands_dir"/*.md; do
    [[ ! -f "$cmd_file" ]] && continue
    local target
    target=$(grep -oE '@_bmad/[^ ,]+' "$cmd_file" 2>/dev/null | head -1)
    [[ -z "$target" ]] && continue
    target="${target#@}"
    local resolved="$project_root/$target"
    if [[ ! -f "$resolved" ]]; then
      if [[ "$mode" == "sync" ]]; then
        rm -f "$cmd_file"
      fi
      count=$((count + 1))
    fi
  done

  echo "$count"
}

# Backfill missing required keys from config-defaults.yaml into a project's config.yaml.
# Args: $1 = project config.yaml path, $2 = mode ("check" or "sync")
# Returns count of missing keys via stdout.
sync_config_defaults() {
  local config_file="$1" mode="$2"
  local count=0

  [[ ! -f "$CONFIG_DEFAULTS_SRC" ]] && { echo "0"; return; }
  [[ ! -f "$config_file" ]] && { echo "0"; return; }

  # Extract top-level keys from defaults (lines matching "^key:" that aren't comments or indented)
  local required_keys
  required_keys=$(grep -E '^[a-zA-Z_][a-zA-Z0-9_]*:' "$CONFIG_DEFAULTS_SRC" | sed 's/:.*//')

  for key in $required_keys; do
    if ! grep -qE "^${key}:" "$config_file"; then
      if [[ "$mode" == "sync" ]]; then
        # Extract the block for this key: from the comment line above it through all indented/continuation lines
        local block=""
        local in_block=false
        local pending_comment=""
        while IFS= read -r line; do
          if [[ "$line" =~ ^#.* ]] && ! $in_block; then
            pending_comment="${pending_comment:+$pending_comment
}$line"
          elif [[ "$line" =~ ^${key}: ]]; then
            in_block=true
            block="${pending_comment:+$pending_comment
}$line"
            pending_comment=""
          elif $in_block && [[ "$line" =~ ^[[:space:]] ]]; then
            block="$block
$line"
          elif $in_block; then
            break
          else
            pending_comment=""
          fi
        done < "$CONFIG_DEFAULTS_SRC"

        if [[ -n "$block" ]]; then
          printf '\n%s\n' "$block" >> "$config_file"
        fi
      fi
      count=$((count + 1))
    fi
  done

  echo "$count"
}

# Sync portable skills from custom/skills/ to a project's .claude/skills/.
# Each top-level dir under SKILLS_SOURCE is mirrored to a same-named dir in the
# target. In check mode, returns count of skills that differ from source.
# Args: $1 = project root, $2 = mode ("check" or "sync")
# Returns count via stdout.
sync_skills_for_project() {
  local project_root="$1" mode="$2"
  local count=0

  [[ ! -d "$SKILLS_SOURCE" ]] && { echo "0"; return; }

  local skills_target="$project_root/.claude/skills"
  for skill_dir in "$SKILLS_SOURCE"/*/; do
    [[ ! -d "$skill_dir" ]] && continue
    local skill_name skill_dst
    skill_name="$(basename "$skill_dir")"
    skill_dst="$skills_target/$skill_name"

    if [[ ! -d "$skill_dst" ]] || ! diff -rq --exclude='.DS_Store' "$skill_dir" "$skill_dst" &>/dev/null; then
      if [[ "$mode" == "sync" ]]; then
        mkdir -p "$skill_dst"
        rsync -a --delete --exclude='.DS_Store' "$skill_dir" "$skill_dst/"
      fi
      count=$((count + 1))
    fi
  done

  echo "$count"
}

# Sync portable scripts from custom/scripts/ to a project's ./scripts/.
# Each file under SCRIPTS_SOURCE is copied to scripts/<name> in the target,
# preserving execute permissions. Per-file sync (not directory rsync) so the
# project's existing scripts/ entries (e.g., deploy-prod.sh) are untouched.
# In check mode, returns count of scripts that differ from source.
# Args: $1 = project root, $2 = mode ("check" or "sync")
# Returns count via stdout.
sync_scripts_for_project() {
  local project_root="$1" mode="$2"
  local count=0

  [[ ! -d "$SCRIPTS_SOURCE" ]] && { echo "0"; return; }

  local scripts_target="$project_root/scripts"
  local delivered=()
  for script_file in "$SCRIPTS_SOURCE"/*; do
    [[ ! -f "$script_file" ]] && continue
    local script_name script_dst
    script_name="$(basename "$script_file")"
    script_dst="$scripts_target/$script_name"
    delivered+=("$script_name")

    if [[ ! -f "$script_dst" ]] || ! cmp -s "$script_file" "$script_dst"; then
      if [[ "$mode" == "sync" ]]; then
        mkdir -p "$scripts_target"
        cp -p "$script_file" "$script_dst"
        chmod +x "$script_dst"
      fi
      count=$((count + 1))
    fi
  done

  # Manifest of the exact fork-delivered basenames, so bmad-deploy.sh's dirty-tree
  # filter can treat these fork-owned scripts as deploy-irrelevant (they never enter
  # the build output) while a project's OWN uncommitted scripts still block. Written
  # under .claude/ (itself deploy-irrelevant) and refreshed EVERY sync — regardless
  # of whether any script changed — so a fork script removed later drops off the list.
  # This closes the "sync drops a runnable script into scripts/, which then trips the
  # deploy dirty-tree gate until each project happens to commit it" false-block.
  if [[ "$mode" == "sync" && ${#delivered[@]} -gt 0 ]]; then
    mkdir -p "$project_root/.claude"
    printf '%s\n' "${delivered[@]}" > "$project_root/.claude/bmad-synced-scripts.txt"
  fi

  echo "$count"
}

# A repo's .githooks/ is BESPOKE (project-owned, NOT fork-managed) if it holds a
# pre-push/pre-commit entrypoint that does NOT carry the fork marker. The rail must
# never overwrite or auto-activate such a repo — a project's own tsc/build/lint gate
# is theirs to own (a real fleet has them: inbound-flow, accounting-tools, …). The
# liveness probe surfaces these for a deliberate per-repo decision instead. The fork
# only manages truly gate-less repos + ones already carrying its own dispatcher.
_githooks_repo_is_bespoke() {
  local ghd="$1/.githooks"
  local ep
  for ep in "$ghd/pre-push" "$ghd/pre-commit"; do
    [[ -f "$ep" ]] || continue
    grep -q "STD-HOOKACTIVATE-001" "$ep" 2>/dev/null || return 0
  done
  return 1
}

# Sync portable Claude guard hooks from custom/hooks/ to a project's .claude/hooks/.
#
# WHY THIS EXISTS (2026-09-03). Until now the fork distributed workflows, skills,
# agents, scripts and git-hooks, but had NO channel for the .claude/hooks/*.py guards.
# They therefore only ever existed where they were written -- cash-recovery had 55
# tracked; amazon-removal-assistant had 4, none of them wired, none of them tracked.
# Worse, assets/hooks.json shipped the SUPERSEDED inline edit-guard blob to every
# project while never referencing bash_edit_guard.py, so every target ran the old
# regex chain that the reviewed guard was written to replace.
#
# PER-FILE, AND DELIBERATELY NOT DESTRUCTIVE. Unlike the skills rsync, this never
# uses --delete: a project's OWN guards (cash-recovery's ledger and dispatch guards,
# for instance) live in the same directory and must survive a sync. Only basenames
# the fork actually ships are touched.
#
# Args: $1 = project root, $2 = mode ("check" or "sync")
# Returns count via stdout.
sync_claude_hooks_for_project() {
  local project_root="$1" mode="$2"
  local count=0

  [[ ! -d "$CLAUDE_HOOKS_SOURCE" ]] && { echo "0"; return; }

  local hooks_target="$project_root/.claude/hooks"
  for hook_file in "$CLAUDE_HOOKS_SOURCE"/*; do
    [[ ! -f "$hook_file" ]] && continue
    local hook_name hook_dst
    hook_name="$(basename "$hook_file")"
    hook_dst="$hooks_target/$hook_name"

    if [[ ! -f "$hook_dst" ]] || ! cmp -s "$hook_file" "$hook_dst"; then
      if [[ "$mode" == "sync" ]]; then
        mkdir -p "$hooks_target"
        cp -p "$hook_file" "$hook_dst"
        case "$hook_name" in *.sh|*.py) chmod +x "$hook_dst" ;; esac
      fi
      count=$((count + 1))
    fi
  done

  echo "$count"
}

# Sync canonical git-hook entrypoints from custom/githooks/ to a project's
# ./.githooks/ — ONLY for repos the fork manages (gate-less, or already carrying the
# fork dispatcher). A repo with a bespoke entrypoint is skipped wholesale (its gate
# is protected). Marker-gated copy: a fork-delivered file (carries the marker) can be
# updated; a project's own files are never touched. STD-HOOKACTIVATE-001.
# Args: $1 = project root, $2 = mode. Count via stdout.
sync_githooks_for_project() {
  local project_root="$1" mode="$2"
  local count=0

  [[ ! -d "$GITHOOKS_SOURCE" ]] && { echo "0"; return; }
  _githooks_repo_is_bespoke "$project_root" && { echo "0"; return; }

  local gh_target="$project_root/.githooks"
  for gh_file in "$GITHOOKS_SOURCE"/*; do
    [[ ! -f "$gh_file" ]] && continue
    local gh_name gh_dst
    gh_name="$(basename "$gh_file")"
    gh_dst="$gh_target/$gh_name"

    # Never overwrite a pre-existing non-fork file (e.g. a project-customized
    # gates.conf carries no marker → create-only after first delivery).
    if [[ -f "$gh_dst" ]] && ! grep -q "STD-HOOKACTIVATE-001" "$gh_dst" 2>/dev/null; then
      continue
    fi

    if [[ ! -f "$gh_dst" ]] || ! cmp -s "$gh_file" "$gh_dst"; then
      if [[ "$mode" == "sync" ]]; then
        mkdir -p "$gh_target"
        cp -p "$gh_file" "$gh_dst"
        chmod +x "$gh_dst"
      fi
      count=$((count + 1))
    fi
  done

  # Fork-owned gate drop-ins (gap 496). gates.d/*.conf are FORK-managed (projects
  # customize gates.conf, never gates.d) → always distribute, so a new fork gate
  # retrofits the fleet without a per-repo gates.conf edit. The loop above iterates
  # files only and skips the gates.d/ SUBDIR, so it is handled here.
  if [[ -d "$GITHOOKS_SOURCE/gates.d" ]]; then
    for gd_file in "$GITHOOKS_SOURCE"/gates.d/*.conf; do
      [[ ! -f "$gd_file" ]] && continue
      local gd_dst="$gh_target/gates.d/$(basename "$gd_file")"
      if [[ ! -f "$gd_dst" ]] || ! cmp -s "$gd_file" "$gd_dst"; then
        if [[ "$mode" == "sync" ]]; then
          mkdir -p "$gh_target/gates.d"
          cp -p "$gd_file" "$gd_dst"
        fi
        count=$((count + 1))
      fi
    done
  fi

  echo "$count"
}

# Ensure a project's git is wired to its tracked .githooks/ so synced gates actually
# fire (the activation half of STD-HOOKACTIVATE-001 — distribution is
# sync_githooks_for_project above). ONLY auto-activates a FORK-MANAGED .githooks
# (carries the marker) — a repo with a bespoke/dormant gate is left for a deliberate
# per-repo decision, never silently switched on (the probe surfaces it). check: 1 when
# a fork-managed .githooks exists but core.hooksPath != .githooks; sync: set it
# idempotently. Worktrees inherit this (core.hooksPath lives in the shared common git
# config), so the worktree sync path deliberately does NOT call this. Args: $1 root, $2 mode.
activate_hooks_for_project() {
  local project_root="$1" mode="$2"
  local count=0

  [[ ! -d "$project_root/.githooks" ]] && { echo "0"; return; }
  _githooks_repo_is_bespoke "$project_root" && { echo "0"; return; }

  local current
  current="$(git -C "$project_root" config --get core.hooksPath 2>/dev/null || true)"
  if [[ "$current" != ".githooks" ]]; then
    if [[ "$mode" == "sync" ]]; then
      git -C "$project_root" config core.hooksPath .githooks 2>/dev/null || true
      chmod +x "$project_root/.githooks"/* 2>/dev/null || true
    fi
    count=1
  fi

  echo "$count"
}

# Sync custom agent personas from custom/agents/ to a project. Each *.md under
# AGENTS_SOURCE is mirrored to _bmad/bmm/agents/<name>.md AND a thin slash-command
# wrapper is (re)generated at .claude/commands/bmad/bmm/agents/<name>.md so the
# persona is invokable as /bmad:bmm:agents:<name>. The wrapper just loads the
# agent file — same shape the upstream installer emits for built-in agents.
# A custom agent counts as drifted if either the persona file OR its wrapper
# differs from what this run would write. Args: $1 = project root, $2 = mode.
# Returns count via stdout.
sync_agents_for_project() {
  local project_root="$1" mode="$2"
  local count=0

  [[ ! -d "$AGENTS_SOURCE" ]] && { echo "0"; return; }

  local agents_target="$project_root/_bmad/bmm/agents"
  local cmds_target="$project_root/.claude/commands/bmad/bmm/agents"
  for agent_file in "$AGENTS_SOURCE"/*.md; do
    [[ ! -f "$agent_file" ]] && continue
    local agent_name agent_dst wrapper_dst wrapper_content
    agent_name="$(basename "$agent_file" .md)"
    agent_dst="$agents_target/$agent_name.md"
    wrapper_dst="$cmds_target/$agent_name.md"

    wrapper_content="---
name: '$agent_name'
description: '$agent_name agent'
---

You must fully embody this agent's persona and follow all activation instructions exactly as specified. NEVER break character until given an exit command.

<agent-activation CRITICAL=\"TRUE\">
1. LOAD the FULL agent file from @_bmad/bmm/agents/$agent_name.md
2. READ its entire contents - this contains the complete agent persona, menu, and instructions
3. Execute ALL activation steps exactly as written in the agent file
4. Follow the agent's persona and menu system precisely
5. Stay in character throughout the session
</agent-activation>"

    local drifted=0
    { [[ ! -f "$agent_dst" ]] || ! cmp -s "$agent_file" "$agent_dst"; } && drifted=1
    { [[ ! -f "$wrapper_dst" ]] || [[ "$(cat "$wrapper_dst" 2>/dev/null)" != "$wrapper_content" ]]; } && drifted=1

    if [[ "$drifted" -eq 1 ]]; then
      if [[ "$mode" == "sync" ]]; then
        mkdir -p "$agents_target" "$cmds_target"
        cp -p "$agent_file" "$agent_dst"
        printf '%s\n' "$wrapper_content" > "$wrapper_dst"
      fi
      count=$((count + 1))
    fi
  done

  echo "$count"
}


# ============================================================================
# Stale-worktree reaper. Removes worktrees in <project>/.claude/worktrees/*
# where (a) the branch is fully merged into origin/main AND (b) git status is
# clean. Untracked-but-merged is also OK — those are usually sync artifacts.
#
# Args: $1 = project root, $2 = mode ("check" or "sync")
# Returns count of reaped (or reapable, in check mode) worktrees via stdout.
# ============================================================================
reap_stale_worktrees_for_project() {
  local project_root="$1" mode="$2"
  local count=0
  local worktrees_dir="$project_root/.claude/worktrees"
  [[ ! -d "$worktrees_dir" ]] && { echo "0"; return; }

  # Need git to inspect branches/status. Skip silently if not a repo.
  git -C "$project_root" rev-parse --git-dir >/dev/null 2>&1 || { echo "0"; return; }

  # Fetch origin/main once so the merged-check is accurate.
  if [[ "$mode" == "sync" ]]; then
    git -C "$project_root" fetch origin main --quiet >/dev/null 2>&1 || true
  fi

  # Resolve origin/main as a ref to compare against.
  local main_sha
  main_sha=$(git -C "$project_root" rev-parse origin/main 2>/dev/null ||              git -C "$project_root" rev-parse main 2>/dev/null || echo "")
  [[ -z "$main_sha" ]] && { echo "0"; return; }

  for wt_path in "$worktrees_dir"/*/; do
    [[ ! -d "$wt_path" ]] && continue
    wt_path="${wt_path%/}"
    local wt_name
    wt_name="$(basename "$wt_path")"

    # Check that this is actually a registered worktree of the project.
    git -C "$project_root" worktree list --porcelain 2>/dev/null |       grep -q "^worktree $wt_path$" || continue

    # Get the branch the worktree is on.
    local branch
    branch=$(git -C "$wt_path" rev-parse --abbrev-ref HEAD 2>/dev/null)
    [[ -z "$branch" || "$branch" == "HEAD" || "$branch" == "main" ]] && continue

    # Branch must be effectively merged into origin/main. Use git cherry
    # which detects patch-equivalent commits (handles squash-merges, where
    # main's commit has a different SHA than the branch's tip). cherry
    # outputs "+ <sha>" for commits in branch NOT equivalent to any in main,
    # and "- <sha>" for commits with equivalents in main. If no "+" lines,
    # the branch is fully reflected in main.
    local branch_sha
    branch_sha=$(git -C "$wt_path" rev-parse HEAD 2>/dev/null)
    [[ -z "$branch_sha" ]] && continue

    # Defensive: the branch must have at least one commit ahead of where it
    # split from origin/main. A branch at exactly origin/main HEAD (zero commits
    # of its own) is a fresh worktree with no work yet — reaping it can destroy
    # uncommitted in-progress work whose author hasn't run git add yet.
    local ahead_count
    ahead_count=$(git -C "$project_root" rev-list --count origin/main.."$branch" 2>/dev/null || echo 0)
    [[ "$ahead_count" -eq 0 ]] && continue

    # All commits on the branch must be patch-equivalent to commits on
    # origin/main. cherry outputs "+ <sha>" for unequivalent commits.
    local unmerged_count
    unmerged_count=$(git -C "$project_root" cherry origin/main "$branch" 2>/dev/null | grep -c "^+" || true)
    [[ "$unmerged_count" -gt 0 ]] && continue

    # Working tree must be COMPLETELY clean — no untracked, no modified,
    # no staged, no anything. The previous rule (tolerate BMAD-managed dirty
    # paths) caused an incident: an agent's in-progress new files
    # (InvoiceDrawer.svelte, a new endpoint route) were untracked, and
    # their modified design-tuning state file lived under _bmad-output/
    # which was filtered. The worktree was reaped → uncommitted work
    # destroyed. Strict-clean is the only safe rule.
    local any_dirty
    any_dirty=$(git -C "$wt_path" status --porcelain 2>/dev/null | head -1)
    [[ -n "$any_dirty" ]] && continue

    if [[ "$mode" == "sync" ]]; then
      # Remove worktree (git's own cleanup; handles branch deletion separately).
      if git -C "$project_root" worktree remove --force "$wt_path" >/dev/null 2>&1; then
        # Optionally delete the branch too (it's merged + worktree gone).
        git -C "$project_root" branch -d "$branch" >/dev/null 2>&1 || true
      fi
    fi
    count=$((count + 1))
  done

  echo "$count"
}

# Pull a project's .claude/skills/<name>/ contents back to custom/skills/<name>/
# for any skill that already exists at the source. New project-local skills are
# NOT auto-promoted to the fork — that requires an explicit user action.
# Args: $1 = project root
# Returns count via stdout.
pull_skills_from_project() {
  local project_root="$1"
  local count=0

  [[ ! -d "$SKILLS_SOURCE" ]] && { echo "0"; return; }

  for skill_dir in "$SKILLS_SOURCE"/*/; do
    [[ ! -d "$skill_dir" ]] && continue
    local skill_name skill_src
    skill_name="$(basename "$skill_dir")"
    skill_src="$project_root/.claude/skills/$skill_name"
    [[ ! -d "$skill_src" ]] && continue

    if ! diff -rq --exclude='.DS_Store' "$skill_dir" "$skill_src" &>/dev/null; then
      rsync -a --delete --exclude='.DS_Store' "$skill_src/" "$skill_dir/"
      count=$((count + 1))
    fi
  done

  echo "$count"
}

# --- REFERENCE PROJECT SYNC ---
# Upstream-only workflow dirs (installed by BMAD CLI, no custom override).
# These get synced from a reference project to all others so they stay consistent.
UPSTREAM_WORKFLOW_DIRS=(
  "1-analysis"
  "2-plan-workflows"
  "3-solutioning"
  "4-implementation/correct-course"
  # "4-implementation/create-story", "dev-story", "sprint-status" — PROMOTED to fork-customized (SYNC_DIRS) 2026-12-06 for the opt-in tracker_refresh_command step; no longer reference-synced (the reference-sync runs AFTER SYNC_DIRS and would clobber the custom copy).
  "4-implementation/retrospective"
  # "4-implementation/sprint-planning" — PROMOTED to fork-customized (SYNC_DIRS) 2026-07-11 for the incremental --epic mode; no longer reference-synced (the reference-sync runs AFTER SYNC_DIRS and would clobber the custom copy).
  "document-project"
  "generate-project-context"
  "qa-generate-e2e-tests"
)

# Non-workflow dirs to sync from the reference project's _bmad/ tree
UPSTREAM_BMAD_DIRS=(
  "core/agents"
  "core/tasks"
  "core/workflows"
  "core/module-help.csv"
  "bmm/agents"
  "bmm/data"
  "bmm/teams"
  "bmm/module-help.csv"
)

# Resolve reference project root from ~/.bmad-reference (first line, stripped).
# Falls back to the first target with a manifest if the file doesn't exist.
resolve_reference_root() {
  if [[ -f "$REFERENCE_FILE" ]]; then
    local ref_path
    ref_path=$(grep -v '^#' "$REFERENCE_FILE" | grep -v '^$' | head -1)
    ref_path="${ref_path%%[[:space:]]}"
    ref_path="${ref_path##[[:space:]]}"
    if [[ -n "$ref_path" ]] && [[ -d "$ref_path/_bmad" ]]; then
      echo "$ref_path"
      return
    fi
  fi

  # Fallback: first target project that has _config/manifest.yaml
  while IFS= read -r target || [[ -n "$target" ]]; do
    target="${target%%[[:space:]]}"
    target="${target##[[:space:]]}"
    [[ -z "$target" || "$target" == \#* ]] && continue
    local proot="${target%/_bmad/bmm/workflows}"
    if [[ -f "$proot/_bmad/_config/manifest.yaml" ]]; then
      echo "$proot"
      return
    fi
  done < "$TARGETS_FILE"

  echo ""
}

# Sync upstream dirs from reference to a target project.
# Args: $1 = reference _bmad root, $2 = target _bmad root, $3 = target workflows dir, $4 = mode ("check"|"sync")
# Prints count of changes.
sync_upstream_from_reference() {
  local ref_bmad="$1" tgt_bmad="$2" tgt_workflows="$3" mode="$4"
  local count=0

  # Sync upstream workflow dirs
  for dir in "${UPSTREAM_WORKFLOW_DIRS[@]}"; do
    local src="$ref_bmad/bmm/workflows/$dir"
    local dst="$tgt_workflows/$dir"
    [[ ! -d "$src" ]] && continue

    if [[ ! -d "$dst" ]] || ! diff -rq --exclude='.DS_Store' "$src" "$dst" &>/dev/null; then
      if [[ "$mode" == "sync" ]]; then
        mkdir -p "$dst"
        rsync -a --delete --exclude='.DS_Store' "$src/" "$dst/"
      fi
      count=$((count + 1))
    fi
  done

  # Sync non-workflow upstream dirs (core, agents, data, teams)
  for item in "${UPSTREAM_BMAD_DIRS[@]}"; do
    local src="$ref_bmad/$item"
    local dst="$tgt_bmad/$item"

    if [[ -f "$src" ]]; then
      # Single file sync
      if [[ ! -f "$dst" ]] || ! diff -q "$src" "$dst" &>/dev/null; then
        if [[ "$mode" == "sync" ]]; then
          mkdir -p "$(dirname "$dst")"
          cp "$src" "$dst"
        fi
        count=$((count + 1))
      fi
    elif [[ -d "$src" ]]; then
      # Directory sync
      if [[ ! -d "$dst" ]] || ! diff -rq --exclude='.DS_Store' "$src" "$dst" &>/dev/null; then
        if [[ "$mode" == "sync" ]]; then
          mkdir -p "$dst"
          rsync -a --delete --exclude='.DS_Store' "$src/" "$dst/"
        fi
        count=$((count + 1))
      fi
    fi
  done

  echo "$count"
}

# --- PULL MODE ---
if [[ -n "$PULL_TARGET" ]]; then
  if [[ ! -d "$PULL_TARGET" ]]; then
    echo "ERROR: $PULL_TARGET not found"
    exit 1
  fi

  project_root="${PULL_TARGET%/_bmad/bmm/workflows}"
  if [[ "$project_root" == "$PULL_TARGET" ]]; then
    echo "ERROR: path doesn't end in /_bmad/bmm/workflows"
    exit 1
  fi
  project="$(basename "$project_root")"

  echo "PULL  $project → source"
  pulled=0

  # Pull custom workflow dirs back to custom/workflows/
  for dir in "${SYNC_DIRS[@]}"; do
    src_path="$SOURCE/$dir"
    dst_path="$PULL_TARGET/$dir"

    if [[ ! -d "$dst_path" ]]; then
      echo "  SKIP  $dir (not in project)"
      continue
    fi

    if [[ ! -d "$src_path" ]] || ! diff -rq --exclude='.DS_Store' "$src_path" "$dst_path" &>/dev/null; then
      mkdir -p "$src_path"
      rsync -a --delete --exclude='.DS_Store' "$dst_path/" "$src_path/"
      echo "  OK    $dir (custom)"
      pulled=$((pulled + 1))
    else
      echo "  ----  $dir (no changes)"
    fi
  done

  # Pull upstream workflow dirs back to the reference project
  REFERENCE_ROOT=$(resolve_reference_root)
  if [[ -n "$REFERENCE_ROOT" ]] && [[ "$project_root" != "$REFERENCE_ROOT" ]]; then
    ref_workflows="$REFERENCE_ROOT/_bmad/bmm/workflows"
    for dir in "${UPSTREAM_WORKFLOW_DIRS[@]}"; do
      src_path="$ref_workflows/$dir"
      dst_path="$PULL_TARGET/$dir"

      [[ ! -d "$dst_path" ]] && continue

      if [[ ! -d "$src_path" ]] || ! diff -rq --exclude='.DS_Store' "$src_path" "$dst_path" &>/dev/null; then
        mkdir -p "$src_path"
        rsync -a --delete --exclude='.DS_Store' "$dst_path/" "$src_path/"
        echo "  OK    $dir (→ reference)"
        pulled=$((pulled + 1))
      fi
    done

    # Pull non-workflow upstream dirs (core, agents, etc.)
    ref_bmad="$REFERENCE_ROOT/_bmad"
    tgt_bmad="$project_root/_bmad"
    for item in "${UPSTREAM_BMAD_DIRS[@]}"; do
      dst="$tgt_bmad/$item"
      src="$ref_bmad/$item"
      [[ ! -e "$dst" ]] && continue

      if [[ -d "$dst" ]]; then
        if [[ ! -d "$src" ]] || ! diff -rq --exclude='.DS_Store' "$src" "$dst" &>/dev/null; then
          mkdir -p "$src"
          rsync -a --delete --exclude='.DS_Store' "$dst/" "$src/"
          echo "  OK    $item (→ reference)"
          pulled=$((pulled + 1))
        fi
      elif [[ -f "$dst" ]]; then
        if [[ ! -f "$src" ]] || ! diff -q "$src" "$dst" &>/dev/null; then
          mkdir -p "$(dirname "$src")"
          cp "$dst" "$src"
          echo "  OK    $item (→ reference)"
          pulled=$((pulled + 1))
        fi
      fi
    done
  fi

  # Pull custom skills back to custom/skills/
  skills_pulled=$(pull_skills_from_project "$project_root")
  if [[ "$skills_pulled" -gt 0 ]]; then
    echo "  OK    skills ($skills_pulled updated from project)"
    pulled=$((pulled + skills_pulled))
  fi

  echo ""
  if [[ $pulled -gt 0 ]]; then
    echo "Pulled $pulled dir(s) from $project. Review changes, then commit and re-sync."
  else
    echo "Nothing to pull — sources already match $project."
  fi
  exit 0
fi

# --- WORKTREE MODE ---
# Minimal sync into a single worktree. Skips hooks, slash-commands, and CLAUDE.md
# because those are git-tracked and propagate via the worktree's normal checkout.
# Writes the custom workflow dirs (SYNC_DIRS) and portable skills.
#
# OPT-IN, DEFAULT OFF (set BMAD_WORKTREE_SYNC=1 to enable). In OLD-LAYOUT projects
# the SYNC_DIRS land under a TRACKED `_bmad/bmm/workflows/`, so writing them here
# dirties every new worktree (~88 files vs the branch's fork-lagging _bmad/). That
# churn (a) makes the harness ExitWorktree teardown demand `discard_changes` —
# conflating throwaway sync churn with real, possibly-unmerged work, training the
# reflex that eventually discards real work — and (b) cannot be hidden via
# `git update-index --skip-worktree` without BREAKING the §A3 `git merge main`
# integrate step (empirically: the merge aborts, "local changes would be
# overwritten"). With `_bmad/` tracked, per-worktree freshness + friction-free
# teardown + a working integrate are mutually exclusive — so the chosen default is
# freshness-off: a worktree inherits MAIN's `_bmad/`, and the cure for staleness is
# to sync MAIN (the SessionStart drift banner flags it), not every worktree. The
# per-worktree refresh stays available behind the flag for the rare case it's
# genuinely needed. (fork-gaps.md 2026-06-30; routed via enforcement-expert — a
# deterministic mechanism change beats a prose "don't tear down before merge".)
if [[ -n "$WORKTREE_TARGET" ]]; then
  if [[ "${BMAD_WORKTREE_SYNC:-}" != "1" ]]; then
    echo "OK    Worktree _bmad/ refresh skipped (opt-in: BMAD_WORKTREE_SYNC=1). Worktree inherits main's _bmad/."
    exit 0
  fi
  WORKTREE_TARGET="${WORKTREE_TARGET%/}"
  # Accept either a project root or a _bmad/bmm/workflows path
  wt_project_root="${WORKTREE_TARGET%/_bmad/bmm/workflows}"
  if [[ "$WORKTREE_TARGET" != */_bmad/bmm/workflows ]]; then
    WORKTREE_TARGET="$WORKTREE_TARGET/_bmad/bmm/workflows"
  fi

  mkdir -p "$WORKTREE_TARGET"

  copied=0
  for dir in "${SYNC_DIRS[@]}"; do
    src="$SOURCE/$dir"
    dst="$WORKTREE_TARGET/$dir"
    [[ ! -d "$src" ]] && continue
    mkdir -p "$dst"
    rsync -a --delete --exclude='.DS_Store' "$src/" "$dst/"
    copied=$((copied + 1))
  done

  skills_copied=$(sync_skills_for_project "$wt_project_root" "sync")
  scripts_copied=$(sync_scripts_for_project "$wt_project_root" "sync")
  sync_claude_hooks_for_project "$wt_project_root" "sync" >/dev/null 2>&1 || true
  agents_copied=$(sync_agents_for_project "$wt_project_root" "sync")

  msg="OK    Worktree synced: $WORKTREE_TARGET ($copied dirs"
  [[ "$skills_copied" -gt 0 ]] && msg="$msg, $skills_copied skill(s)"
  [[ "$scripts_copied" -gt 0 ]] && msg="$msg, $scripts_copied script(s)"
  [[ "$agents_copied" -gt 0 ]] && msg="$msg, $agents_copied agent(s)"
  echo "$msg)"
  exit 0
fi

# --- REAP MODE ---
if [[ "$REAP_ONLY" == "true" ]]; then
  if [[ -n "$REAP_PATH" ]]; then
    # Single-project reap
    if [[ ! -d "$REAP_PATH" ]]; then
      echo "ERROR: $REAP_PATH not found"
      exit 1
    fi
    project_root="$REAP_PATH"
    [[ "$project_root" == */_bmad/bmm/workflows ]] && project_root="${project_root%/_bmad/bmm/workflows}"
    count=$(reap_stale_worktrees_for_project "$project_root" "sync")
    if [[ "$count" -gt 0 ]]; then
      echo "OK    reaped $count stale worktree(s) from $(basename "$project_root")"
    else
      echo "OK    no stale worktrees in $(basename "$project_root")"
    fi
    exit 0
  fi
  # All-targets reap
  if [[ ! -f "$TARGETS_FILE" ]]; then
    echo "ERROR: $TARGETS_FILE not found"; exit 1
  fi
  total_reaped=0
  while IFS= read -r target; do
    [[ -z "$target" || "${target:0:1}" == "#" ]] && continue
    project_root="$target"
    [[ "$project_root" == */_bmad/bmm/workflows ]] && project_root="${project_root%/_bmad/bmm/workflows}"
    [[ ! -d "$project_root" ]] && continue
    count=$(reap_stale_worktrees_for_project "$project_root" "sync")
    if [[ "$count" -gt 0 ]]; then
      echo "OK    $(basename "$project_root"): reaped $count stale worktree(s)"
      total_reaped=$((total_reaped + count))
    fi
  done < "$TARGETS_FILE"
  echo ""
  echo "Done: reaped $total_reaped stale worktree(s) across all targets."
  exit 0
fi

# --- CHECK / SYNC MODE ---
if [[ ! -f "$TARGETS_FILE" ]]; then
  echo "ERROR: $TARGETS_FILE not found"
  echo "Create it with one workflow path per line, e.g.:"
  echo "  /Users/you/project/_bmad/bmm/workflows"
  exit 1
fi

# ===========================================================================
# --only MUST RESOLVE TO EXACTLY ONE TARGET.
#
# SELECTING NOTHING IS NOT SUCCESS. Until 2026-09-21 `--only` compared the
# selector against each target line by exact string, and a selector matching
# no line simply meant the loop body never ran. The run then printed its
# ordinary closing summary -- "All projects up to date." under --check,
# "Done: 0 synced, 0 skipped, 0 blocked" on the write path -- and exited 0.
# Measured that day with `--only proj` against a disposable targets file:
# zero matches, zero work, exit 0, green sentence.
#
# So the most natural way to ask for one project -- by its name -- was also
# the one way to get a confident report over an empty selection. That is the
# same family as a guard the VCS never carries, a hook wired to a file that
# is absent, and a CI run with zero steps: each looks exactly like success.
# This distributor already refuses a dirty source and an unknown flag; a
# selector that chose nothing belongs in the same class, and it now exits
# non-zero naming what was asked for and listing what it could have matched.
#
# ACCEPTING A BASENAME is the second half, and it costs nothing to safety: a
# basename matched NOTHING before this block existed, so no caller can have
# depended on the old behaviour. Both in-repo callers (onboard-project.sh,
# tools/bmad-release.py) pass a full path and already treat a non-zero exit
# as failure -- the refusal strictly improves them.
#
# AN AMBIGUOUS BASENAME REFUSES rather than picking one. Two registered
# checkouts sharing a basename is not hypothetical: ~/inbound-flow and
# ~/code/inbound-flow were both registered until 2026-09-21. Syncing whichever
# the file happened to list first is a silent wrong answer -- the defect this
# block exists to stop, not a convenience to preserve. An EXACT path is never
# ambiguous, even when its basename is.
# ===========================================================================
if [[ -n "$ONLY_TARGET" ]]; then
  only_matched=()        # resolved project roots this selector picks out
  only_candidates=()     # every registered project root, for the error message
  only_exact=false
  while IFS= read -r _only_line || [[ -n "$_only_line" ]]; do
    # Trim and skip exactly as the target loop below does, so selection and
    # iteration can never disagree about what the targets file contains.
    _only_line="${_only_line%%[[:space:]]}"
    _only_line="${_only_line##[[:space:]]}"
    [[ -z "$_only_line" || "$_only_line" == \#* ]] && continue
    _only_proot="${_only_line%/_bmad/bmm/workflows}"

    # A duplicate line in the targets file must not read as an ambiguous match.
    _only_dup=false
    for _seen in "${only_candidates[@]+"${only_candidates[@]}"}"; do
      [[ "$_seen" == "$_only_proot" ]] && { _only_dup=true; break; }
    done
    $_only_dup && continue
    only_candidates+=("$_only_proot")

    if [[ "$_only_line" == "$ONLY_TARGET" || "$_only_proot" == "$ONLY_TARGET" ]]; then
      only_matched=("$_only_proot")   # an exact path wins outright
      only_exact=true
      break
    fi
    [[ "$(basename "$_only_proot")" == "$ONLY_TARGET" ]] && only_matched+=("$_only_proot")
  done < "$TARGETS_FILE"

  _only_count=${#only_matched[@]}
  if [[ "$_only_count" -eq 0 ]]; then
    echo "ERROR: --only '$ONLY_TARGET' matched NO registered target -- nothing was synced." >&2
    echo "       Selecting nothing is not success, so this is a refusal rather than a" >&2
    echo "       silent no-op closing with the ordinary green summary." >&2
    echo "" >&2
    echo "       Registered targets in $TARGETS_FILE:" >&2
    if [[ ${#only_candidates[@]} -eq 0 ]]; then
      echo "         (none -- the targets file has no uncommented entries)" >&2
    else
      for _c in "${only_candidates[@]}"; do
        printf '         %-28s %s\n' "$(basename "$_c")" "$_c" >&2
      done
    fi
    echo "" >&2
    echo "       Pass a project basename, its root, or its _bmad/bmm/workflows path." >&2
    exit 1
  fi
  if ! $only_exact && [[ "$_only_count" -gt 1 ]]; then
    echo "ERROR: --only '$ONLY_TARGET' is AMBIGUOUS -- $_only_count registered targets share that name:" >&2
    for _m in "${only_matched[@]}"; do
      echo "         $_m" >&2
    done
    echo "       Syncing whichever came first would be a silent wrong answer." >&2
    echo "       Pass the full project path instead." >&2
    exit 1
  fi
  # Exactly one. Pin the selector to its resolved root so the target loop's
  # existing exact comparison matches it unchanged.
  ONLY_TARGET="${only_matched[0]}"
fi

# Resolve reference project for upstream sync
REFERENCE_ROOT=$(resolve_reference_root)
if [[ -n "$REFERENCE_ROOT" ]]; then
  REFERENCE_BMAD="$REFERENCE_ROOT/_bmad"
  ref_project="$(basename "$REFERENCE_ROOT")"
  if ! $CHECK_ONLY; then
    echo "REF   $ref_project (upstream source)"
  fi
else
  REFERENCE_BMAD=""
  if ! $CHECK_ONLY; then
    echo "WARN  No reference project found — skipping upstream sync"
    echo "  Create ~/.bmad-reference with the project root path, e.g.:"
    echo "    /Users/you/project"
  fi
fi

# --- v6.8 SKILLS-LAYOUT DELIVERY (dual-layout transition) ---
# A skills-layout project (fresh bmad-cli v6.8 install) has NO _bmad/bmm/workflows dir but IS a real
# project (.claude/skills present). Instead of skipping it, deliver the migrated custom layer: the
# skills-native ports (generated by tools/port-workflows-to-skills.sh) + the bmad-shared policy home,
# plus the same hooks/skills/scripts/agents/config/CLAUDE.md the old-layout path delivers.
# Old-layout projects are untouched by this — they take the existing path below.
SKILLS_NATIVE="$SCRIPT_DIR/custom/skills-native"
PORT_ENGINE="$SCRIPT_DIR/tools/port-workflows-to-skills.sh"
_skills_native_built=false
# Success MUST depend on the porter actually succeeding — never on a leftover directory.
# Previously this ran the engine as `>/dev/null 2>&1 || true` and then inferred success from
# `[[ -d "$SKILLS_NATIVE" ]]`, a tree that persists from any PRIOR successful port. So a failed
# port + a stale tree reported OK and shipped stale ports to every skills-layout target
# (fork-gap 2026-07-20, silent-failure). The porter itself is fine (`set -euo pipefail`); the
# swallowing was here. Error-handling only — sync scope, target list, dirty-target guard and
# commit behaviour are untouched.
ensure_skills_native_built() {
  $_skills_native_built && return 0
  if [[ ! -x "$PORT_ENGINE" ]]; then
    echo "  FAIL  skills-native [phase: engine-check] — port engine missing or not executable: $PORT_ENGINE" >&2
    return 1
  fi
  local _port_log _port_rc
  _port_rc=0
  _port_log="$(mktemp -t bmad-skills-native-port 2>/dev/null)" || _port_log=""
  if [[ -n "$_port_log" ]]; then
    "$PORT_ENGINE" "$SKILLS_NATIVE" >"$_port_log" 2>&1 || _port_rc=$?
  else
    "$PORT_ENGINE" "$SKILLS_NATIVE" >/dev/null 2>&1 || _port_rc=$?
  fi
  if (( _port_rc != 0 )); then
    echo "  FAIL  skills-native [phase: generate-ports] — port engine exited $_port_rc; NO fresh ports were produced." >&2
    echo "        A pre-existing $SKILLS_NATIVE tree is NOT accepted as success (stale ports must never ship as OK)." >&2
    if [[ -n "$_port_log" ]]; then
      sed 's/^/        | /' "$_port_log" >&2
      rm -f "$_port_log"
    fi
    return 1
  fi
  if [[ -n "$_port_log" ]]; then
    rm -f "$_port_log"
  fi
  if [[ ! -d "$SKILLS_NATIVE" ]]; then
    echo "  FAIL  skills-native [phase: verify-output] — engine reported success but produced no tree at $SKILLS_NATIVE" >&2
    return 1
  fi
  _skills_native_built=true
  return 0
}

# Colon-command aliases for skills-layout projects. For every delivered bmad-<name>
# skill, emit a thin wrapper so the skill is ALSO invokable in the old command-layout
# slash format — in addition to the native /bmad-<name> skill invocation. Namespacing:
#   bmad-agent-<role>  -> .claude/commands/bmad/bmm/agents/<role>.md  -> /bmad:bmm:agents:<role>
#   bmad-<name> (else) -> .claude/commands/bmad/bmm/workflows/<name>.md -> /bmad:bmm:workflows:<name>
# Agent-persona skills belong in the agents/ namespace, matching sync_agents_for_project's
# /bmad:bmm:agents:<name> wrappers (bmad-create-agent / bmad-design-agent are WORKFLOWS,
# not personas — they stay in workflows/). Skills-layout-only: this runs from
# deliver_skills_layout_project, so it only touches projects on the v6.8 skills layout
# (cash-recovery is the sole one today; future migrated projects inherit it).
#
# These aliases ARE reaped: cleanup_orphaned_commands (the old-layout reaper) keys off an
# @_bmad/... target ref these Skill-invoking wrappers don't carry, and isn't called here.
# Instead we reap against the desired set — any wrapper WE own (carries our marker) that
# we did not (re)write this run, i.e. its backing skill was removed OR relocated namespace.
# The marker check leaves fork-lane agent wrappers (LOAD-from-file form) and any non-alias
# command untouched. Args: $1 = project root. Returns count of changes (writes + reaps).
SKILL_ALIAS_MARKER='invoke the Skill tool with skill name'
sync_skill_command_aliases_for_project() {
  local proot="$1"
  local count=0
  local skills_dir="$proot/.claude/skills"
  local wf_dir="$proot/.claude/commands/bmad/bmm/workflows"
  local ag_dir="$proot/.claude/commands/bmad/bmm/agents"
  [[ ! -d "$skills_dir" ]] && { echo "0"; return; }

  local desired=$'\n'   # newline-delimited, newline-bracketed list of wrappers we own this run
  local d nm slug skillmd desc sub out_slug wrapper_dst wrapper_content
  for d in "$skills_dir"/bmad-*/; do
    [[ -d "$d" ]] || continue
    nm="$(basename "$d")"
    slug="${nm#bmad-}"
    skillmd="$d/SKILL.md"
    [[ -f "$skillmd" ]] || continue
    # Pull the frontmatter description (single- or double-quoted), strip one quote layer.
    desc=$(sed -n '/^description:/{ s/^description:[[:space:]]*//; s/^"//; s/"[[:space:]]*$//; s/^'\''//; s/'\''[[:space:]]*$//; p; q; }' "$skillmd")
    [[ -z "$desc" ]] && desc="$nm skill"
    # Escape single quotes for the YAML single-quoted scalar.
    desc="${desc//\'/\'\'}"
    # Route agent-persona skills (bmad-agent-<role>) to the agents/ namespace.
    if [[ "$slug" == agent-* ]]; then
      sub="$ag_dir"; out_slug="${slug#agent-}"
    else
      sub="$wf_dir"; out_slug="$slug"
    fi
    wrapper_dst="$sub/$out_slug.md"
    desired+="$wrapper_dst"$'\n'
    wrapper_content="---
description: '$desc'
---

IT IS CRITICAL THAT YOU FOLLOW THIS COMMAND: invoke the Skill tool with skill name \`$nm\` and follow its instructions exactly. Pass through any arguments supplied after the command."

    if [[ ! -f "$wrapper_dst" ]] || [[ "$(cat "$wrapper_dst" 2>/dev/null)" != "$wrapper_content" ]]; then
      mkdir -p "$sub"
      printf '%s\n' "$wrapper_content" > "$wrapper_dst"
      count=$((count + 1))
    fi
  done

  # Reap stale aliases in both namespaces: a wrapper we own but didn't (re)write means its
  # skill was removed or its alias moved namespace (e.g. workflows/agent-pm -> agents/pm).
  local f
  for f in "$wf_dir"/*.md "$ag_dir"/*.md; do
    [[ -f "$f" ]] || continue
    grep -qF "$SKILL_ALIAS_MARKER" "$f" 2>/dev/null || continue   # not ours — leave it alone
    case "$desired" in
      *$'\n'"$f"$'\n'*) : ;;                       # still desired — keep
      *) rm -f "$f"; count=$((count + 1)) ;;       # stale — reap
    esac
  done

  echo "$count"
}

deliver_skills_layout_project() {
  local proot="$1"
  echo "SYNC  $(basename "$proot") (skills-layout)"
  ensure_skills_native_built || { echo "  WARN  skills-native ports unavailable (engine: $PORT_ENGINE)"; return; }
  # 1. Ported skills (bmad-*) -> .claude/skills/ ; --delete so the fork copy fully replaces any
  #    upstream-installed skill of the same name (the bmad-quick-dev collision wins here).
  local sk_dst="$proot/.claude/skills"; mkdir -p "$sk_dst"; local n=0 d nm
  for d in "$SKILLS_NATIVE"/bmad-*/; do
    [[ -d "$d" ]] || continue
    nm="$(basename "$d")"
    rsync -a --delete --exclude='.DS_Store' "$d" "$sk_dst/$nm/"
    n=$((n + 1))
  done
  echo "  OK    skills-native ($n port(s) delivered)"
  # 2. Shared policy home -> _bmad/bmad-shared/
  if [[ -d "$SKILLS_NATIVE/_shared" ]]; then
    mkdir -p "$proot/_bmad/bmad-shared"
    rsync -a --delete --exclude='.DS_Store' "$SKILLS_NATIVE/_shared/" "$proot/_bmad/bmad-shared/"
    echo "  OK    bmad-shared ($(ls "$SKILLS_NATIVE/_shared" 2>/dev/null | wc -l | xargs) policies)"
  fi
  # 3. Hand-authored custom skills (the 4) + scripts + agents (same as old layout)
  local cs; cs=$(sync_skills_for_project "$proot" "sync"); [[ "$cs" -gt 0 ]] && echo "  OK    custom skills ($cs)"
  sync_scripts_for_project "$proot" "sync" >/dev/null 2>&1 || true
  sync_claude_hooks_for_project "$proot" "sync" >/dev/null 2>&1 || true
  sync_agents_for_project "$proot" "sync" >/dev/null 2>&1 || true
  sync_githooks_for_project "$proot" "sync" >/dev/null 2>&1 || true
  activate_hooks_for_project "$proot" "sync" >/dev/null 2>&1 || true
  # 3b. Colon-command aliases (/bmad:bmm:workflows:<name>) for every delivered skill.
  local ca; ca=$(sync_skill_command_aliases_for_project "$proot"); [[ "$ca" -gt 0 ]] && echo "  OK    colon-command aliases ($ca change(s): written/reaped)"
  # 4. Hooks — one writer, shared with the main sync path (docs/hooks-registry.md), so the
  #    skills-layout lane can never drift into a different wiring target.
  write_claude_settings "$proot" "sync" || true
  # 5. .worktreeinclude + config backfill + CLAUDE.md sections
  [[ -f "$WORKTREE_INCLUDE_SRC" && ! -f "$proot/.worktreeinclude" ]] && cp "$WORKTREE_INCLUDE_SRC" "$proot/.worktreeinclude"
  [[ -f "$proot/_bmad/bmm/config.yaml" ]] && sync_config_defaults "$proot/_bmad/bmm/config.yaml" "sync" >/dev/null 2>&1 || true
  if [[ -f "$CLAUDEMD_TEMPLATE" && -f "$CLAUDEMD_SYNC" && -f "$proot/CLAUDE.md" ]]; then
    python3 "$CLAUDEMD_SYNC" --sync "$CLAUDEMD_TEMPLATE" "$proot/CLAUDE.md" >/dev/null 2>&1 || true
  fi
}

# --- v6.8 DUAL-LAYOUT TRANSITION (old-layout project opts in) ---
# An OLD-LAYOUT project (its _bmad/bmm/workflows overlay EXISTS) can opt into ALSO receiving the
# skills-native layer alongside that overlay, so the v6.8 migration is gradual and never breaks a
# project mid-flight (MIGRATION-v6.8-skills-plan.md Phase 5: "keep the old overlay until validated").
# Opt-in is a per-project config key so it is DELIBERATE and travels with the project:
#   skills_native_transition: true   (in _bmad/bmm/config.yaml)
# It delivers ONLY the bits the old-layout path does not already cover — the ported skills + the
# bmad-shared policy home. It deliberately does NOT emit the colon-command aliases: the overlay's
# own generated /bmad:bmm:workflows:* commands already provide slash invocation, and adding aliases
# on top re-introduces the skill-routing-surface dilution documented on the cash-recovery pilot
# (bmad-v68-skills-pilot). Only after cutover — when the workflows overlay is removed and the project
# becomes a pure skills-layout project — does deliver_skills_layout_project run and add the aliases.
project_in_skills_transition() {
  local cfg="$1/_bmad/bmm/config.yaml"
  [[ -f "$cfg" ]] || return 1
  grep -qE '^skills_native_transition:[[:space:]]*true([[:space:]]|$)' "$cfg"
}

deliver_skills_native_overlay() {
  local proot="$1"
  ensure_skills_native_built || { echo "  WARN  skills-native ports unavailable (engine: $PORT_ENGINE)"; return; }
  local sk_dst="$proot/.claude/skills"; mkdir -p "$sk_dst"; local n=0 d nm
  for d in "$SKILLS_NATIVE"/bmad-*/; do
    [[ -d "$d" ]] || continue
    nm="$(basename "$d")"
    rsync -a --delete --exclude='.DS_Store' "$d" "$sk_dst/$nm/"
    n=$((n + 1))
  done
  echo "  OK    skills-native transition ($n port(s) delivered alongside overlay)"
  if [[ -d "$SKILLS_NATIVE/_shared" ]]; then
    mkdir -p "$proot/_bmad/bmad-shared"
    rsync -a --delete --exclude='.DS_Store' "$SKILLS_NATIVE/_shared/" "$proot/_bmad/bmad-shared/"
    echo "  OK    bmad-shared ($(ls "$SKILLS_NATIVE/_shared" 2>/dev/null | wc -l | xargs) policies)"
  fi
}

# ============================================================================
# Local-only classification (manifest-aware, content-hashed) — the deadlock fix.
#
# diff alone cannot tell two kinds of "file in target but not in source" apart:
#   (a) a file the sync DELIVERED earlier, since REMOVED/renamed at source
#       → a propagated deletion → safe to purge (rsync --delete handles it).
#   (b) a file that is GENUINE LOCAL WORK in the target → must be protected.
# Before this, BOTH counted as local-only and BLOCKED the project — so removing
# one shared standard at source deadlocked all targets ("Done: 1 synced, N blocked").
#
# The manifest gives the sync a MEMORY of what it delivered to each project — as
# "<sha256>\t<relpath>" lines. A file is PURGEABLE only when it is in the manifest
# AND its current bytes still match the recorded hash (provably our untouched copy).
# Any divergence — absent entry, changed content (locally edited), unreadable hash,
# or no manifest at all — falls through to BLOCKING. This closes the one fail-open a
# name-only manifest had: a file DELIVERED, then LOCALLY EDITED, then REMOVED at
# source would otherwise be purged, silently destroying the local edit. Fail-closed
# in every uncertain state: we auto-delete only what we can prove we put there and
# that no one has touched since.
# ============================================================================
MANIFEST_REL="_bmad/_config/sync-manifest.txt"

# Hash a file's contents (sha256 hex); empty on any failure → caller treats as divergence.
hash_file() {
  shasum -a 256 "$1" 2>/dev/null | awk '{print $1}'
}

# Emit the delivered-file set as "<sha256>\t<relpath>" lines: every file under
# SOURCE/<SYNC_DIRS>, path relative to the workflows dir (e.g. "shared/STANDARDS.md").
# After an rsync of SYNC_DIRS this is exactly what was laid down, with the exact
# bytes — so it == the delivered set plus the fingerprint to detect later local edits.
compute_source_manifest() {
  local d rel
  for d in "${SYNC_DIRS[@]}"; do
    [[ -d "$SOURCE/$d" ]] || continue
    while IFS= read -r rel; do
      printf '%s\t%s\n' "$(hash_file "$SOURCE/$rel")" "$rel"
    done < <( cd "$SOURCE" && find "$d" -type f ! -name '.DS_Store' )
  done | LC_ALL=C sort -t$'\t' -k2
}

# Recorded hash for a path in the manifest ("" if absent). Exact field match.
manifest_recorded_hash() {
  awk -F'\t' -v p="$2" '$2==p {print $1; exit}' "$1" 2>/dev/null
}

# Classify a project's local-only content against its prior manifest. Sets two
# newline-delimited globals: LOCAL_ONLY_BLOCKING (protect) and LOCAL_ONLY_PURGEABLE.
# Args: $1 = target workflows dir, $2 = project_root
classify_local_only() {
  local target="$1" project_root="$2"
  local manifest="$project_root/$MANIFEST_REL"
  LOCAL_ONLY_BLOCKING=""
  LOCAL_ONLY_PURGEABLE=""
  local have_manifest=false
  [[ -f "$manifest" ]] && have_manifest=true

  local d rel legacy is_legacy src_dir_missing recorded current
  for d in "${SYNC_DIRS[@]}"; do
    [[ -d "$target/$d" ]] || continue
    src_dir_missing=false
    [[ -d "$SOURCE/$d" ]] || src_dir_missing=true
    while IFS= read -r rel; do
      [[ -z "$rel" ]] && continue
      [[ -f "$SOURCE/$rel" ]] && continue          # still in source — not local-only
      is_legacy=false
      for legacy in "${LEGACY_SUBPATHS_TO_REMOVE[@]}"; do
        [[ "$rel" == "$legacy" || "$rel" == "$legacy"/* ]] && { is_legacy=true; break; }
      done
      $is_legacy && continue                        # migration step removes these
      if $src_dir_missing; then
        LOCAL_ONLY_BLOCKING+="$rel"$'\n'            # whole source dir gone — anomaly, protect
        continue
      fi
      # Purge ONLY a file we delivered AND whose bytes are unchanged since delivery.
      recorded=""
      $have_manifest && recorded="$(manifest_recorded_hash "$manifest" "$rel")"
      if [[ -n "$recorded" ]]; then
        current="$(hash_file "$target/$rel")"
        if [[ -n "$current" && "$current" == "$recorded" ]]; then
          LOCAL_ONLY_PURGEABLE+="$rel"$'\n'         # delivered & untouched → safe to purge
        else
          LOCAL_ONLY_BLOCKING+="$rel"$'\n'          # locally edited since delivery → protect
        fi
      else
        LOCAL_ONLY_BLOCKING+="$rel"$'\n'            # never delivered (or no manifest) → protect
      fi
    done < <( cd "$target" && find "$d" -type f ! -name '.DS_Store' )
  done
}

# Delivery contract (fork-gap 2026-07-05 "sync has no delivery contract", parts a+b):
# after a project is synced, make "did this land durably?" VISIBLE instead of leaving a
# silently-dirty tree. Reports the count of uncommitted BMAD-managed path changes
# (tracked-modified vs untracked); with --commit, scoped-commits just those paths.
# Gitignored paths are neither reported nor committed (git never sees them) — that's the
# correct conservative behavior; we never force-add ignored files.
# DELIVERY DOES NOT END AT `git commit` (FG-2026-07-26-08). This function used to stop at the
# commit, and nothing anywhere pushed or checked — so a delivery could be "done" on 13 machines
# and present on ZERO remotes. Measured 2026-07-26: 36 unpushed commits across 13/13 projects,
# 28 of them this function's own `chore(bmad): deliver synced fork workflows` commits, while
# every origin/main had moved on via PRs. Identical in 13 of 13 is a contract bug, not thirteen
# people forgetting.
#
# It REPORTS, it does not push. Pushing into a repo that is also BEHIND needs a rebase-or-merge
# decision per project, in trees with live parallel sessions — a Tier-3 fan-out and the owner's
# call. What was missing was never the push; it was that nothing ever SAID the delivery had not
# left the machine.
report_unpushed_delivery() {
  local project_root="$1"
  local upstream ahead behind
  upstream=$(git -C "$project_root" rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null) || upstream=""
  [[ -z "$upstream" ]] && upstream="origin/main"
  git -C "$project_root" rev-parse --verify -q "$upstream" &>/dev/null || return 0
  ahead=$(git -C "$project_root" rev-list --count "$upstream"..HEAD 2>/dev/null || echo 0)
  behind=$(git -C "$project_root" rev-list --count HEAD.."$upstream" 2>/dev/null || echo 0)
  [[ "$ahead" -eq 0 ]] && return 0
  echo "  ⚠  delivery NOT ON THE REMOTE: $ahead local commit(s) ahead of $upstream (and $behind behind)."
  echo "         A committed delivery that was never pushed is invisible to every OTHER machine,"
  echo "         to a fresh clone, and to CI — they get the workflow state this box thinks shipped."
  if [[ "$behind" -gt 0 ]]; then
    echo "         This branch has DIVERGED, so pushing needs a rebase-or-merge decision — not automated here."
  else
    echo "         Fast-forwardable: git -C $project_root push"
  fi
}

# report_stale_delivery_base — warn when we are about to DELIVER INTO A TREE THAT IS BEHIND.
#
# THE GAP THIS CLOSES IS A SILENCE, not a wrong message. `report_unpushed_delivery` above
# returns early on `[[ "$ahead" -eq 0 ]]`, so it mentions behind-ness ONLY as a parenthetical
# when the tree is ALSO ahead. A tree that is purely behind — 0 ahead, hundreds behind — is the
# COMMON case and the one where a delivery is most wrong, and it produced no output at all.
# Measured 2026-08-05 in cash-recovery: 0 ahead, 231 behind, and every sync into it said
# nothing whatsoever about the base it was writing onto.
#
# WHY IT MATTERS — this is the middle link of a three-step deadlock, and naming it is most of
# the fix:
#     sync rsyncs into a tree that is BEHIND
#       -> its commit sits on a STALE BASE
#         -> the push then needs a per-project rebase-or-merge decision
#           -> report_unpushed_delivery correctly REFUSES to automate it (FG-2026-07-26-08)
#             -> the delivery strands, the tree stays dirty, nothing ever fast-forwards it
#               -> round again
# Fast-forward FIRST and the same delivery is a clean ff plus a push, and the refusal never
# arises. The fix is therefore the ORDER, not where sync writes — which is why this is a new
# report and not a change to the rsync fan-out.
#
# ENFORCEMENT TIER: PROBABILISTIC — it WARNS and never refuses. Promotion to a refusal needs an
# owner decision plus a proven-quiet window: this runs against every target in the fan-out, and
# a gate that false-fires across 14 projects gets the whole script distrusted. Deliberately NOT
# promoted here — never two gates at once.
#
# NOT a false positive when it fires on all targets at once. "Behind" is measured, not
# inferred; 13/13 reporting it is the finding, not noise (FG-2026-07-26-08 measured exactly
# that shape for unpushed commits).
#
# Full analysis: cash-recovery
# `_bmad-output/planning-artifacts/proposal-2026-08-05-shared-checkout-not-decision-grade.md`
report_stale_delivery_base() {
  local project_root="$1"
  local upstream behind
  upstream=$(git -C "$project_root" rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null) || upstream=""
  [[ -z "$upstream" ]] && upstream="origin/main"
  git -C "$project_root" rev-parse --verify -q "$upstream" &>/dev/null || return 0
  behind=$(git -C "$project_root" rev-list --count "HEAD..$upstream" 2>/dev/null || echo 0)
  [[ "$behind" -eq 0 ]] && return 0
  echo "  ⚠  delivery BASE IS STALE: this checkout is $behind commit(s) behind $upstream."
  echo "         A delivery committed here sits on a stale base, so its push then needs a"
  echo "         rebase-or-merge decision — which is exactly why deliveries strand locally."
  echo "         Fast-forward FIRST, then deliver:  git -C $project_root merge --ff-only $upstream"
  echo "         Blocked by a dirty tree, or by a worktree holding the branch? That is the real"
  echo "         finding — resolve it rather than delivering onto the stale base."
}

summarize_bmad_delivery() {
  local project_root="$1"
  git -C "$project_root" rev-parse --is-inside-work-tree &>/dev/null || return 0
  # In --check mode, report the unpushed state and stop. Check mode existing to preview drift
  # while staying silent about a delivery stuck on the local machine was half the blind spot.
  if $CHECK_ONLY; then
    report_stale_delivery_base "$project_root"
    report_unpushed_delivery "$project_root"
    return 0
  fi
  # Before anything is committed. A delivery onto a stale base is the defect; saying so
  # afterwards is a post-mortem, not a warning.
  report_stale_delivery_base "$project_root"
  local bmad_paths=(_bmad .claude/skills .claude/commands/bmad CLAUDE.md)
  local status total untracked tracked
  status=$(git -C "$project_root" status --porcelain -- "${bmad_paths[@]}" 2>/dev/null || true)
  # A clean tree is NOT proof of delivery — the commit may be sitting unpushed. Check before
  # the early return, or the quiet path stays quiet about the exact failure this closes.
  if [[ -z "$status" ]]; then
    report_unpushed_delivery "$project_root"
    return 0
  fi
  total=$(printf '%s\n' "$status" | grep -c . || true)
  untracked=$(printf '%s\n' "$status" | grep -c '^??' || true)
  tracked=$(( total - untracked ))
  echo "  ℹ  delivery: $total BMAD path change(s) uncommitted ($tracked tracked-modified, $untracked untracked)"
  if $COMMIT_SYNCED; then
    git -C "$project_root" add -- "${bmad_paths[@]}" 2>/dev/null || true
    if git -C "$project_root" diff --cached --quiet -- "${bmad_paths[@]}" 2>/dev/null; then
      echo "         nothing stageable (all changes gitignored) — commit skipped"
    elif git -C "$project_root" commit -q -m "chore(bmad): deliver synced fork workflows/skills/commands" -- "${bmad_paths[@]}" 2>/dev/null; then
      echo "  OK    delivery: scoped-committed BMAD path changes (COMMITTED — not yet pushed)"
    else
      echo "  ⚠  delivery: scoped commit failed — resolve by hand"
    fi
  else
    echo "         run with --commit to deliver them, or commit by hand"
  fi
  # ALWAYS, on every path — committed, skipped, or failed. The commit is the middle of the
  # delivery, never the end.
  report_unpushed_delivery "$project_root"
}

synced=0
skipped=0
stale=0
blocked=0
seen_targets=()

while IFS= read -r target || [[ -n "$target" ]]; do
  target="${target%%[[:space:]]}"
  target="${target##[[:space:]]}"
  [[ -z "$target" || "$target" == \#* ]] && continue

  # --only <path>: process just this one project (match its root or workflows path); skip the rest.
  if [[ -n "$ONLY_TARGET" ]]; then
    only_proot="${target%/_bmad/bmm/workflows}"
    [[ "$target" != "$ONLY_TARGET" && "$only_proot" != "$ONLY_TARGET" ]] && continue
  fi

  # Deduplicate
  for seen in "${seen_targets[@]+"${seen_targets[@]}"}"; do
    if [[ "$seen" == "$target" ]]; then
      continue 2
    fi
  done
  seen_targets+=("$target")

  if [[ ! -d "$target" ]]; then
    # No old-layout workflows dir. If it's a real skills-layout project (v6.8 install), deliver the
    # migrated skills layer instead of skipping. Otherwise it's a stale/empty target — skip.
    sl_proot="${target%/_bmad/bmm/workflows}"
    if [[ "$sl_proot" != "$target" && -d "$sl_proot/.claude/skills" ]]; then
      # Skip-if-dirty applies HERE too — deliver_skills_layout_project rsyncs --delete over
      # BMAD-managed paths exactly as the old-layout fan-out does (fork-gap 2026-07-20).
      # --check previews the SAME predicate the write path enforces, so the two can never
      # disagree about whether a dirty skills-layout target is safe.
      if $CHECK_ONLY; then
        echo "CHECK $(basename "$sl_proot") (skills-layout — would deliver migrated ports + bmad-shared + custom skills)"
        # Report ACTUAL drift, not just the delivery plan. This branch previously printed the
        # line above and checked only dirtiness, so `--check` reported "All projects up to date"
        # while a hand-authored custom skill was 5KB behind the fork (observed 2026-07-28:
        # bmad-correct-course, installed 18,834 B vs fork 24,147 B, missing Step 4.5 entirely).
        # deliver_skills_layout_project step 3 DOES deliver custom/skills — the write path was
        # never the gap; the check simply never asked, so a real drift read as green. A check
        # that cannot see what its own write path delivers is worse than no check: it is
        # believed. Mirrors the old-layout reporting at the `skills_drift` block below.
        sl_skills_drift=$(sync_skills_for_project "$sl_proot" "check")
        if [[ "$sl_skills_drift" -gt 0 ]]; then
          echo "  ↳  custom skills ($sl_skills_drift skill(s) missing/outdated)"
          stale=$((stale + 1))
        fi
        sl_dirty_managed="$(bmad_managed_dirty "$sl_proot")"
        if [[ -n "$sl_dirty_managed" ]] && ! $FORCE; then
          echo "  ⛔ uncommitted BMAD-managed changes — sync would SKIP this target (commit, or --force):"
          echo "$sl_dirty_managed" | sed 's/^/     /'
        fi
        # Stale delivery BASE + unpushed delivery, on the SKILLS-LAYOUT path too. This branch
        # `continue`s, so it never reaches the old-layout preview block further down — a report
        # added only there is invisible for every v6.8 project. Caught by an end-to-end --check
        # probe that printed nothing, not by the unit probe, which passed: the function was
        # correct and simply never called on this path. Same shape as the custom-skills drift
        # bug this branch already documents above — the write path was never the gap, the check
        # simply never asked.
        report_stale_delivery_base "$sl_proot"
        report_unpushed_delivery "$sl_proot"
      elif bmad_target_blocked_dirty "$sl_proot" "$(basename "$sl_proot")"; then
        blocked=$((blocked + 1))
      else
        report_stale_delivery_base "$sl_proot"
        deliver_skills_layout_project "$sl_proot"
        synced=$((synced + 1))
      fi
      continue
    fi
    echo "SKIP  $target (not found — run onboard-project.sh to set this project up, or remove the stale line from ~/.bmad-targets)"
    skipped=$((skipped + 1))
    continue
  fi

  # Derive project root: strip _bmad/bmm/workflows suffix
  project_root="${target%/_bmad/bmm/workflows}"
  if [[ "$project_root" == "$target" ]]; then
    echo "SKIP  $target (path doesn't end in /_bmad/bmm/workflows)"
    skipped=$((skipped + 1))
    continue
  fi
  project="$(basename "$project_root")"

  if $CHECK_ONLY; then
    dirty=false
    for dir in "${SYNC_DIRS[@]}"; do
      src_path="$SOURCE/$dir"
      dst_path="$target/$dir"
      [[ ! -d "$src_path" ]] && continue
      if [[ ! -d "$dst_path" ]] || ! diff -rq --exclude='.DS_Store' "$src_path" "$dst_path" &>/dev/null; then
        if ! $dirty; then
          echo "STALE $project"
          dirty=true
        fi
        echo "  ↳  $dir"
      fi
    done

    # Local-only classification (manifest-aware): genuine local work (would be
    # DELETED — protect) vs propagated deletions (source removed; would be purged).
    classify_local_only "$target" "$project_root"
    if [[ -n "$LOCAL_ONLY_BLOCKING" ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      echo "  ⚠  LOCAL-ONLY work (would be DELETED on sync — pull or --force):"
      echo "$LOCAL_ONLY_BLOCKING" | sed '/^$/d; s/^/     /'
    fi
    if [[ -n "$LOCAL_ONLY_PURGEABLE" ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      echo "  ↻  propagated deletion(s) (source removed; purged on sync):"
      echo "$LOCAL_ONLY_PURGEABLE" | sed '/^$/d; s/^/     /'
    fi

    # Unpushed-delivery preview (FG-2026-07-26-08). `--check` previews DRIFT; it was silent
    # about a delivery that never left the machine, which is the state 13/13 projects were
    # actually in. A project can be perfectly in-sync on disk and still have every delivery
    # stranded locally — "not stale" was never the same claim as "delivered".
    if [[ -n "$(report_unpushed_delivery "$project_root")" ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      report_unpushed_delivery "$project_root"
    fi

    # Stale delivery BASE preview. Separate from the unpushed check above because the two are
    # different failures: unpushed = "committed, never left the machine"; stale base =
    # "about to commit onto a tree hundreds of commits behind". A project can be perfectly
    # clean and fully pushed and still be the wrong base to deliver onto.
    if [[ -n "$(report_stale_delivery_base "$project_root")" ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      report_stale_delivery_base "$project_root"
    fi

    # Skip-if-dirty guard preview (fork-gap 2026-07-10): would a real sync REFUSE this target?
    check_dirty_managed="$(bmad_managed_dirty "$project_root")"
    if [[ -n "$check_dirty_managed" ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      echo "  ⛔ uncommitted BMAD-managed changes — sync would SKIP this target (commit, or --force):"
      echo "$check_dirty_managed" | sed 's/^/     /'
    fi

    # Hook wiring — the SAME writer the sync path uses, in check mode, so --check can
    # never disagree with what a real sync would do. Its output is
    # captured rather than streamed so the STALE header still comes first.
    hooks_check_rc=0
    hooks_check_out="$(write_claude_settings "$project_root" "check")" || hooks_check_rc=$?
    if [[ "$hooks_check_rc" -ne 0 ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      [[ -n "$hooks_check_out" ]] && echo "$hooks_check_out"
    else
      # Opt-out skips and warnings are printed even when nothing is stale.
      printf '%s\n' "$hooks_check_out" | grep -E '^  (SKIP|WARN) ' | sed "s|^|$project: |" || true
    fi

    # Check auto-generated command files (custom + upstream workflow dirs)
    commands_target="$project_root/.claude/commands/bmad/bmm/workflows"
    cmd_stale_total=0
    for dir in "${SYNC_DIRS[@]}"; do
      cmd_stale=$(sync_commands_for_dir "$target" "$dir" "$commands_target" "check")
      cmd_stale_total=$((cmd_stale_total + cmd_stale))
    done
    for dir in "${UPSTREAM_WORKFLOW_DIRS[@]}"; do
      cmd_stale=$(sync_commands_for_dir "$target" "$dir" "$commands_target" "check")
      cmd_stale_total=$((cmd_stale_total + cmd_stale))
    done
    cmd_orphaned=$(cleanup_orphaned_commands "$project_root" "$commands_target" "check")
    cmd_stale_total=$((cmd_stale_total + cmd_orphaned))
    if [[ "$cmd_stale_total" -gt 0 ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      echo "  ↳  commands ($cmd_stale_total missing/outdated)"
    fi

    # Check CLAUDE.md sections
    project_claudemd="$project_root/CLAUDE.md"
    if [[ -f "$CLAUDEMD_TEMPLATE" ]] && [[ -f "$CLAUDEMD_SYNC" ]] && [[ -f "$project_claudemd" ]]; then
      missing_sections=$(python3 "$CLAUDEMD_SYNC" --check "$CLAUDEMD_TEMPLATE" "$project_claudemd" 2>/dev/null || true)
      if [[ -n "$missing_sections" ]]; then
        if ! $dirty; then
          echo "STALE $project"
          dirty=true
        fi
        echo "  ↳  CLAUDE.md (missing sections):"
        echo "$missing_sections" | sed 's/^/     /'
      fi
    fi

    # Check config defaults
    project_config="$project_root/_bmad/bmm/config.yaml"
    cfg_missing=$(sync_config_defaults "$project_config" "check")
    if [[ "$cfg_missing" -gt 0 ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      echo "  ↳  config ($cfg_missing required key(s) missing)"
    fi

    # Check upstream sync from reference project
    if [[ -n "$REFERENCE_BMAD" ]] && [[ "$project_root" != "$REFERENCE_ROOT" ]]; then
      upstream_drift=$(sync_upstream_from_reference "$REFERENCE_BMAD" "$project_root/_bmad" "$target" "check")
      if [[ "$upstream_drift" -gt 0 ]]; then
        if ! $dirty; then
          echo "STALE $project"
          dirty=true
        fi
        echo "  ↳  upstream ($upstream_drift dir(s) differ from reference)"
      fi
    fi

    # Check portable skills sync
    skills_drift=$(sync_skills_for_project "$project_root" "check")
    if [[ "$skills_drift" -gt 0 ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      echo "  ↳  skills ($skills_drift skill(s) missing/outdated)"
    fi

    # Check portable scripts sync
    scripts_drift=$(sync_scripts_for_project "$project_root" "check")
    if [[ "$scripts_drift" -gt 0 ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      echo "  ↳  scripts ($scripts_drift script(s) missing/outdated)"
    fi

    # Check Claude guard hooks sync (.claude/hooks/)
    claude_hooks_drift=$(sync_claude_hooks_for_project "$project_root" "check")
    if [[ "$claude_hooks_drift" -gt 0 ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      echo "  ↳  guard hooks ($claude_hooks_drift hook(s) missing/outdated)"
    fi

    # Check custom agent personas sync
    agents_drift=$(sync_agents_for_project "$project_root" "check")
    if [[ "$agents_drift" -gt 0 ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      echo "  ↳  agents ($agents_drift agent(s) missing/outdated)"
    fi

    # Check git-hook entrypoints sync + activation (STD-HOOKACTIVATE-001)
    githooks_drift=$(sync_githooks_for_project "$project_root" "check")
    if [[ "$githooks_drift" -gt 0 ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      echo "  ↳  githooks ($githooks_drift entrypoint(s) missing/outdated)"
    fi
    hooks_activation_drift=$(activate_hooks_for_project "$project_root" "check")
    if [[ "$hooks_activation_drift" -gt 0 ]]; then
      if ! $dirty; then
        echo "STALE $project"
        dirty=true
      fi
      echo "  ↳  git-hook activation (core.hooksPath not set to .githooks)"
    fi

    if project_in_skills_transition "$project_root"; then
      echo "  ↳  skills-native transition ON — sync delivers $(ls -d "$SKILLS_NATIVE"/bmad-*/ 2>/dev/null | wc -l | xargs) ported skill(s) + bmad-shared alongside overlay"
    fi

    if $dirty; then
      stale=$((stale + 1))
    else
      echo "OK    $project"
    fi
  else
    # --- Deterministic skip-if-dirty guard (fork-gap 2026-07-10) ---
    # The destructive rsync -a --delete fan-out below overwrites BMAD-managed paths in the
    # target. If a peer session has uncommitted TRACKED modifications there, --delete would
    # clobber working-tree edits git can't recover. Refuse THIS target (safe-partial: the
    # fan-out continues to the clean projects) unless --force. Only tracked modifications
    # count — untracked local-only content is handled by classify_local_only + the manifest.
    # SAFE-PARTIAL over REFUSE-ALL by design: this workspace is perpetually multi-session, so
    # refuse-all would never fan out. Over-block note: an uncommitted PRIOR sync (ran without
    # --commit) also trips this — the fix is `sync --commit` (leaves a clean tree) or --force.
    # Same layout-agnostic gate the skills-layout dispatch above calls — one predicate, one
    # message, both paths (fork-gap 2026-07-20). --force is still the only override.
    if bmad_target_blocked_dirty "$project_root" "$project"; then
      blocked=$((blocked + 1))
      continue
    fi

    # --- Pre-sync safety check: local-only content (manifest-aware) ---
    classify_local_only "$target" "$project_root"

    if [[ -n "$LOCAL_ONLY_BLOCKING" ]] && ! $FORCE; then
      echo "BLOCK $project — local-only content NOT delivered by sync (protected from deletion):"
      echo "$LOCAL_ONLY_BLOCKING" | sed '/^$/d; s/^/    /'
      echo "  Resolve (pick one):"
      echo "    • Promote into the fork:  $0 --pull $target   (then commit + re-sync)"
      echo "    • Discard local-only:     $0 --force          (DESTRUCTIVE — overwrites & deletes local-only)"
      if [[ -n "$LOCAL_ONLY_PURGEABLE" ]]; then
        echo "  (Also $(echo "$LOCAL_ONLY_PURGEABLE" | grep -c .) propagated-deletion file(s) pending purge once unblocked.)"
      fi
      blocked=$((blocked + 1))
      continue
    fi

    if [[ -n "$LOCAL_ONLY_PURGEABLE" ]]; then
      echo "SYNC  $project (purging $(echo "$LOCAL_ONLY_PURGEABLE" | grep -c .) propagated deletion(s))"
    else
      echo "SYNC  $project"
    fi

    # Migration: remove legacy directories (reorganized into implement/verify/design/meta)
    for legacy_dir in "bmad-quick-flow" "build"; do
      old_path="$target/$legacy_dir"
      if [[ -d "$old_path" ]]; then
        rm -rf "$old_path"
        echo "  OK    removed legacy $legacy_dir/ (migrated to implement/verify/design/meta)"
      fi
    done

    # Migration: remove legacy subpaths (workflows moved between subdirs in the source)
    for legacy_path in "${LEGACY_SUBPATHS_TO_REMOVE[@]}"; do
      old_path="$target/$legacy_path"
      if [[ -d "$old_path" ]]; then
        rm -rf "$old_path"
        echo "  OK    removed legacy $legacy_path/ (moved in source — sync will write the canonical copy)"
      fi
    done

    for dir in "${SYNC_DIRS[@]}"; do
      src_path="$SOURCE/$dir"
      dst_path="$target/$dir"

      if [[ ! -d "$src_path" ]]; then
        echo "  WARN  source missing: $dir"
        continue
      fi

      mkdir -p "$dst_path"
      rsync -a --delete --exclude='.DS_Store' "$src_path/" "$dst_path/"
      echo "  OK    $dir"
    done

    # Sync Claude guard hooks from custom/hooks/ into .claude/hooks/. Delivering the
    # FILE is what makes the assets/hooks.json wiring resolvable in every project.
    claude_hooks_synced=$(sync_claude_hooks_for_project "$project_root" "sync")
    if [[ "$claude_hooks_synced" -gt 0 ]]; then
      echo "  OK    guard hooks ($claude_hooks_synced hook(s) synced)"
    fi

    # Hook wiring — docs/hooks-registry.md. One writer, shared with --check and the
    # skills-layout lane, so no two paths can wire to different files.
    if [[ -f "$HOOKS_SRC" ]]; then
      write_claude_settings "$project_root" "sync" || true
      dropped_hooks=$(jq -rn 'input as $b | input as $t | ([$t.hooks[]?[]?.name]) as $tn | [$b.hooks[]?[]? | (.name // "") | select(startswith("bmad-")) | select(($tn|index(.))|not)] | unique | join(", ")' "$project_root/.claude/settings.local.json" "$HOOKS_SRC" 2>/dev/null || true)
      # `if`, not `&& echo`: an AND-list that ends false is the last command of this
      # branch, and under `set -e` that ends the whole run after printing green lines.
      if [[ -n "$dropped_hooks" ]]; then
        echo "  WARN  dropped non-template bmad- hook(s): $dropped_hooks — add them to $HOOKS_SRC (the template owns the bmad- hook namespace; hand-added project hooks do not survive sync)"
      fi
    fi

    # FLATTENED SHARED-POLICY HOME — refresh it wherever it EXISTS, regardless of the
    # skills-native flag (FG-2026-08-31, found by the delivery-owner session).
    #
    # NOTE THE VARIABLE: this loop uses $project_root. $proot is a `local` belonging to
    # sync_skills_for_project and its siblings, and referencing it here aborted the whole
    # run for all fourteen targets under `set -u` — after printing three green OK lines.
    #
    # Until now `_bmad/bmad-shared/` was only rebuilt on the skills-native path, so a target
    # that has the directory WITHOUT the flag was frozen while every other project moved on.
    # image-pipeline sat a full contract version behind on ten policy files for exactly that
    # reason — nothing missing, nothing corrupt, simply never refreshed.
    #
    # The layout question was settled by evidence rather than preference: six files installed
    # in that project point at `{project-root}/_bmad/bmad-shared/...`. The directory is
    # load-bearing there, so deleting it would break live pointers, and the honest fix is to
    # keep it current. Refresh where it exists; do NOT create it where it does not, because
    # that would silently migrate a target's layout as a side effect of a sync.
    if [[ -d "$project_root/_bmad/bmad-shared" ]]; then
      # $SKILLS_NATIVE is GENERATED and gitignored, so `-d` on it is a guard that turns
      # ITSELF OFF wherever the generator has not run — silently, and in exactly the
      # environment that matters most: a release cut from a fresh clone. Guarding on it
      # reintroduced, one level up, the very defect this block was written to fix.
      #
      # Build it, and if it cannot be built SAY SO. A condition that cannot be satisfied
      # must announce itself rather than pass quietly; that is the same rule as a receipt
      # for a delivery that did not happen, and a status call over a path git cannot see.
      if ensure_skills_native_built && [[ -d "$SKILLS_NATIVE/_shared" ]]; then
        rsync -a --delete --exclude='.DS_Store' "$SKILLS_NATIVE/_shared/" "$project_root/_bmad/bmad-shared/"
        echo "  OK    bmad-shared refreshed ($(ls "$SKILLS_NATIVE/_shared" 2>/dev/null | wc -l | xargs) policies)"
      else
        echo "  WARN  bmad-shared NOT refreshed — the generated port tree is unavailable" >&2
        echo "        ($SKILLS_NATIVE/_shared). This target keeps its existing flattened" >&2
        echo "        shared copy, which may be a release behind. Not a silent pass." >&2
      fi
    fi

  # Copy .worktreeinclude if missing
    worktree_include="$project_root/.worktreeinclude"
    if [[ -f "$WORKTREE_INCLUDE_SRC" ]] && [[ ! -f "$worktree_include" ]]; then
      cp "$WORKTREE_INCLUDE_SRC" "$worktree_include"
      echo "  OK    .worktreeinclude (created)"
    fi

    # Backfill missing config defaults
    project_config="$project_root/_bmad/bmm/config.yaml"
    if [[ -f "$project_config" ]]; then
      cfg_added=$(sync_config_defaults "$project_config" "sync")
      if [[ "$cfg_added" -gt 0 ]]; then
        echo "  OK    config ($cfg_added key(s) backfilled)"
      fi
    fi

    # Sync upstream content from reference project
    if [[ -n "$REFERENCE_BMAD" ]] && [[ "$project_root" != "$REFERENCE_ROOT" ]]; then
      upstream_synced=$(sync_upstream_from_reference "$REFERENCE_BMAD" "$project_root/_bmad" "$target" "sync")
      if [[ "$upstream_synced" -gt 0 ]]; then
        echo "  OK    upstream ($upstream_synced dir(s) synced from reference)"
      fi
    fi

    # Sync portable skills from custom/skills/
    skills_synced=$(sync_skills_for_project "$project_root" "sync")
    if [[ "$skills_synced" -gt 0 ]]; then
      echo "  OK    skills ($skills_synced skill(s) synced)"
    fi

    # Sync portable scripts from custom/scripts/ (bmad-deploy.sh, etc.)
    scripts_synced=$(sync_scripts_for_project "$project_root" "sync")
    if [[ "$scripts_synced" -gt 0 ]]; then
      echo "  OK    scripts ($scripts_synced script(s) synced)"
    fi

    # Sync custom agent personas from custom/agents/ (+ generate slash wrappers)
    agents_synced=$(sync_agents_for_project "$project_root" "sync")
    if [[ "$agents_synced" -gt 0 ]]; then
      echo "  OK    agents ($agents_synced agent(s) synced)"
    fi

    # Sync canonical git-hook entrypoints from custom/githooks/ + activate them
    # (STD-HOOKACTIVATE-001) so distributed gates are reliably WIRED, not silently off.
    githooks_synced=$(sync_githooks_for_project "$project_root" "sync")
    if [[ "$githooks_synced" -gt 0 ]]; then
      echo "  OK    githooks ($githooks_synced entrypoint(s) synced)"
    fi
    hooks_activated=$(activate_hooks_for_project "$project_root" "sync")
    if [[ "$hooks_activated" -gt 0 ]]; then
      echo "  OK    git-hook activation (core.hooksPath=.githooks)"
    fi

    # Reap stale worktrees (merged on origin/main + clean working tree).
    reaped=$(reap_stale_worktrees_for_project "$project_root" "sync")
    if [[ "$reaped" -gt 0 ]]; then
      echo "  OK    reaped $reaped stale worktree(s)"
    fi

    # Auto-generate command files from workflow.md frontmatter (custom + upstream)
    commands_target="$project_root/.claude/commands/bmad/bmm/workflows"
    cmd_total=0
    for dir in "${SYNC_DIRS[@]}"; do
      cmd_count=$(sync_commands_for_dir "$target" "$dir" "$commands_target" "sync")
      cmd_total=$((cmd_total + cmd_count))
    done
    for dir in "${UPSTREAM_WORKFLOW_DIRS[@]}"; do
      cmd_count=$(sync_commands_for_dir "$target" "$dir" "$commands_target" "sync")
      cmd_total=$((cmd_total + cmd_count))
    done
    cmd_cleaned=$(cleanup_orphaned_commands "$project_root" "$commands_target" "sync")
    cmd_total=$((cmd_total + cmd_cleaned))
    if [[ $cmd_total -gt 0 ]]; then
      cmd_msg="$cmd_total file(s) generated"
      [[ "$cmd_cleaned" -gt 0 ]] && cmd_msg="$cmd_msg, $cmd_cleaned orphaned removed"
      echo "  OK    commands ($cmd_msg)"
    fi

    # Sync missing CLAUDE.md sections
    project_claudemd="$project_root/CLAUDE.md"
    if [[ -f "$CLAUDEMD_TEMPLATE" ]] && [[ -f "$CLAUDEMD_SYNC" ]] && [[ -f "$project_claudemd" ]]; then
      added_sections=$(python3 "$CLAUDEMD_SYNC" --sync "$CLAUDEMD_TEMPLATE" "$project_claudemd" 2>/dev/null || true)
      if [[ -n "$added_sections" ]]; then
        count=$(echo "$added_sections" | wc -l | tr -d ' ')
        echo "  OK    CLAUDE.md ($count section(s) added)"
      fi
    fi

    # Write sync stamp for version tracking
    stamp_dir="$project_root/_bmad/_config"
    if [[ -d "$stamp_dir" ]]; then
      ref_version=""
      if [[ -n "$REFERENCE_ROOT" ]] && [[ -f "$REFERENCE_ROOT/_bmad/_config/manifest.yaml" ]]; then
        ref_version=$(grep -m1 'bmad_version:' "$REFERENCE_ROOT/_bmad/_config/manifest.yaml" 2>/dev/null | sed 's/.*: *//' || true)
        [[ -z "$ref_version" ]] && ref_version=$(grep -m1 '  version:' "$REFERENCE_ROOT/_bmad/_config/manifest.yaml" 2>/dev/null | sed 's/.*: *//' | head -1 || true)
      fi
      cat > "$stamp_dir/sync-stamp.yaml" <<STAMP
# Auto-generated by sync-bmad-workflows.sh — do not edit
synced_at: "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
source_branch: "${SOURCE_BRANCH:-(unknown)}"
source_revision: "${SOURCE_REV:-(unknown)}"
reference_project: "${REFERENCE_ROOT:-(none)}"
reference_version: "${ref_version:-(unknown)}"
STAMP
    fi

    # Delivered-file manifest: memory of what this sync laid down, so the NEXT
    # run can tell a propagated deletion (purge) from genuine local work (protect).
    if [[ -d "$stamp_dir" ]]; then
      compute_source_manifest > "$stamp_dir/sync-manifest.txt"
    fi

    # v6.8 dual-layout transition (opt-in via `skills_native_transition: true` in config.yaml):
    # also deliver the skills-native layer alongside the commands overlay. Overlay stays until
    # cutover (MIGRATION-v6.8-skills-plan.md Phase 5).
    if project_in_skills_transition "$project_root"; then
      deliver_skills_native_overlay "$project_root"
    fi

    # Delivery contract: report (and optionally --commit) the synced BMAD paths.
    summarize_bmad_delivery "$project_root"

    synced=$((synced + 1))
  fi
done < "$TARGETS_FILE"

# --- POST-SYNC VERIFICATION ---
if ! $CHECK_ONLY && [[ $synced -gt 0 ]] && [[ -f "$CLAUDEMD_TEMPLATE" ]] && [[ -f "$CLAUDEMD_SYNC" ]]; then
  verify_failures=0
  for target in "${seen_targets[@]}"; do
    project_root="${target%/_bmad/bmm/workflows}"
    [[ "$project_root" == "$target" ]] && continue
    project_claudemd="$project_root/CLAUDE.md"
    [[ ! -f "$project_claudemd" ]] && continue
    missing=$(python3 "$CLAUDEMD_SYNC" --check "$CLAUDEMD_TEMPLATE" "$project_claudemd" 2>/dev/null || true)
    if [[ -n "$missing" ]]; then
      project="$(basename "$project_root")"
      echo "VERIFY FAIL  $project — still missing CLAUDE.md sections after sync:"
      echo "$missing" | sed 's/^/  ↳  /'
      verify_failures=$((verify_failures + 1))
    fi
  done
  if [[ $verify_failures -gt 0 ]]; then
    echo ""
    echo "⚠  $verify_failures project(s) still missing CLAUDE.md sections after sync."
    echo "   Investigate: Python error, file permissions, or template parse failure."
  fi
fi

echo ""
if $CHECK_ONLY; then
  if [[ $stale -eq 0 ]]; then
    echo "All projects up to date."
  else
    echo "$stale project(s) out of date. Run without --check to sync."
  fi
else
  echo "Done: $synced synced, $skipped skipped, $blocked blocked"

  # Record sync timestamp for stale-session detection
  date +%s > "$HOME/.bmad-last-sync"

  ACTIVE_SESSIONS=$(pgrep -f "claude" 2>/dev/null | wc -l | tr -d ' ')
  if [[ "$ACTIVE_SESSIONS" -gt 0 ]]; then
    echo ""
    echo "ℹ  $ACTIVE_SESSIONS active Claude session(s) may be using stale workflows."
    echo "   They will be warned on next prompt. Restart sessions to pick up changes."
  fi

  if [[ $blocked -gt 0 ]]; then
    echo ""
    echo "⚠  $blocked project(s) blocked due to local-only content."
    echo "   Pull changes first, or use --force to overwrite."
  fi
fi
