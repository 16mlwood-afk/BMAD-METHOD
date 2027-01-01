---
review_date: 2027-01-01
quarter: 2027-Q1
reviewer: Claude Code (automated scheduled run)
branch: custom
scope: custom/workflows/shared/STANDARDS.md + every Home doc + memory-discipline catalog entries
method: lightweight — still-true / drifted-broke / who-uses-this (mechanical pass + spot reads)
prior_review: custom/standards-reviews/2026-Q4-review.md (2026-10-01)
---

# 2027 Q1 Standards Governance Review

> Review only — no standard was edited. **Depth note:** this run was mostly mechanical (version vs
> `contract_version`, cross-corpus path references, existence of named checkers/hooks, diffs against
> the Q4 findings) plus spot reads. Verdicts marked *(carried)* were not re-derived from scratch.
> "Refs" = number of files outside the Home doc and `standards-reviews/` that mention the Home
> file's name (search of `custom/`, `docs/`, `tools/`); counts are a rough usage signal, not exact.

## Limitation — memory-doctrine homes

> **memory-doctrine homes: NOT checkable remotely — flag for a local review.**
>
> `memory-library-discipline`, `memory-retrieval-policy` and `memory-hygiene` live in the operator's
> local `~/.claude/projects/-Users-masonwood/memory/` (`STANDARDS.md:204-210`), not in this repo.
> Not verified here. Still open since Q3.

## Standards needing attention

| Item | Verdict | Issue |
|---|---|---|
| STD-DEPLOY-001 deployment-to-prod | NEEDS-UPDATE *(3rd quarter)* | Index `Version: v1` (`STANDARDS.md:27`) vs Home `contract_version: 3` (`deployment-to-prod.md:3`) |
| STD-DELIVERY-001 delivery-to-main | NEEDS-UPDATE *(3rd quarter)* | Index `v1` (`STANDARDS.md:41`) vs Home `contract_version: 2` (`delivery-to-main.md:3`) |
| STD-PARALLEL-001 parallel-sessions | NEEDS-UPDATE *(carried)* | Index description not re-checked this run but still flagged in Q4; Home has §D (`:173`) and §E (`:193`). Also `:178` points at non-existent `custom/skills-native/_shared` |
| STD-SKILLPROV-001 skill-provenance | NEEDS-UPDATE | Still "DRAFT" though enforcement has shipped; listed in both the index and the Draft section; non-standard Home path |
| STD-FRAME-001 owner-frame | NEEDS-UPDATE (**new**) | Live standard (two workflow consumers) with no index block, no `Recent changes` entry, no frontmatter |
| STANDARDS.md (self) | NEEDS-UPDATE | Drift checker cannot see `contract_version` drift (root cause of 3 recurring flags); stale `skills-native` reference; "all 9" governance text vs 24 indexed blocks; 4 more unindexed shared docs |
| Memory doctrine (3 entries) | NOT CHECKABLE | Local review needed |

All other indexed standards: **OK** (details below).

## Per-standard findings

### STD-DEPLOY-001 — deployment-to-prod — NEEDS-UPDATE
- **Still true:** Q4 judged the content coherent with `custom/scripts/bmad-deploy.sh`; that script is still present and no commit since touches these docs in a way I could see contradicting it.
- **Drift:** `deployment-to-prod.md:3` `contract_version: 3` vs `STANDARDS.md:27` `Version: v1`. Unresolved since Q3. Because `Breaking: no` is declared (`:28`), projects get only the light note.
- **Usage:** active (19 refs; `deploy_lane_guard.py`, deploy-lane standard layers inside it).

### STD-DEPLOY-002 — deploy-lane-standard — OK
- `tools/check-deploy-lane.py` exists and runs (`--help` works); `custom/hooks/deploy_lane_guard.py` exists. Version v1/`contract_version: 1` match. Refs: 4 (low but it is a checker-backed standard, consumed via tooling rather than prose).

### STD-DELIVERY-001 — delivery-to-main — NEEDS-UPDATE
- `delivery-to-main.md:3` `contract_version: 2` vs `STANDARDS.md:41` `v1`. Unresolved since Q3. Usage active (15 refs).

### STD-PRODREADY-001 — prod-readiness-charter — OK
- Versions match (v1/1). 8 refs. Companion docs `custom/prod-readiness-handoff.md` and `prod-readiness-rollout-spec.md` still present.

### STD-WEBHOOK-001 — webhook-contract-charter — OK
- Versions match. 6 refs. Consumed by the `webhook-contract-check` audit workflow (also a STD-DIGEST-001 caller).

### STD-DIAG-001 — diagnostics-gate — OK
- Versions match. 6 refs. Short (54 lines), no contradictions found.

### STD-SRCCTX-001 — source-context-gate — OK
- Versions match. 3 refs — low, but the standard is probabilistic **by owner instruction** (`STANDARDS.md` recent-changes 2026-08-31), so low prose adoption is expected. Watch item only.

### STD-PARALLEL-001 — parallel-sessions — NEEDS-UPDATE *(carried)*
- Versions match (v1/1), 19 refs, clearly active.
- Q4's flag (index description omits §D fork-authoring collision and §E wip-register) was not re-verified line by line; §D/§E exist at `parallel-sessions.md:173,193`.
- `parallel-sessions.md:178` tells authors to check `custom/skills-native/_shared`, which does not exist in the repo (see self-assessment).

### STD-WORKTREE-001 — worktree-portability — OK
- Versions match. 25 refs (most-referenced). Hooks `worktree-edit-guard.py`, `bash_edit_guard.py`, `branch-switch-removal-guard.py` present with tests.

### STD-WAVE-001 — wave-orchestration — OK (watch)
- Versions match. Only 4 refs — lowest of the behavioural standards. Not dormant, but if it stays this low next quarter, consider DORMANT.

### STD-STACK-001 — detect-stack — OK
- Versions match. 6 refs.

### STD-HOOKACTIVATE-001 — hook-activation-standard — OK
- Versions match. Filename-match count is 2 this run (Q4 counted 13 using a broader method); `custom/githooks/` (`pre-commit`, `pre-push`, `gates.conf`) and `custom/scripts/activate-hooks.sh` all exist, so the standard is live in practice.

### STD-ESCALATE-001 — escalation-on-class-change — OK
- 12 refs. Versions match.

### STD-SCOPEROUTE-001 — scope-extension-routing — OK
- 2 refs; probabilistic by design (prose answer). Not dormant.

### STD-SCOPEREG-001 — scope-register-routing — OK
- `tools/check-scope-register.js` exists. 4 refs.

### STD-PERSONA-001 / STD-PERSONA-002 — workflow-personas / persona-placement — OK
- 17 and 8 refs respectively. Versions match.

### STD-CLOSEOUT-001 — close-out-contract — OK
- `tools/validate-close-out-contract.js` exists. 21 refs.

### STD-COMPLETION-001 — completion-contract — OK
- `tools/check-completion-disposition.js` exists. 14 refs.

### STD-DIGEST-001 — behavior-update-digest — OK
- `tools/check-digest-adoption.js` exists. 11 refs.

### STD-CLAUDE-001 — claude-md-standard — OK
- Index `v2` (`STANDARDS.md:182`) vs Home `contract_version: 1` (`claude-md-standard.md`). **Inverse direction of the usual drift** — the Recent-changes log (2026-07-23) says v2 was a non-breaking generalisation, so the Home frontmatter was probably never bumped. Low impact; fold into the version-alignment fix. Hooks `claude-md-admission-gate.py`, `claude-md-drift.py`, githook `check-claude-md-shape.sh` present. 5 refs. Verdict left OK because behaviour is enforced.

### STD-DATAFLOW-001 — dataflow-standard — OK
- Versions match. Githook `check-dataflow-map.sh` present. 2 refs (awareness-tier, enforced at the artifact by the githook).

### STD-SKILLPROV-001 — skill-provenance — NEEDS-UPDATE
- **Status is stale:** `STANDARDS.md:202` still says "Status: DRAFT (enforcement wiring in progress)" and the Home is `docs/skill-provenance-standard-DRAFT.md` (`status: DRAFT`). But commit `f2e0744c` ("skill-provenance (STD-SKILLPROV-001): warn-only linter + new-skill gate + full retrofit (#12)") shipped, and `tools/check-skill-provenance.js` exists. The enforcement the draft says is pending appears to be in place.
- **Still structurally ambiguous:** it appears in both the machine-parsable index (`STANDARDS.md:144-149`) and the Draft section (`:202`), which are documented as mutually exclusive (`:198`). Home uses `../../docs/...` rather than `shared/...` (`:147`), so the drift check cannot sync it. Recommend: decide promote-or-stay-draft, then keep it in exactly one place.

### STD-FRAME-001 — owner-frame — NEEDS-UPDATE (new)
- `custom/workflows/shared/owner-frame.md:1` declares itself "Owner Frame (STD-FRAME-001)" (14 lines, no frontmatter, no `contract_version`). Consumed by `implement/quick-spec/steps/step-01-understand.md:110` and `implement/maintenance-triage/steps/step-02-cluster-and-prioritize.md:42`.
- It has **no block in `STANDARDS.md`** and no `Recent changes` entry, so the drift check will never sync-check it and the canon's own "single index of every shared standard" claim is false for it. Also contains a date-specific worked case (22 Nov 2026) inside the standard body.

## STANDARDS.md self-assessment — NEEDS-UPDATE
1. **Drift checker blind spot (root cause of recurring flags).** `check-standards-drift.sh:46-48` reads only the index `Version:` line. `contract_version` in Home frontmatter is never compared, so DEPLOY-001 (3 vs v1), DELIVERY-001 (2 vs v1), and CLAUDE-001 (1 vs v2) drift silently quarter after quarter.
2. **Stale path.** `STANDARDS.md:244` requires a second copy at `custom/skills-native/_shared/`; that directory does not exist in the repo (nor in `check-standards-drift.sh`). Same stale reference at `parallel-sessions.md:178`.
3. **Unindexed shared docs:** `owner-frame.md` (above), `blast-radius-eligibility.md` (no `contract_version`), `producer-defect-template.md`, `tool-registry.md`, `tracker-refresh.md` (5–6 refs each). Some may be deliberately "not standards"; the canon should say so (e.g. in "Related registries").
4. **Stale governance text:** `STANDARDS.md:246` says "all 9" standards; the index now has 24 blocks.
5. **Hooks registry** (`docs/hooks-registry.md`, referenced at `STANDARDS.md:196`): nine of ten newer hooks checked are listed; `custom/hooks/format-on-edit.sh` has no mention. Minor.
6. Last change to `STANDARDS.md` is commit `52605018` (STD-DEPLOY-002); later standard-like additions (owner-frame) were not registered.

## Dormant
None this quarter. Watch: STD-WAVE-001 (4 refs), STD-SRCCTX-001 (3 refs, by design).

## Suggested follow-ups (for the operator — nothing done here)
1. Extend `check-standards-drift.sh` to compare Home `contract_version` to index `Version`, then reconcile DEPLOY-001 / DELIVERY-001 / CLAUDE-001.
2. Decide SKILLPROV-001 promote vs draft; register or explicitly exempt STD-FRAME-001 and the four other unindexed shared docs.
3. Remove/replace the `skills-native` references.
4. Local review of the three memory-doctrine homes.
