<!--
  Canonical design-brief template — rendered by steps/step-03-generate-brief.md §2.
  Extracted from the inline step on 2026-06-10 to shrink the step to its procedural
  shell (the digestibility fix from orchestration-tuning-2026-06-10-design-lane).
  Behaviour is unchanged: this is the same template text, verbatim.

  OUTCOME-FIRST SHAPE (2026-09-19, STD-BRIEF-BINDING-001 — shared/brief-binding-contract.md).
  Governing principle, owner's words verbatim: "the biggest takeaway is claude design should do the
  heavy lifting everything else is mostly advisory". The brief binds the designer ONLY through its
  Part 2 "What must be true" tests (T0 five-second answer + T1..Tn truth tests). Everything else is
  labelled advisory. The pre-2026-09-19 template is recoverable verbatim from git:
    git -C ~/bmad-method-v6 show 85d5a189:custom/workflows/design/design-handoff/brief-template.md
  Evidence: docs/design-brief-notes-evidence-2026-09-19.md in the fork.

  Template revisions since the outcome-first shape (newest last):
  - 2026-09-26 — Part 2 gains the per-DETAIL-SURFACE attention tests TD0 / TD1 / TD2 (a drawer's own
    five-second answer, its reading order, one fact once) and the "Detail surfaces" block that names
    each surface's answer, next action and reading order. Standard: shared/controls-and-attention.md
    §2a. Derived by step-01c §5f-b; rendered by step-03 §2. Inside the existing binding class — no
    style rule became binding.
  - 2026-09-27 — Part 2b, THE PRESENTATION FLOOR, becomes a second binding class (brief-binding-contract
    v2, shared/presentation-floor.md STD-PRESENTATION-FLOOR-001). Owner, verbatim: "we've left basic
    gaps to Claude Design... no font size enforcement... that yellow thing at the top, the most AI
    pattern I've ever seen". The brief now SPECIFIES a five-role type scale, spacing, colours with
    meanings, the attention plan, the summary-then-items layout and a banned-patterns list, with a
    machine block that tools/check-rendered-page.js reads. Evidence: the price-list page audit of
    2026-09-27. The §5 style floor and §5a comfort floor stay advisory for everything Part 2b does not
    name; "three font sizes or fewer" is superseded by the role scale.
  - 2026-09-28 — Part 2 gains PROJECT-MANDATED SHARED COMPONENTS (TM… rows, step-01 §3l): where the
    target project's CLAUDE.md or design policy mandates a shared component on a class of surface and
    this surface is in the class, the brief binds that the surface opens with it, reuses it rather than
    redrawing it, and keeps its honest empty states. Where none applies, the brief says so in one line.
    Also the always-on TV1 verification-pace test for any surface showing records that point outside
    the product. Both inside the existing binding class.

  - 2026-10-04 — THE BRIEF SHOWS WHAT GOOD LOOKS LIKE, AND IS SHORT WHERE THE DESIGNER READS IT.
    Owner, verbatim: "we've narrowed it down to the brief being the problem. Take this feedback and
    solve the gap." Claude Design had said the brief "told me what was forbidden and what had to be
    true, but never what good looks like". The brief now OPENS with the job, a picture of good (one
    reference screen and a short component vocabulary), five rules (vocabulary · claims versus chrome ·
    one value leads · type by position · absence is quiet), the words on screen, and a required
    self-review. Everything else sits behind the `# Reference` divider, and what only our checker reads
    (markers, policy sources, the machine copy, every count and budget, how each test is checked) sits in
    the `# Checker appendix` at the end. The five-role type scale (which set size by kind of datum) is
    replaced by four sizes set by position. Standard: shared/presentation-floor.md §12–§13; Gate 1
    B25–B35. The prior text is archived verbatim in docs/decision-design-brief-picture-of-good-2026-10-04.md.

  How to render:
  - Substitute every {variable}; honour the conditional {if …} / {for …} blocks.
  - Section order is intentional: THE OPENING (the job → picture of good → the five rules → the words
    on screen → self-review), then `# Reference` (Screen words, how the brief binds, the five parts:
    moment → what must be true → what must dominate → data and its defects → open questions, the Copy
    deck, the advisory guidance), then `# Checker appendix`. The opening carries NO checker id, count
    or machine block, and is at most 180 lines when rendered (Gate 1 B30). Existing section numbers
    (§1, §2, §2a–§2f, §3, §4–§4h, §5–§5b, §6, §7, §8) are KEPT because consumers cite them; the
    parts group them. §2e (blanks, refusals, both sides of a far-end figure) and §2f (which instance
    a figure is about) were added 2026-09-24 and are conditional, like §2a–§2d.
  - Block A/B provenance fields are decided in step-03 §1/§1a/§1b and
    shared/brief-revision-policy.md §2.
  - Quoted policy/brand-identity text is VERBATIM — no carve-outs, softenings, or
    parentheticals the policy lacks (SOURCE-OF-TRUTH PRECEDENCE, workflow.md).
  The brief's own YAML frontmatter begins at the first --- below.
  (The template is wrapped in a ````markdown fence — it is a literal to render,
  exactly as it was inside step-03 before extraction.)
-->

````markdown
---
type: design-brief
feature: {feature_name}
scope: {feature_scope}
date: {date}
author: {user_name} via design-handoff workflow
status: ready-for-design

# Block A — Revision Provenance (see shared/brief-revision-policy.md §2)
target_slug: {target_slug}               # kebab-case slug; doubles as the active-uniqueness key. Refine-screen runs use the "refine-{feature-slug}" form.
brief_status: active
revision_mode: workflow_generated
change_class: {change_class}             # original | material_revision (decided in §1a)
supersedes: {supersedes_filename}        # empty when change_class is original
superseded_by:                           # always empty on a freshly generated brief
source_workflow: design-handoff
source_run_date: {source_run_date}
policy_version_required: {policy_version}     # version of docs/design-policy.md this brief was authored against. Downstream (design-synthesize, design-implement) MUST halt or warn if the current policy version exceeds this value, since rules ratified after this brief may invalidate its assumptions. Populate from the frontmatter of the policy file resolved in step-01 (default to `0` if no policy exists — `existing` design_system variant).
last_modified_by: workflow
last_modified_date: {date}

# Surface admission — WHY this surface is entitled to exist (rendered only when {is_new_surface}).
# A brief for a route that already ships carries `surface_admission: pre-existing` and nothing more:
# this field governs ADMISSION, and re-litigating the standing estate is what makes such a policy a
# form nobody reads. Where the project keeps a scope register, `record:` points at the row that holds
# the argument and names its READER — the answers must be evaluated by someone other than their
# author, and no field here can verify that. `not-a-route` never reaches this template: step-01 §5d
# halts on it.
surface_admission:                       # `pre-existing`, or the five answers below
  outcome: {admission_outcome}           # what outcome does this surface change? (a surface that changes none is a liability)
  instead_of: {admission_instead_of}     # why a route rather than a section, a drawer, or a link on an existing surface
  standing: {admission_standing}         # who the operator is, and when they are standing in a position to open it
  already_answered: {admission_already}  # which existing surface answers this today, and why it is not enough
  retire_when: {admission_retire_when}   # the OBSERVABLE that triggers review or retirement — without it the policy governs only growth
  record: {admission_record}             # pointer to the register row carrying the argument, and who read it

# Block B — Content (see shared/brief-revision-policy.md §2)
brief_shape: outcome-first               # outcome-first | (absent ⇒ legacy). Consumers apply shared/brief-binding-contract.md either way.
page_answer: "{page_answer}"             # the one line a reader must be able to state within five seconds of the page loading (T0)
dominant: "{dominant}"                   # the ONE thing that must dominate the page; everything else is available-on-demand
truth_tests: {truth_test_ids}            # ids of the Part 2 binding tests, e.g. [T0, T1, T2, T3]. Never empty — T0 is always present. These are the ONLY things that can fail a design.
mode: {handoff_mode}                     # fresh-design | policy-delta | elevation | refine-screen — the REAL {handoff_mode}, never fresh-design as a stand-in
surface_class: {surface_class}           # page | chrome (absent ⇒ page). chrome = app-shell (nav/top-bar/sidebar/shell): page_mode is n/a and the composition/band lines below are OMITTED ENTIRELY — see brief-revision-policy.md Block B surface_class row
page_mode: {page_mode}                   # operational | analytical | detail — or n/a iff surface_class: chrome
route: {route}                           # primary route this brief targets (chrome: the shell's scope anchor, normally "/")
surface_part: {surface_part}             # sub-surface within route — a tab/section/panel inside the page (kebab, e.g. raw-records); "" when this brief IS the route's whole primary surface. With route (normalised) + mode it forms the surface identity that keys the active-uniqueness invariant (brief-revision-policy.md §2.6). §13 lookup drawers are NOT surfaces — never give them a surface_part.
{# When surface_class == chrome: OMIT the composition_provenance, composition, and band_provenance lines entirely (absent by design — policy invariant 1a). #}
composition_provenance: {composition_provenance}   # policy-default | recommended-alt (decided in §5a; recommended-alt names a job-fit composition in §4a and was veto-surfaced)
composition: {composition}               # ADVISORY — a suggested starting composition, never a pass/fail contract (brief-binding-contract.md §4). Machine-readable key the design-implement bundle→brief conformance gate (step-01 §SHARED.1b) reports a departure from AS A NOTE. Default = the page_mode default (operational→worklist | analytical→chart-led | detail→record-view). When composition_provenance is recommended-alt, set the named job-fit composition from §4a as a kebab key (e.g. scanner-terminal, single-item-stream, source-co-present). A NON-default composition (e.g. a clerk scan station) is the signal that the gate must verify the bundle expresses the JOB LOOP (scan→feedback→tally→close), not a centered hero card.
band_provenance: {band_provenance}       # inherited | recommended-new | recommended-drop | none
disclosure_model: {disclosure_model}     # three-layer | n/a — <why this surface carries no audit contract>. Decided in step-01 §3h (disclosure pass). `three-layer` REQUIRES a rendered §4h assigning every element family to a layer — see shared/disclosure-layer-contract.md D7. The trigger is an AUDIT/PROVENANCE CONTRACT (the design owes evidence, source, freshness, derivation, conflicts, override authorship or audit history for a value the operator commits to), NOT the mere presence of metadata: a timestamp column is not an audit contract. Absent on a surface whose §2 names those obligations is gate class (i) in step-03.
{# analytics_archetype is REQUIRED iff band_provenance ∈ {inherited, recommended-new}; omit the line entirely otherwise. #}
{if has_analytics_band}
analytics_archetype: {analytics_archetype}   # trend | distribution | composition | ranking | coverage | flow | waterfall | single-metric | correlation
{endif}
{# shell_role is the page-shell & role contract. REQUIRED whenever the app has more than one role/shell (e.g. clerk vs owner); OMIT the whole block for a single-role app where every surface shares one shell. The chrome fields are ADVISORY for the DESIGN; the data-protecting half of forbidden_chrome (e.g. "a clerk never sees owner money or approvals") MUST ALSO be written as a Part 2 truth test — that test is what binds. design-implement's IMPLEMENTATION-side check (an ancestor layout injecting forbidden chrome at runtime, step-02 §1a / step-03 §2d) is build fidelity and is unchanged. #}
{if has_shell_role}
shell_role:
  required_shell: {required_shell}       # the layout / route-group the surface MUST render under (e.g. clerk | owner | authenticated). Verbatim where the design draws it.
  required_chrome: {required_chrome}     # the chrome this surface MUST carry (e.g. "clerk header — 'Bison Management / Receiving — receive station' + role chip 'Clerk'"). Reproduce verbatim on the rendered frame.
  forbidden_chrome: {forbidden_chrome}   # chrome that MUST NOT appear on this surface (e.g. owner global nav, financial/approvals views). An ancestor layout injecting any of these OVER this surface is a Tier-1 shell violation — the owner-nav-on-a-clerk-station case.
{endif}
frames: {frames_list}                    # SUGGESTED frames — ADVISORY (brief-binding-contract.md §4). Machine-readable list of the §7 Surface Inventory ids (e.g. [receive-station, active-session-workspace, matched-shipment-lookup]). Which frames to draw is the designer's call; a suggested frame not drawn is a NOTE downstream, never a failure. Keep ids identical to the §7 table. NEVER empty: at minimum the primary frame.
{# In refine-screen mode the following four fields are REQUIRED. In every other mode (fresh-design, policy-delta, elevation) they MUST be omitted entirely. #}
{if handoff_mode == "refine-screen"}
screen_review_ref: {review_artifact_path_relative_to_repo_root}
targeted_changes:
  {for each entry in {targeted_changes_list}}
  - region: {region_name}
    rationale: "{V-ID} — {one-line summary}"
  {end for}
{if collapse_occurred}collapse_note: "{which V-IDs collapsed and why}"{end if}
unchanged_regions:
  {for each entry in {unchanged_regions_list}}
  - region: {region_name}
    note: "{one-line reason this region is protected}"
  {end for}
deferred_violations:
  {for each V-ID in {deferred_violations_list}}
  - {V-ID}: "{reason deferred — out of scope, mechanical-only, IA decision, etc.}"   # advisory V-IDs ONLY — a Binding: truth violation is never deferred
  {end for}
{end if}
---

# Design Brief: {feature_name}

## For Claude Design

> **Repository:** **{github_repo_url}** (branch: `main`). Connect to THIS repository: Claude Design reads THIS brief from the repo **by the path below** (do NOT paste the brief body into a chat) and reads the files it references. Terminal-native alternative: `design-synthesize` reads this brief locally with no Claude Design round-trip.
>
> **This brief:** `{github_repo_url}/blob/main/{output_path_relative_to_repo_root}`
>
> **Revision provenance** follows `brief-revision-policy.md` in the shared design workflow docs. Consumers (design-artifact-loop, design-synthesize) validate the provenance frontmatter at intake; do not hand-edit this brief into a scope or intent change — re-run `design-handoff` instead.
>
> **Repo read protocol (the bias filter — obey exactly):** this brief deliberately omits the current layout; **the repo does NOT** — it contains the current UI's implementation. {If feature_scope == "redesign": Read ONLY the files named in §8. The current view's markup/component files are listed there as **DO-NOT-READ** — opening one to "understand the feature" anchors you to the exact layout this brief withholds, and the failure mode is invisible (a re-skin renders as confidently as a fresh design). Everything the design needs is in this brief; if something is missing, that is a brief defect — say so rather than reading the view.}{If feature_scope == "new": there is no existing screen for this surface, so repo reading cannot anchor you — read the brief and the files it names, then design fresh.} This is distinct from Claude Design **system setup** (`onboard-design-system`), where the live repo / current screens must NEVER be the seed. *(This rule is kept because it is about bias, not over-constraint — it governs what you read, not what you draw.)*

**Scope:** {feature_scope — "new" = design from scratch, "redesign" = rethink existing}

---

## The job

{page_moment — one paragraph. The operator, the event that sends them here, the question in their head when the page loads, and the action they take next. Written as a moment, never as a list of outputs. E.g. "You open this page because you suspect the prep is holding less than you paid for. You need to know how many purchases are missing and which ones to chase."}

**Within five seconds the reader can say:** {page_answer}

**The one thing that leads the page:** {dominant}

You do the composition. This document opens with what good looks like and five rules: design to those. Everything after the line marked *Reference* is there to look things up in. The appendix at the very end is our own checker's copy, and you do not design to it.

## Picture of good

{if {picture_of_good.reference}}**Reference screen:** {picture_of_good.reference.surface} — `{picture_of_good.reference.where}`. Accepted by {picture_of_good.reference.accepted_by}.

Open it before you draw anything. **Take from it:** {picture_of_good.reference.borrow}. **Do not copy:** {picture_of_good.reference.not_copy}. It sets the vocabulary and the level of finish, never the layout.{if {picture_of_good.reference.is_this_surface}} It is the latest accepted version of this same surface, so it is the one file about this surface you may open; the do-not-read list in §8 still covers the rest.{endif}{else}**There is no reference screen for this brief.** {picture_of_good.none_reason — why no accepted surface exists, in words, e.g. "This is the first designed surface in the product, so nothing has been accepted yet."} Work from the component vocabulary below and the product's design system, and say in your notes what you used as your bar.{endif}

**Component vocabulary — build from these before inventing one:**

{for c in {picture_of_good.vocabulary}}- **{c.component}**, for {c.use}
{endfor}

## The five rules

1. **Use the product's vocabulary.** The reference and the components above are the product's visual language. The current layout of *this* page is still withheld, so you compose it fresh. You do not compose it from nothing.
2. **Claims are word for word; chrome is yours.** A claim asserts a fact: a value, its qualifier, a figure, a state word. It ships as written. Chrome is structure: column headers, section labels, group names, row labels, markers such as *Not counted*. Add it, word it and drop it as a good interface needs. A label never carries a fact.
3. **One value leads.** Each item names the one value that leads it. Everything else on the item is secondary. A caveat stays with its figure, at lower weight.

   | Item | Leads | Secondary |
   |---|---|---|
{for f in {focal}}   | {f.item} | {f.leads} | {f.secondary joined ", "} |
{endfor}
4. **Type by position.** One typeface. Four sizes, set by where the text sits: {type_scale.answer.size}px for the page's lead line, {type_scale.sectionHeading.size}px for a block's lead line, {type_scale.body.size}px inside an item or row, {type_scale.caption.size}px for anything secondary. Size never follows what kind of thing the text is, and a line of text is never two sizes. The value that leads a row is heavier, not larger.
5. **Absence is quiet.** A value that is not there (*{absence.example — a real one from this surface, e.g. "no figure in this sample"}*) is set at {type_scale.caption.size}px in {absence.colour}, never at full weight. It still says which kind of absence it is.

## The words on screen

You never write the words for a field. Each one arrives already split, for every state it can be in, in *Screen words* (the first section of the Reference): a **value** (what a buyer would say: one to four words, or a number with its unit), an optional **qualifier** (three words or fewer, set small and grey under the value, only where the value could be misread) and a **basis** (the full sentence, which appears only in the opened record). The value leads. If a field reaches you as one sentence, that is a defect in this brief: say so, do not split it yourself.

- **Frozen, word for word:** every value and every qualifier.
- **Must appear, placed and styled by you:** the basis, in the opened record.
- **Yours:** section headings, column headers and row labels, starting from the label list in *Screen words*.
- **Voice:** say *you*, never *the owner* · none of the system's own words · short dates on screen ({voice.short_date_example — e.g. "4 Oct"}) · one idea per line, no semicolon in a value · a missing value is one of the fixed grey words, never a sentence and never a dash · a bad state is one word plus its reason in grey · an action is an instruction (*{voice.action_example — one of this surface's own}*) and a question is a question.

{for e in {screen_words.examples} — the first two only}> *"{e.raw}"* becomes **{e.value}**{if e.qualifier} with *{e.qualifier}* under it{endif}; on open: *{e.basis}*
{endfor}

## Before you deliver — self-review

This is part of the job. Do it before you hand anything over.

1. Render the draft and take a screenshot.
2. Judge the screenshot against the five rules, one at a time.
3. Read every row aloud, as if on the phone to a colleague. A row that sounds like a log entry, a sentence defending itself or a field name fails. If the words are yours (a label, a heading), rewrite them. If they are frozen (a value, a qualifier), flag the row instead of rewording it.
4. Ask: **would this ship at a good product company?** Judge the draft as a product. If the answer is no, fix it and go back to step 1.
5. Deliver, with one line saying what the review changed.

The tests in Part 2 say what must be true of the finished design. Passing them is not the goal. A product someone would ship is.

---

# Reference — read as needed

*Look things up here. Nothing below changes the job above. If anything below seems to hand the type sizes, the leading value or a frozen claim back to you, the opening wins.*

## Screen words — every field, in every state, already split

*Written by the producer of the data, from the real source: {screen_words.source — the export, table or sample the words were read from, with its date}. Nothing here is invented. Where a value could not be derived the row says so and why. The implementation supplies the same three parts per field and state; the page never derives a value from a basis sentence.*

| Field | State | Value — frozen | Qualifier — frozen | Tone | Basis — appears in the opened record |
|---|---|---|---|---|---|
{for f in {screen_words.fields} — one row per field AND state}| {f.field} | {f.state} | {f.value — 1–4 words or a number with its unit, no semicolon; or "cannot derive: <why>"} | {f.qualifier or "—"} | {f.tone: ink | muted | warning | destructive} | {f.basis} |
{endfor}

**Tones:** {for t in {screen_words.tones}}{t.tone} is {t.colour}{endfor}. A bad state is one word in the destructive tone, with its reason as the grey qualifier.

**Missing values — fixed words, in grey, never a sentence and never a dash:** {if {screen_words.missing}}{for m in {screen_words.missing}}*{m.word}* ({m.means}){endfor — one per kind that can occur here: nobody looked · we asked and there is nothing · does not apply · nothing set yet · any other kind this surface has}{else}no field on this surface can be missing: {screen_words.missing_none_reason}{endif}.

**Your moves, and the phrase for each:**

{if {screen_words.actions}}{for a in {screen_words.actions}}- {a.move}: **{a.phrase}**
{endfor}{else}*The reader has no move on this surface: {screen_words.actions_none_reason}.*{endif}

**Whose move it is, in one word each:** {screen_words.whose_move joined " · " — the reader, each other party, and nobody; only the reader's own is set in the warning tone. Or "nothing here waits on anybody: <why>"}

**Labels for the opened record** (yours to change; written as the reader's questions, never as field names): {screen_words.opened_labels joined " · " — section names, then row labels; or "nothing opens on this surface: <why>"}

**Never confuse these. The two strings differ at rest, in the value or the qualifier, never only in the basis:**

{if {screen_words.distinctions}}| This | Is not this | What each tells the reader |
|---|---|---|
{for d in {screen_words.distinctions}}| {d.a} | {d.b} | {d.means} |
{endfor}{else}*No look-alike states on this surface: {screen_words.distinctions_none_reason — how that was checked}.*{endif}

**Worked examples, from the real data:**

| The data sentence as it arrives | Value | Qualifier | Basis |
|---|---|---|---|
{for e in {screen_words.examples}}| {e.raw} | {e.value} | {e.qualifier or "—"} | {e.basis} |
{endfor}

## How this brief binds you

> **"the biggest takeaway is claude design should do the heavy lifting everything else is mostly advisory"** — the product owner, 2026-09-19.

Three things bind you. **The opening**: the five rules and the frozen words. **Part 2, "What must be true"**: a short list of outcomes a finished design either meets or does not. **Part 2b, the presentation floor**: the four type sizes, the spacing and colours, what sits at the top, the summary-then-items layout and a list of banned patterns, all decided for you. Everything from the **Advisory guidance** heading down is advice: take it, trade it, or ignore it for a better idea, and say what you did in your notes. A rule kept only for consistency with the rest of the product is marked **[tradeable]**.

```
  answer:       {page_answer}              # T0 — a reader states this within 5 seconds of the page loading
  dominant:     {dominant}                 # the ONE thing that leads; everything else is available-on-demand
  binding:      {truth_test_ids}           # the Part 2 tests
  route:        {route}
  mutations:    {mutation_posture}         # none (read-only) | the jobs the operator must still be able to do (each is a Part 2 test)
  suggested:    frames {frames_list} · composition {composition} · page_mode {page_mode}   # ADVISORY — yours to change
```

**Five of the Part 2 tests are on every brief — TC1, TC2, TA1, TA2, TF1.** Every action control can say what its press tells the system that the system does not already know · no sentence instructs an action the page gives no way to perform · the most emphasised thing is the most consequential thing · no fact is said twice at rest · no system fault is rendered as a category of the operator's work.

{if {detail_surface_orders}}**Every drawer or panel answers its own question — TD0, TD1, TD2, once per detail surface.** Within five seconds of it opening a reader can say that item's answer and the one thing to do next; it reads answer → evidence → provenance and audit, the last collapsible or visibly secondary; and no fact appears on it twice unless the brief says why. The Part 2 "Detail surfaces" block names each surface's answer and order.{endif}

*How each test is checked, and by what, is in the checker appendix. Contract: `shared/brief-binding-contract.md` (STD-BRIEF-BINDING-001).*

---

## Part 1 · The moment

*Who opens this page, after what, to decide what, and the page's answer (T0), are stated once: in **The job**, at the top. If a first-time reader cannot say that answer within five seconds of the page loading, the design has failed, however complete it is.*

## 1. Feature Purpose

**What this feature does:** {feature_purpose — the problem it solves, NOT what the page looks like}

**Route:** `{route path}`

**What the user needs to accomplish:**
{user_goals — domain outcomes, NOT UI actions. "Spot invoices near deadline" not "click the overdue tab."}

**Capabilities the design must support:**
{must_support_capabilities — jobs the operator must be able to accomplish, as outcomes. Each one is carried into Part 2 as a reachability test ("the operator can …"); WHERE and HOW it is reached is yours. If the design cannot express one of these, that is a gap to flag — not to drop silently. Omit this subsection only when the surface genuinely has no capabilities beyond the primary goals above.}

**Deliberately not carried forward (logged drops):**
{Render this subsection ONLY when `{dropped_capabilities}` is non-empty (a redesign that consciously sheds or relocates a capability the current surface had). One bullet per entry: the capability (outcome phrasing) · why (`relocated` to which sibling surface / `obsolete` / `out-of-scope-by-design`). This makes every drop an explicit, on-the-record decision the designer and the user can see — the design need NOT build these, but they are documented, not silently absent. Omit the subsection entirely when `{dropped_capabilities}` is empty.}

**Typical data volume:** {counts in domain terms}

**List rendering (§5g — advisory):** {if list_rendering_verdict and list_rendering_verdict != "single-render"}**{list_rendering_verdict}** is suggested for the primary list — {list_rendering_rationale}. How you keep a growing list usable is yours; what is binding is the Part 2 test that no row is silently cut off.{else}{if list_rendering_verdict == "single-render"}single-render — {list_rendering_rationale} (a hard ceiling justifies rendering all rows).{else}n/a — not a list surface.{endif}{endif}

## 3. Who Uses This

{user_context — role, job-to-be-done, frequency, emotional state}

**Design implication:** {one sentence connecting user context to design priority}

---

## Part 2 · What must be true — the binding tests

Each row is an outcome a finished design meets or does not. None of them tells you how to pass it — that is yours. A test written as a mechanism ("annotate every figure inline", "a permanent band at the top") is a brief defect; say so.

| Id | A finished design passes if… |
| --- | --- |
| T0 | A reader who has not seen the page can state **{page_answer}** within five seconds of it loading. |
| TC1 | {tc1_statement — every action control on THIS surface can name what its press tells the system that the system does not already know. Name this surface's controls from §4f-c, and name the `{background_work}` the design must not turn into a control, e.g. "no control on this page re-runs the marketplace check — that runs on its own and the page says when it last ran".} |
| TC2 | {tc2_statement — no sentence on THIS surface instructs an action the surface gives no way to perform. Name the instructions this surface's data forces it to write, e.g. "where a row says the price is below the floor, the row carries the control that changes it — or the sentence states the fact and stops".} |
| TA1 | {ta1_statement — the most emphasised thing on THIS surface is the most consequential thing on it, and no consequential control is dressed as an inconsequential one. Name the surface's single most consequential control (usually an irreversible one from §4f-c).} |
| TA2 | {ta2_statement — no fact is stated twice on THIS surface at rest. Name the two or three facts this surface will be most tempted to repeat — a group's blocking reason restated per row, a two-authority disagreement said in two voices, a per-figure caveat that belongs to the page.} |
{for d in {detail_surface_orders}}| TD0-{d.slug} | Within five seconds of **{d.surface}** opening, a reader who has not seen it can state **{d.answer}** and the next thing to do: **{d.next_action}**. Its opening line is true on its own for a reader who stops there, and reaches the answer or its deciding figure within about twelve words. |
| TD1-{d.slug} | **{d.surface}** reads in the order the Detail surfaces block names for it: the answer and next action first, then the evidence in its stated rank, then provenance and audit — collapsed or visibly secondary. Every level (first line, group heading, item first line) is true on its own, and a caveat that changes what a figure means stays beside that figure. |
| TD2-{d.slug} | No fact appears twice on **{d.surface}** when it opens{if d.justified_repeats}, except {d.justified_repeats_short}{endif}. Most tempting to repeat here: {d.repeat_risks}. |
{endfor}| TF1 | {tf1_statement — no system fault is presented as a category of the operator's work on THIS surface, and no control exists only to compensate for one. Name each `{fault_categories}` entry and its non-operator owner.} |
{if {outward_links_present}}| TV1 | Every record or claim on this surface that points outside the product — {outward_link_kinds — name them for THIS surface, e.g. "each supplier's website, each quoted source page"} — opens its target in one action, in a new tab, visibly a link at rest; the list can be checked top to bottom without opening a detail surface. Full wording: the TV1 block below the table. |
{endif}{for t in {truth_tests}}| {t.id} | {t.statement — an outcome, e.g. "A reader can never mistake a stale or partial figure for a current one, including when they screenshot a single row."} |
{endfor}

{if {outward_links_present}}
### TV1 — the verification-pace test, in full

> TV1 — Verification pace (on every brief whose surface shows records that point outside the product: a site, a source page, a document, a partner record). Wherever such a record or a claim about it is shown — a list row, a quote, a failed read, a detail surface — the thing it points to opens in one action, in a new tab, and is visibly a link at rest, not only on hover. No URL is printed as text that cannot be followed; a URL inside an error or reason renders as a short link, and a URL inside a verbatim quote keeps its exact characters but is followable. A reader can check every item's outward link top to bottom without opening a detail surface, and the list scans as one line per item. Reviewer check: run down the list and open each item's outward link with no drawer opened; then search the render and one opened detail surface for any unclickable URL. Either failing fails the test. Why: a general 'the owner can do every job' test never fails a surface on this, and a page whose claims cannot be checked quickly will not get checked.
{else}
*TV1 (verification pace) does not apply: {outward_links_none_reason — one line, e.g. "this surface shows no record that points outside the product"}.*
{endif}

### Project-mandated shared components

{if {mandated_components}}*The project requires the components below on this class of surface (step-01 §3l). Each is a Part 2 test above (`TM…` ids, also in `truth_tests`). Where the component goes, how big it is and what surrounds it are yours; replacing it with markup that imitates it, or dropping one of its empty states, is not.*

| Id | Component (reuse it — do not redraw it) | Why this surface is in the class | Empty states it must keep | Source — the project's words |
|---|---|---|---|---|
{for m in {mandated_components}}| {m.id} | `{m.component}` at `{m.component_path}` | {m.because} | {m.empty_states} | {m.source} |
{endfor}{else}*{mandated_components_none_reason — e.g. "No mandated shared component applies — the project names none." or "No mandated shared component applies — the project mandates <component> on <class>, and this surface is not one: <because>."}*{endif}

{if {detail_surface_orders}}
### Detail surfaces — each one's answer, and the order it is read in

*These blocks are what TD0, TD1 and TD2 above are checked against. They name an ORDER, never a layout:
whether the evidence is a list, a table, two columns or a sentence, and whether provenance collapses,
moves to a tab or drops to a quieter weight, is yours. If you merge or split these surfaces, the tests
follow the record each one shows, not the frame name. A caveat that changes what a figure means
(a value that was not read, a basis, a floor) is evidence, not provenance: it ranks with the figure it
qualifies and is never the thing collapsed. Sources: `controls-and-attention.md` §2a, which carries
in `amazon-removal-assistant`'s R7 ("a reader who stops at the first line is not misled") and its
twelve-words-to-the-first-figure budget.*

*Advisory, `[tradeable]`, and candidates for the owner's pending decision on binding style (none can
fail your design): emphasis by weight or size rather than capitals, with capitals kept for a lead-in
clause and for references; a label quieter than its value. Type follows the opening's rule 4 here as
everywhere: one typeface, size by position, so the answer leads by position and weight, and codes,
money and counts sit in the same face with tabular figures. Cited in `controls-and-attention.md` §2a.*

{#
  WORKED EXAMPLE — how a block reads when it is right. Kept in a template comment so it guides the
  author and never ships inside a brief. Source: the owner's review, relayed 2026-09-26, of a line-detail
  drawer on brand-source-finder's supplier price-list page, for "Oral-B Pro 3 3000 Black".

  What the drawer did (the failure the three tests exist to catch): a market block of eight label/value
  pairs at equal weight — price basis, 90-day Buy Box ("blank — none, or not read"), price floor, offers,
  rank drops 30/90 and 180/365, reviews, sales rank — in monospace beside sans labels; a "How it was
  matched" block printing the matched listing three times ("Matched listing", "Figures are about", and
  "Found by" repeating "Method"); and "the line as the supplier wrote it" giving section/row and "Issues:
  none" the same room as price and stock. Nothing said what to do with the line or where to look first.

  The same drawer as a block (illustrative figures — a real brief takes each value from the data model and
  each ranking from the owner's decision, never from this example):

  **Line detail — one supplier line, e.g. Oral-B Pro 3 3000 Black** (`line-drawer`)
  - Answer: whether this line is worth buying at the supplier's price, in one phrase — e.g. "margin
    clears the floor at this price" / "no margin at this price" / "cannot tell: the market was not read".
  - Next action: the one decision the owner takes on the line — e.g. "add to the order" or "skip the
    line"; "cannot tell" names the missing read as the next action instead.
  - Reading order:
    1. The answer and the next action.
    2. Evidence, ranked by how much each would change the decision:
       a. the supplier's unit price against the price we could sell at, and the margin between them —
          these ARE the decision;
       b. the price floor, and whether the sell price clears it — flips the answer on its own;
       c. whether the Buy Box price was actually read, or is blank because nobody read it — a blank
          that means "not read" changes the answer to "cannot tell", so it outranks everything below,
          and as a caveat on a figure it is evidence, never collapsed into provenance;
       d. how fast it sells (rank and rank drops over 30/90 and 180/365 days) and how many offers
          compete — changes the quantity and the confidence, rarely the yes/no;
       e. the supplier's stock — caps the quantity, never the answer;
       f. reviews — context, lowest.
    3. Provenance and audit — collapsible or visibly secondary: which listing the line was matched to
       and how (stated ONCE), the price basis, the supplier's section/row, and the issue check.
  - Justified repeats: none. The matched listing is stated once, in provenance; "Figures are about"
    and "Found by" are the same fact and fail TD2 if they reappear.
  - Most tempted to repeat: the matched listing (three times in the drawer reviewed), the method
    name, and the price basis once per figure instead of once for the block.

  Its three tests, as tests (never as a layout):
  - TD0-line-drawer — within five seconds of the line drawer opening, a reader can say whether this
    line is worth buying at the supplier's price, and that the next thing to do is add it or skip it;
    the drawer's opening line reaches that verdict (or the margin that decides it) within about twelve
    words, and does not mislead a reader who reads nothing else.
  - TD1-line-drawer — the drawer reads answer and next action first; then price/margin, floor,
    whether the Buy Box was read, sales velocity and competition, supplier stock, reviews, in that
    rank; then how it was matched, the price basis and the supplier's own section/row, collapsed or
    visibly quieter than the answer. "Issues: none" is audit and never outranks price and stock.
  - TD2-line-drawer — no fact appears twice on the opened drawer: the matched listing once, the
    matching method once, the price basis once for the block.
#}

{for d in {detail_surface_orders}}**{d.surface}** (`{d.slug}` — {d.kind}, opened from {d.opened_from})
- **Answer:** {d.answer}
- **Next action:** {d.next_action}
- **Reading order:**
  1. The answer and the next action.
  2. Evidence, ranked by how much each would change the decision:
     {for e in d.evidence}{e.rank}. {e.fact} — {e.why_it_ranks_here}
     {endfor}
  3. Provenance and audit — collapsible or visibly secondary: {d.provenance}
- **Justified repeats:** {d.justified_repeats — each fact allowed to appear twice, with the reason; or "none"}
- **Most tempted to repeat:** {d.repeat_risks}
- **Where this came from:** {d.source — the data fields, the owner decision it serves, and any answer the user supplied in step-01c §5f-b}

{endfor}
{endif}

{if {preserved_claims}}
### Preserved claims — what a redesign may move, but may not lose

*Each row below IS one of the Part 2 tests in the table above — same ids (`TP…`), carried in
`truth_tests`. They are set out separately because they are the only tests that guard against something
being **taken away** rather than something being **put in**.*

**Why this list exists, and why nothing else in the brief catches it.** Every other rule here tells you
what not to do, and a prohibition is visible the moment it is broken: the banned thing is on the render
and a reviewer sees it. A **stripped** claim is invisible afterwards. Nothing on the page is wrong —
there is simply less of it, and the shorter version looks *better*. A page that quietly totals what
cannot be totalled reads as cleaner than the one that refuses to. That asymmetry is why this is a list
with tests against it rather than a sentence of encouragement.

**The worked case, from this business in September 2026.** A margin cell read `24.1% · floor is 30.0%`.
A redesign kept the number and dropped the qualifier. The cell was still true. It had stopped saying the
line was six points under the owner's own floor — which was the only reason anyone opened the page.

**Asserted over your RENDERED OUTPUT, never over a component, a wording or a position.** Move a claim
into a drawer, fold it into a sentence, change its type size, say it once for a group instead of once
per row, give it a shape nobody here thought of — all legal, all expected, and the point of a redesign.
What is not legal is a render in which the claim can no longer be read. A reviewer checks the claim; how
you said it is yours.

| Id | The claim that must survive, in words | Where it lives today — orientation only, NOT where it must live | What a reader wrongly concludes without it |
|---|---|---|---|
{for c in {preserved_claims}}| {c.id} | {c.claim — e.g. "a margin figure says the floor it is measured against"} | {c.today — the current surface's treatment, or the §2 / §2b / §4d field that supplies it} | {c.cost — the false belief the omission produces, not "information is lost"} |
{endfor}
{endif}

**Where these come from (so nothing binding is invented and nothing true is dropped):** the data's own defects (§2: missing ≠ zero, observed vs declared vs assumed, two authorities kept apart, §2e's three kinds of blank and both sides of a figure owed to a far end), the claims a redesign must not strip (the preserved-claims list above), the finance truth constraints (§2b `must_not_infer`), the runtime honesty budget (§2c — the page never claims more liveness than its transport delivers), analytic and decision honesty (§4d/§4e — no fabricated interval or distribution, derived never shown as stored), the audit contract (§4h obligations restated as outcomes — "every figure's source is inspectable"), the capabilities in §1 (reachability), a data-protecting role boundary (from `shell_role`), and the truth-and-data rules of the project design policy (money basis, no invented figures). **TD0 · TD1 · TD2 are present once per detail surface** (the Detail surfaces block above; `controls-and-attention.md` §2a) — a drawer, expanded row, record panel or side sheet answers its own question, in a named order, saying each fact once. **TM… rows are present once per project-mandated shared component whose class this surface is in** (step-01 §3l — the project's own CLAUDE.md or design policy), and the "Project-mandated shared components" block above says which, or says in one line that none applies. **TV1 is present on every brief whose surface shows records that point outside the product.** **TC1 · TC2 · TA1 · TA2 · TF1 are present on every brief** and come from `shared/controls-and-attention.md` (STD-CONTROLS-ATTENTION-001) — they govern whether a control exists, how loud anything is, and what the page treats as work. The type scale, spacing, colours, what sits at the top, the layout pattern and the banned patterns are NOT here — they bind in **Part 2b** below. Everything else about look and composition is in the Advisory guidance.

---

## Part 2b · The presentation floor — binding, and specified for you

*Standard: `shared/presentation-floor.md` (STD-PRESENTATION-FLOOR-001). These things are decided for
you, because a page was rejected in September 2026 when they were not: the headline and every row's
figure came out the same size, provenance filled the top, and an amber notice box said the next action
a third time. Composition, chrome and everything not named here are still yours.*

**Values from:** {floor_source — "project design policy §N" | "project tokens `{design_system_pointer}`, mapped role by role" | "fork default (the project declares no scale — see Part 5)"}

### 1. Type — one typeface, four sizes, set by position

| Position | Size | Weight | What sits here |
|---|---|---|---|
| the page's lead line | {type_scale.answer.size}px | {type_scale.answer.weight} | {type_scale.answer.use} |
| a block's lead line | {type_scale.sectionHeading.size}px | {type_scale.sectionHeading.weight} | {type_scale.sectionHeading.use — the name over a group, or the one value that leads an opened record or a block} |
| inside an item or row | {type_scale.body.size}px | {type_scale.body.weight}; heavier for the value that leads the row | {type_scale.body.use — names, values, figures and sentences alike} |
| secondary | {type_scale.caption.size}px | {type_scale.caption.weight} | {type_scale.caption.use — the basis under a value, an absent value, the footer} |

No other size exists on this surface, and no size is chosen by what kind of thing the text is: a
figure, a code and a sentence on the same line are the same size. **A line of text is one size.** The
page's lead line is used once. One typeface throughout; figures use its tabular numerals where they
sit in a column.{if {type_policy_conflict}} *The project's design policy asks for a second face for {type_policy_conflict.what} ({type_policy_conflict.source}). That is the project's rule and it stands on this surface; it is listed in Part 5 as a conflict with type by position. Size still never changes within a line.*{endif}

**An absent value** is set at the secondary size in {absence.colour}, and still says which kind of
absence it is (§2e).

### 2. Spacing and colour

**Spacing:** {spacing_scale — e.g. "4 · 8 · 12 · 16 · 24 · 32 · 48px"}. Every margin, padding and gap
comes from it; the gap between groups is visibly larger than the gap inside one.

| Colour | Value | Means | Never means |
|---|---|---|---|
{for c in {colour_set}}| {c.name} | `{c.value}` | {c.means} | {c.never} |
{endfor}

One secondary grey. An accent means *someone must act and nobody is acting yet*; it never means
"important". Every text colour meets WCAG AA (4.5:1, 3:1 at large sizes) on its ground, in both themes.

### 3. Where the user looks — the attention plan

1. **The top is the answer:** {page_answer}, carrying its deciding figure within twelve words, on the
   element marked `data-answer`.
2. **The next action is said once, inside the answer's line or directly under it, in body weight** —
   {next_action_once}. Not in a box, not repeated in a side panel.
3. **The first actionable item is {first_item}**, marked `data-first-item`, fully visible at **1440×900**
   and starting in the top 40% of the screen. No more than **{prose_above_first_item} words** sit above it.
4. **Provenance and audit go to the {provenance_to}, never the top:** {provenance_items — e.g. "the FX
   rate and its source, the data dates, the import stamp, the file name and run id, the 'figures before
   freight' note"}. A caveat that changes what a figure means is the one exception: it stays beside that
   figure, once.

### 4. Layout — a summary, then items, detail on open

A one-block summary first, then the items as scannable **{item_pattern}** (each marked `data-item`)
showing at most **{at_rest_fields} fields at rest**: {at_rest_field_names}. Everything else about an item
is on open. This is not a ledger: a column per field, a row per record, every field at rest, is the
pattern this brief exists to replace.

### 5. Banned on this surface — a design that uses one fails

1. **Tinted notice or callout boxes** — a block of prose on a pastel or coloured fill, usually with a
   matching thin border, a small radius and a bold lead-in word. The rejected example:
   `border:1px solid oklch(0.62 0.13 70); background:oklch(0.98 0.02 85)` around *"Next: get Spain →
   Leipzig priced. It is question 1 on the right…"*.
2. **Coloured edge stripes** — a 2–4px coloured border on one edge of a card or block.
3. **Stacked badges** — two or more pills or chips on one item.
4. **All-caps labels** — capitals for emphasis or as a label (`CHECK`, `SKIP`); acronyms are fine.
5. **The same fact twice** — a sentence repeated, a clause restated down every row, one question asked
   in three places. Most tempting here: {repeat_risks}.
6. Also: a banner or hero strip above the items, a stat-card grid as the opener, an identifier as a row's
   label or a sentence's subject, a size chosen by kind of datum, two sizes on one line, and an absent
   value at full weight.

### 9. Completeness — what you would otherwise have to guess

*Each item below is something a designer once had to guess (`shared/presentation-floor.md` §8).*

1. **Order of every ranked list** — evidence first, then size. {for o in {ordering}}**{o.list}:**
   {o.tiers joined " → "}; within a tier, {o.thenBy}.{endfor} {or "No list on this surface is ranked."}
2. **Truncation** — {for t in {truncation}}**{t.field}** may be shortened; **{t.mustSurvive}** is
   never cut. Near-identical items in the data: {t.nearDuplicates}.{endfor} {or "Nothing on this
   surface is truncated."}
3. **Every state in every view** — one row per state × view; a cell is a layout, "same as <state>",
   or "cannot arise: <why>". Empty, loading and error are always rows.

   | State | View | Layout |
   |---|---|---|
{for s in {states_matrix}}   | {s.state} | {s.view} | {s.layout} |
{endfor}
4. **Widths** — {for r in {responsive}}**{r.width}px:** {r.layout}{if drawer} The drawer
   {r.drawer}s the page.{endif} {endfor}
5. **Feedback after an action** — {feedback.position}; {feedback.look}; stays {feedback.duration};
   wording: {feedback.wording}. {or "Nothing on this surface is an action."}
6. **This brief's notation is not the page's.** {notation.notLiteral}. On the page:
   {notation.separators}.

**The brief is self-contained.** Every claim you ship is in *Screen words* or the Copy deck (chrome is
yours to add), and every view this brief mentions is described here. Nothing is "as it is" and nothing is "in the earlier brief": if you
find a view or a claim you cannot draw from this document alone, that is a brief defect — say so.

### 10. Below the first item — every section has a form, none is running prose

*The owner, on a design that ended in six paragraphs of caveats, five open questions and a six-line
footer: "looks like text printed on a screen with no thought."*

| Section (`data-section`) | Kind | Form | What shows at rest |
|---|---|---|---|
{for s in {sections}}| {s.name} | {s.kind} | {s.form} | {s.at_rest — rows: "a few short labelled rows, a label then a phrase; the why on open" · disclosure: "closed, showing: {s.summary}" · message-block: "closed, showing: {s.summary}, with {s.controls}" · footer: "a couple of lines, then {s.disclosure}"} |
{endfor}

No section is written as paragraphs. Caveats are short labelled rows. Held questions, provenance,
method notes and skipped lines are closed behind a one-line summary. A message to send is a closed
message block with Copy and its channel. The footer is a couple of lines at rest. A note about this
brief (*sample*, *stand-in*) is never a section of the page, and provenance never sits in the body.
{if exemptions}Another party's own words ({quoted_sources}) are kept exactly and marked as theirs.{endif}

### 11. Label/value lists — a grid, not text in rows

{for g in {row_groups}}**{g.name}**{if g.view} (on `{g.view}`){endif}: columns {g.columns}. One value per
row, right-aligned on one edge in tabular numerals: money, a count or a few words, never a sentence.
{if note}A short explanation under the label, at the secondary size. {endif}{if status}At most one state word per row, from {g.statusValues}, never repeating the value. {endif}Rows sit {g.rowGap}px apart, lines inside a row {g.innerGap}px apart. Total: {g.total}.

| Label | Value | State | Explanation |
|---|---|---|---|
{for r in {g.rows}}| {r.label} | {r.value} | {r.status or "—"} | {r.note} |
{endfor}
{endfor}
Never in a row group: {internal_words}.

---

## Part 3 · What must dominate

**The one thing that leads:** {dominant}

**Belongs together:** {belongs_together — the groups of items that are read or acted on as one thing, each group named in the reader's words with its members listed; items in one group sit in close proximity and are sized and coloured as one unit. Never one flat list of everything the page carries.}

**Available on demand — demoting these is legal, and expected:** {on_demand — everything else the page carries, named plainly. E.g. "the 598 matched rows, the full mirror, every document date, VAT basis, lot ids, raw exchanges — all reachable, none competing." Hierarchy is made by demoting things; this list is your permission to demote them.}

*The three layout questions this part answers before any screen is laid out: what matters most (the lead above), what belongs together, what can wait (on demand). Source: @memorisely, reel DgpjrX_NZsi (7 Dec 2026): skip them and the result tends to be a list dressed up as a UI.*

---

## Part 4 · The data, and its defects

Facts about the world, not instructions about pixels. What each feed contains, what it cannot tell you, which figures are derived, and where the gaps are.

## 2. Domain Data

Fields are in domain language. Grouping, derivation, and presentation are design decisions — not prescribed here.

### {EntityName}
{one-line purpose}

| Field | Type | Nullable | Notes |
|---|---|---|---|
| ... | ... | ... | {only genuine notes: units, value domains, FK targets} |

{Repeat per entity. Minimal set — only entities this feature touches.}

**Volumes:** {real-world counts in domain terms}

**Relationships:** {plain-English facts about how entities relate — NOT grouping structures}

**Derivation inputs:** {raw fields the designer can derive from — NOT pre-computed outputs}
- {e.g., "deadline date per country — the design can derive urgency however it sees fit"}
- {e.g., "row-level status enum — the design can derive progress rollups however it sees fit"}
- {e.g., "row-level net + vat amounts in a currency — the design can derive totals however it sees fit"}

**Nullable fields needing empty-state treatment:** {list} — and §2e says which of the three different facts each blank is, because they are not one empty state.

**Age, dwell and "N days ago" figures — which clock each one counts on:** {age_field_clocks — one line per elapsed-time figure this surface can show or derive, each declared **working** or **calendar**. **Working days** answer *how long has a person or a partner had to act* — a box stalled at the warehouse, a service ordered and not started, a message with no reply. Nobody works the weekend, so a weekend is not delay. **Calendar days** answer *how old is this fact* — a stale export, a claim deadline, a charge accruing per day: the world moved on whether or not anyone was working. **The test is one question: did a human have to act for the clock to matter?** The two are not interchangeable, and the error runs one way — counting a weekend as delay manufactures urgency, and the action it invites is chasing a partner on a Monday morning for work ordered on Saturday, which costs a relationship rather than a number (this business, 2026-09-14: seventy-three fittings ordered on a Saturday, reported on the Monday as "two days, not alarming yet"; it was none). Where the design derives an age itself rather than rendering one the data supplies, that derivation is carried into Part 2 as a test. / OR "— none: this surface shows no elapsed-time figure."}

### API Surface

{api_surface — endpoints, methods, brief response descriptions. Implementation reference only.}

---

## 2a. Linked records & lookups

{Render this section ONLY when `{linked_records_inventory}` is non-empty. Omit entirely — no heading, no placeholder — for a true leaf surface that references no record owned by another surface.}

**What binds here (carried into Part 2):** every value below IS a record owned by another surface. A reader must be able to reach that record's own fields from here without losing their place, and any related field shown on this surface is **read through the relation, never re-keyed** — so it can never disagree with the record it came from. That is a data-truth test.

**What is advice (§13 of the project design policy, style half — [tradeable]):** the product's usual way of meeting that test is expand-in-context — acting on the reference opens the foreign record in a right-side drawer *over* this surface, with its own fields and links, and "Open full {sibling} page →" as a quiet secondary action; the affordance is a quiet link, never a button, pill or chip. Use it, or propose something better and say why.

| Foreign reference | Owns it (surface · route) | Suggested way to reach it (advisory) | Inline lookups (read-only, read through the relation) |
|---|---|---|---|
| {identifier as shown} | {sibling surface · `/route`} | {acting on it → the {foreign record} expands in the §7 drawer over this surface, its own fields shown; "Open full {sibling} →" secondary inside it} | {related fields pulled through the relation, or "—"} |

{One row per entry in `{linked_records_inventory}`.}

**Richness (advisory):** where you give a foreign record its own drawer, show the fields the relation actually needs (a `warehouse` opened from an order shows code/type/status/location AND what is routed through it for this order), not identity alone. The "Inline lookups" column is that field set; `—` means the record genuinely carries nothing past identity. Each suggested lookup drawer appears in §7 as a suggested frame — drawing it is your call.

---

## 2a-x. Quick actions & deep links to outside systems — advisory

{Render on every `page` run. When `{outbound_lookups}` is empty, render this heading plus the one-line stated reason from step-01 §3a-x and nothing else — the reason shows the question was asked.}

These are checks the operator already does by hand against a system outside this product — copying an identifier, opening a new tab, searching for it. A **deep link** lands straight on the result (a search already run, a record already open); a **quick action** is that check reduced to one click. They are quality-of-life (QoL) affordances: they save effort on a routine check and change nothing about what this surface decides.

| Entity | Identifier | Outside system | Deep-link pattern | Precedence | Prominent when |
|---|---|---|---|---|---|
| {entity} | {identifier} | {target system} | `{url_pattern}` | {e.g. "EAN first; title is the fallback"} | {row state where it is the likely next move, or "always quiet"} |

{One row per entry in `{outbound_lookups}`.}

**Form (the same quiet-link rule as §2a and policy §4):** each one is a quiet, labelled external link that opens in a new tab, and its label says where it goes ("Search Amazon UK by EAN", not "Search"). Never a CTA button, coloured pill or chip, and never louder than the surface's own decision. Where a row's "Prominent when" state holds, the link may sit closer to the eye in that row — still a link. Placement is your call.

---

{if {is_finance_surface}}
## 2b. Finance semantics & accounting truth

*This surface is finance-shaped ({finance_report_type}). The semantics below MUST survive the
blank-canvas redesign — they describe meaning the design must preserve, never how to lay it out.*

**Column semantics (what each value means):**
{for s in {finance_column_semantics}}
- `{s.column}` — {s.group} · {s.meaning}
{endfor}
Quantities and monetary values are distinct concepts — never present them blended in one field.

**Exception states the design must be able to represent** (somewhere in the journey — these are
outcomes, not a prescribed panel):
{for e in {finance_exception_expectations}}
- {e}
{endfor}

**Accounting-truth constraints (must NOT be inferred):**
{for m in {finance_must_not_infer}}
- {m}
{endfor}

**Open questions — unresolved definitions (do NOT guess these; surface them in the user's journey
or as workflow questions):**
{for u in {finance_unresolved_assumptions}}
- {u}
{endfor}

**Terminology — use consistently:** {finance_terminology}


---
{endif}

{if {ledger_view}}
## 2d. Ledger archetype — which view this is

**This surface is: `{ledger_view}`** — one of `not-a-ledger` · `register` · `running-balance`.

*The archetype test that produced it: are the rows **movements over time on an account**, and is a column
**meant to be summed**? A table that merely sorts by a date is a worklist, and a route's NAME is not evidence.*

{if {ledger_archetype_policy_source}}
Archetype rules are defined in **`{ledger_archetype_policy_source}`** and apply to this surface in full.
Read that section — it is the source of truth; the notes below are the shape, not a substitute.

{if ledger_view == "running-balance"}
- **Sort: OLDEST-FIRST (date-ascending).** A cumulative column only builds correctly reading DOWN the page.
  This is the one sanctioned exception to a most-recent-first default — state it on the artifact.
- **The running balance is per-account, per-currency, chronological — or it is not shown.** Where the active
  sort or a mixed account/currency would make it wrong, show the honest not-applicable token, never a
  confidently-wrong number.
{endif}
{if ledger_view == "register"}
- **Sort: MOST-RECENT-FIRST**, and **no running balance is shown, by design.** Say so on the artifact —
  a suppressed balance that is merely absent reads as an oversight. Do not add a cumulative column without
  re-testing it against the per-account / per-currency rule.
{endif}

- **Money and balance columns:** right-aligned, monospace, `tabular-nums`, fixed decimals — the decimal
  points must form ONE vertical rule. That alignment is what makes it read as a ledger and not a grid.
- **A true zero and a not-applicable are DIFFERENT FACTS** and must render differently. A blank that could
  mean either is dishonest.
- **Corrections are appended, never applied in place.** A wrong line is corrected by a NEW entry that points
  back at what it corrects; the design must have somewhere for that linkage to be seen. A correction that
  does not point back is an orphaned figure.
- **Direction is never carried by colour alone** — two columns, or Dr/Cr, or parentheses. Colour-only fails
  the status system and WCAG 1.4.1.
{else}
**No ledger archetype is defined in this project's design-policy chain.** The classification above is
recorded because it is true regardless of policy; **no archetype rules are asserted here**, and none have
been imported from another project. See Open Questions.
{endif}
{endif}

{if {is_live_process_surface}}
## 2c. Runtime behavior contract

*This surface's primary job is watching/controlling a **long-running in-flight process**. The temporal
semantics below MUST survive the blank-canvas redesign — they describe what changes over time and what
the operator can do about it, never how to lay it out. The binding half is carried into Part 2 (the page
never claims more liveness than its transport delivers; "done with exceptions" is never presentable as
"done clean"). Each lifecycle state is offered in §7 as a SUGGESTED state-variant frame — drawing the
states that change what the operator sees is strongly advised; which ones you draw is your call.*

**Run lifecycle (from the implementation's own state machine):**

| State | What is true in it | Operator's question | Legal control verbs |
|---|---|---|---|
| {state} | {what the process is doing / has done} | {e.g. "is it still working?", "what failed?"} | {pause / resume / cancel / retry / none} |

{One row per lifecycle state in `{runtime_behavior_contract}`. Transitions and triggers as a short plain-English list below the table.}

**Per-item states (including every failure/partial lane):** {per-item states — throttled, held, load-error, retrying, skipped, missing-at-source, … Partial failure is the normal case, not an edge case; the design must make "done with exceptions" distinguishable from "done clean" at a glance.}

**Update transport & staleness (honesty constraint):** {how the surface learns of change — pushed message / storage listener / poll — and its cadence. The design may only promise the liveness this transport delivers: if the display can be N seconds stale, the design must not present itself as real-time. State the staleness budget explicitly.}

**Control verbs (outcomes, with real semantics):** {each verb the operator has over a run in flight, with what it actually does — e.g. "stop the run without losing completed work (cancel drains in-flight items)", "resume a paused run from where it stopped". Never buttons — jobs.}

**Progress signals available (derive from these — presentation is the design's):** {the raw signals — counts by state, per-item/per-marketplace telemetry, timing data, run-report/history data. No progress-bar, spinner, or log-panel prescription here.}

**Unresolved runtime semantics:** {the unresolved entries from `{runtime_behavior_contract}` — e.g. what cancel does to in-flight items, whether a run is resumable. Do not resolve them by guessing the data; they are also listed in Part 5, where sketching two options is invited. Omit the block when none.}

---
{endif}

{if {blank_semantics} or {far_end_figures}}
## 2e. When there is no number — blanks, refusals, and figures owed to a far end

**What binds here (carried into Part 2):** the three facts a blank can carry never render as one empty
state, and a figure owed to a far end shows both sides as figures. **What is advice:** how a blank, an
unknown or a refusal is *treated* — wording, weight, placement, type — is yours; the last part of this
section is what the product has found works, offered as advice.

### A blank is three different facts, and only one of them has been checked

| It means | Render it as | Never |
|---|---|---|
| **We asked and the answer is nothing** | a true zero, or an explicit "none" | — |
| **Nobody looked** | UNKNOWN, with the reason beside it — e.g. *"the marketplace has not been read since Tuesday"* | a zero. An unread far end is not an empty one. |
| **It does not apply** | a not-applicable token, distinguishable from both of the above | a bare blank, which could be any of the three |

A designer's instinct is to collapse all three into one tidy empty state. That is a data-integrity
failure rather than a style choice: **a zero says we checked**, and only one of the three has been.

{for b in {blank_semantics}}- `{b.field}` — a blank here means **{b.kind — asked-and-empty | nobody-looked | not-applicable}** ({b.reason})
{endfor}

### A figure owed to a far end shows both sides

```
Boxes — ours 32 · Amazon holds 0 · NOT SENT — Amazon has none of it
```

**Not "ready". Not "pending". Not "nothing has been sent"** — all three are equally true of a file
nobody will ever receive. A count here and a count there cannot be read as one fact, and a reader
cannot weigh the two unless both are on the page as figures.

**The far end's unknown is not its zero.** A zero means we asked them and they hold none. A null means
nobody asked, and it renders as UNKNOWN with *"that is not zero"* beside it.

**Incident this came from (this business, September 2026).** A run reported *"box list ready — 32 boxes,
97 machines"* and, separately, *"packing information not submitted"*. The reader took them for the same
fact. Amazon held **zero**: the work was done and had gone nowhere, and nothing in the output let anyone
weigh it.

{for f in {far_end_figures}}- **{f.figure}** — ours from {f.ours_source} · theirs from {f.theirs_source} · an unread far end here means {f.unread_meaning}
{endfor}

### A refusal is content to be designed, not an empty state to minimise — advisory

Where the producer **will not** give a figure, that refusal is usually one of the most important facts on
the page, and *"no total is given — the two authorities are not reconcilable"* occupies a cell as readily
as a number does. Design it. Give it the room the figure would have had.

**The objection, and its answer.** *"The summary band needs a single hero figure the producer will not
supply."* That holds only against a **one-figure** band. A band carrying two or three reads is not broken
by one of them refusing — it is carrying a real finding. Redesign the band before you design the refusal
away.

This half is advisory because it is a judgement about weight, and weight is yours. What is **not**
advisory is that the refusal survives at all: if it matters, it is a preserved claim in Part 2.

---
{endif}

{if {instance_populations}}
## 2f. Which one is this figure about — advisory

**A figure about one instance of something there can be more than one of carries that instance beside
it** — in the same sentence or the same row, in **words**, with any code riding along at the end.

**The designed page that produced this rule (this business, 2026-09-14).** A page was headed *"On the
pallet now: 46 machines, 151 cm of a 165 cm cap"*. Every figure was correct. None of them could be
looked up. The shipment held **97** machines across two pallets, and 46 read as the shipment. The page
was not scopeless either — its standfirst said *"DE Leipzig, as of 14 September"*, so it named a place
and a moment and felt scoped. **Place and date are not an instance.** At one pallet they read as a
scope; at six they read as nothing, and the population only grows.

**A footer is not good enough.** Nobody reads a footer before a headline, and the headline is what gets
forwarded — a screenshot of one row travels without the page around it.

**Carry the counter-rule or this one does damage: it is NOT a licence to lead with identifiers.** A bare
`PD-003-P2` as the subject of a sentence fails the same reader just as badly — a lookup key is not a
fact about the business. Identity is the thing said in **words**, carrying whatever distinguishes it
from its siblings, with the code last for whoever needs to look it up.

```
Never  — "On the pallet now: 46 machines."     nothing says which pallet
Never  — "PD-003-P2 carries 46 machines."      the reference has become the subject
Right  — "Pallet 2 of 2 on this draft carries 46 machines; the shipment is 97."
```

**The test, and it takes one deletion.** Strike the instance and read the sentence again. If it still
says what it is about, the instance was a qualifier and it stays. If it collapses into nothing, it was
the subject — say the thing in words instead, and let the reference qualify it.

| Figure family | How many there can be | What distinguishes one, in words |
|---|---|---|
{for p in {instance_populations}}| {p.figure_family} | {p.population} | {p.distinguisher} |
{endfor}

**Why this is advisory and not binding.** Where a mis-scoped figure would make a reader believe
something false — the 46-for-97 case exactly — it meets the binding contract's own one-question test
(`shared/brief-binding-contract.md` §2) and the brief author writes it as a Part 2 test instead; the
table above then says which rows were promoted. Everywhere else it is craft, and a gate keyed on it
would fire on every legitimate sentence in a lane and be switched off within a week.

---
{endif}

## 2g. The states, and what this surface renders in each — material, not a list of names

**What binds here: nothing new.** This section is MATERIAL handed to you, not a test you can fail. The
binding half — every state × view with its layout — is Part 2b §9 item 3; this section shows you what
each state looks like. §7
already offers the state frames as suggestions, and any claim that lives in a state is already a Part 2
test. What this adds is the one thing a frame NAME cannot carry — what the surface actually looks like
when it is in that state, and where you can go and see it for yourself.

**Why it is here, and the reason matters more than the table.** A designer redesigns the page they can
SEE. Everything honest about an operational surface lives in the states that only appear when something
has gone wrong: nothing found, a far end unreachable, a figure nobody could ask for. Those are exactly
the states nobody screenshots, because to screenshot one you have to break something on purpose. So a
handover assembled from whatever happened to be on screen is a handover of the populated page — every
time, however carefully the rest of it is written.

**The round trip this cost (this business, 2026-09-25).** A board's brief named its state frames
correctly, and the conformance gate later failed the returned design by those names. The material that
travelled with the brief was one snapshot captioned *"the page as it renders today"* — full of rows,
with the far end answered — plus a UI review of the same populated morning. The design came back good
and dropped five preserved claims, **every one of them living in a state that had never been on
screen**. The designer's own departures list is the evidence this was invisible rather than declined:
four departures were flagged for the owner, and a missing state was not among them.

| State | What is true in it that is not true elsewhere | How to see it | The material |
|---|---|---|---|
{for s in {state_material}}| {s.state} | {s.what_is_true} | {s.how_to_see — the route, dev flag, fixture, seeded record or query that renders it; or "no route — {why}"} | {s.material — a path to a capture that travels with this brief, or **NOT CAPTURED — {reason}**} |
{endfor}

**Three rows are on every brief, whatever else the surface does** — with nothing in it, with a far end
unreachable, and mid-load. Those three are not a property of a live-process surface; they are a property
of any surface that reads anything. Where one genuinely cannot arise here, the row says so and why — it
is never dropped, because a dropped row and an unconsidered one read identically.

**`NOT CAPTURED` is a legitimate answer and is often the right one.** Breaking a far end on purpose to
photograph it can cost more than the picture is worth. What is not legitimate is the row being absent.
**Read one as an invitation rather than as permission to skip:** the state is still contracted wherever
§7 frames it or Part 2 claims it — all the row tells you is that you will be drawing it from the
description instead of from a picture, so the description is worth reading twice.

**The honest limit, said plainly rather than implied away.** No field can make a handover *contain* a
state the sender never captured. This one requires that every state be **named** and its absence
**declared**: it converts a silent omission into a visible one, and that is the whole of the available
mechanism. Nothing here checks that a capture is current, that it shows what it claims to, or that the
state it shows is the one that mattered.

---

## Part 5 · Open questions — unfenced

These are undecided. **Do not skip them, and do not hold back from drawing them.** Where the honest answer is a sketch rather than a sentence, sketch it: pick **two** of the questions below and show two options for each, side by side, with a line on what each option costs. A reviewer resolves a question fastest by seeing it answered two ways.

{for q in {open_questions}}- **{q.question}** — {q.why_open: what is unknown, and what would settle it}
{endfor}
{Collect every open question the passes produced — finance unresolved assumptions (§2b), runtime semantics (§2c), interaction semantics (§4f), operator/policy collisions (§4f), ledger archetype gaps (§2d), viewport ambition pending (§4g), and any design policy rule whose binding/advisory classification was ambiguous (brief-binding-contract.md §2). Never fence one off with "do not draw anything for this".}

## 6. Design Ask

{Use ONE of the following based on `{handoff_mode}`.}

**--- VARIANT REFINE: `{handoff_mode}` = "refine-screen" ---**

> This is a refinement, not a redesign. The information architecture and task model are stable. The fixes below come from the screen review, each marked with its binding: a **truth** fix restores a Part 2 test and must be met; an **advisory** fix is the review's recommendation and your call — say where you took a different route. Produce variants for the listed edge states. Do not propose new IA, new components, or alternate layouts unless required to land one of the three fixes. The page should remain recognizable.

**Source diagnostic:** `{review_artifact_path}` — generated by `design-review --artifact` on `{date}`. This is the ground truth; do not invent additional issues.

### Fixes (truth first, then advisory; in priority order)

{For each item in `{refine_focus}`:}

**{N}. {short-name}** *(binding: {truth — Part 2 {test id} | advisory — your call}; severity: {hard failure|major|minor})*

- Location: `{file:line}`
- Question this fix unblocks: {question_blocked from artifact}
- Direction: {before_class} → {after_class}
- {why this is the top fix — one sentence from artifact}

### Suggested edge-state variants

{For each item in `{required_variants}` (the screen-review names these; drawing them is strongly advised, and each is advisory unless it is also a Part 2 test):}

- **{state}** — design implication: {why this needs explicit treatment}

### Peer patterns to port

{For each item in `{peer_steals}`:}

- From `{peer_path}`: {pattern} — port by {action}.

### Do NOT break

The audit found these aspects already work. The refinement must preserve them:

{Bullet list from `{already_fine}`}

### Scope guardrails (refine-screen)

- Do NOT redesign the IA, the task model, or the navigation. Those are out of scope for this round.
- Do NOT propose new components unless one of the three fixes genuinely requires it.
- Do NOT add a "get radical" alternative — see step-01 of `design-review` for that conversation; refine-screen is bounded by design.
- DO produce the edge-state variants where they help — the review asked for them, and a variant that changes what the operator sees is the cheapest way to show a fix works.
- These guardrails bound the SCOPE of this refinement round; they are not pass/fail criteria for the design. Only Part 2 is.

**--- VARIANT FRESH: `{handoff_mode}` = "fresh-design", "policy-delta" or "elevation" (or unset) ---**

{Write the ask using the mode-specific pattern below, then append 3-5 feature-specific questions.}

**Structure:**

> {Mode-specific framing sentence (see below).}
> {Scope directive (see below).}
>
> Questions your design should answer:
> {3-5 feature-specific questions derived from user goals + data shape}

**Mode-specific framing:**

If `{page_mode}` = **operational:**
> Design this page for a user whose main job is to process work accurately and efficiently.

If `{page_mode}` = **analytical:**
> Design this page for a user whose main job is to understand what changed, why it changed, and where to investigate further.

If `{page_mode}` = **detail:**
> Design this page for a user whose main job is to read and act on one record — understand its current state, edit its fields, and take the next action on it — having arrived here from a worklist.

**Scope directives (append after the framing sentence):**

- **new + branded:** "Answer the moment in Part 1 and pass the tests in Part 2. The product's visual identity (section 4 points to it) is the natural starting point; everything else is yours."
- **redesign + branded:** "The current implementation was developer-built without a design process. Start fresh from the moment, the tests and the data. The product's visual identity and reference pages (section 4) are the natural starting point, not a cage."
- **new + existing:** "Answer the moment and pass the Part 2 tests. The visual direction in section 4 and the style floor in section 5 are advice. Everything else is yours."
- **redesign + existing:** "Start fresh from the moment, the tests and the data. The visual direction and style floor below are advice."
- **new + external:** "Apply **{design_system_name}** as your starting system."
- **redesign + external:** "Apply **{design_system_name}** as your starting system. Ignore existing CSS tokens in the repo."

---

**Hard rule: questions must be derived from the data model and user goals only — never from current UI sections, labels, or grouping structure.** If a question names the current grouping logic, the current tabs, the current panels, the current summary blocks, or the current page breakdown, it is leaking. If it names the job to be done, it is safe.

**Page-mode rule for questions:**
- Operational questions should be about processing, review, exception handling, and workflow progress.
- Analytical questions should be about trend detection, comparison, anomaly diagnosis, and drill-to-evidence.
- Detail questions should be about single-record legibility, field grouping, inline edit/action affordances, and how state and next-action are surfaced on one record.
- Questions must not mention current tabs, panels, cards, sections, or grouping structures from the existing implementation.

**Good questions for operational pages:**
- "How does the user quickly find items needing action among a dense set of records?"
- "How does the interface make workflow state and exceptions immediately understandable?"
- "How does the design support both precise row-level review and efficient bulk throughput?"
- "How does filtering help the user narrow the work queue without clutter or loss of context?"
- "How does the page remain calm and trustworthy while supporting operational urgency?"

**Good questions for analytical pages:**
- "How does the page help the user spot trends, changes, or anomalies quickly?"
- "How does the interface support comparison across time periods, segments, categories, or entities?"
- "How does the user move from summary insight to underlying evidence without losing context?"
- "How does filtering define the scope of the analysis without turning the page into a control panel?"
- "How does the page maintain visual consistency with the rest of the product while still feeling analytical?"

**Bad questions** name the current UI's structure (disguised layout instructions — do NOT use):
- "How should the per-country view work?" ← names the current grouping
- "How should the quarter tabs behave?" ← names the current tab structure
- "Where should the sidebar grouping be arranged?" ← names the current panel layout
- "How should the bulk action toolbar work?" ← presupposes a toolbar

**Questions and Part 5 are one list to the designer.** The 3–5 questions above and the Part 5 open questions are both invitations: the designer may answer any of them in sketch form, and two options for two of them is the invited default.

---

## Copy deck — every string a person reads on this surface, screened

**Two kinds of string, and they are owned differently.** A **claim** asserts a fact: a figure, a caveat, a status, an empty-state or refusal sentence. It ships as written, as do the values and qualifiers in *Screen words*. **Chrome** is structure: a section heading, a column header, a row label, a group name, a marker such as *Not counted*. The chrome rows below are a starting point: reword them, add ones this deck never listed and drop ones you do not need. A label that carries a figure or a status has become a claim.

**What "word for word" covers:** every value and qualifier in *Screen words*, the action phrases there, and every row below marked *claim*. A basis sentence must appear in the opened record; where it sits and how it is styled are yours. Nothing else is frozen. If a claim cannot be set well as written, keep it and say so in your notes; do not reword it to fit a space or a count.

A string built from data is listed once as its template (`{n} lines need a look`); a family of sentences a producer system writes is listed once per shape. Every string, claim or chrome, yours or ours, is screened again before merge (`shared/on-screen-copy-screen.md`, STD-COPY-SCREEN-001).

**The screen, per row:** (a) humanized under the `writing:humanize-text` rules · (b) the owner, who was not in the build, can say what it means and what to do from the string alone · (c) none of: verdict, disposition, lane, gate, route, provenance, identity test, figure-listing, precondition, settle, rests on, `CHECK`/`SKIP` as bare codes, an ID as the subject · (d) the replacement adds no claim or cause that *What it means* does not carry.

| # | Where | Kind | Current | What it means | Ships as | Screen |
|---|---|---|---|---|---|---|
{for s in {copy_deck}}| {s.n} | {s.where} | {s.kind: claim | chrome} | {s.current or "—"} | {s.means} | {s.ships_as} | {s.screen: e.g. "a✓ b✓ c✓ d✓"} |
{endfor}

{State the count: "{copy_deck_count} strings ({copy_deck_claims} claims, {copy_deck_chrome} chrome); {copy_deck_changed} reworded from the current surface." A surface with no text says so in a sentence; the section is never omitted.}

---

## Advisory guidance — the designer's call

**Everything from here to §7 is ADVISORY** (`shared/brief-binding-contract.md`) — **except what Part 2b already fixed.** Where anything below appears to leave the type scale, spacing, colours, the top of the page, the item layout or a banned pattern to you, Part 2b wins. It is here because it is useful: the product's visual system, suggested frames, the page-mode default composition, and the style floors the product usually holds to. None of it can fail your design. Where you depart from it, say so in your notes and say why — a departure is reported downstream as a note, never as a failure. Rules marked **[tradeable]** exist for consistency across the product rather than for correctness: trade them against a better idea when you have one.

**Token, pill and colour detail is not restated in this brief.** It lives in the project's design system — `{design_system_pointer}` — and you read it there.

## 4. Visual Direction

{Use ONE of the following variants based on `{design_system}`:}

**--- VARIANT A: `{design_system}` = "branded" (brand identity document exists) ---**

> This project has an established visual identity, and it is the natural starting point — advisory, not a cage. **The system itself — type scale, colour and status tokens, badge/pill pattern, component patterns, spacing and radius — lives in `{design_system_pointer}` and is not restated here.** Read it there. Where you depart from it, say so in your notes; a departure is a note downstream, never a failure. Truth rules the policy carries (money basis, no invented figures, and the like) are not here — they are Part 2 tests.

### Visual Personality

{Copy section 1 from brand identity verbatim — personality statement, register, density, "what it's NOT". This is direction, not tokens; it helps the designer more than a token list does.}

### Where the system lives (read these, they are not copied here)

- **Typography, colour and status tokens, component patterns, spacing:** `{design_system_pointer}` — sections {brand_identity_system_sections, e.g. "§2 Typography · §3 Colour & status · §4 Components · §5 Spacing"}.
- **Status mapping for THIS feature [tradeable]:** the product usually expresses every state through its small fixed status set (e.g. danger / warning / success / neutral) rather than a unique colour per state. The feature's states are: {feature_states — plain list, e.g. "failed read · missing from the prep · matched · waiting"}. Map them through the system, or — as the owner's review of the TheFBAPrep page found — say most of them in a sentence instead of a pill. Either is legitimate; what is binding is only a Part 2 test such as "a failed read is never mistakable for a successful one".

### Reference Pages

{Copy section 6 from brand identity — internal gold-standard pages with routes and why}

### External Influences

{Copy section 7 from brand identity — named products and what to borrow/avoid}

**--- VARIANT B: `{design_system}` = "external" ---**

> This page uses the **{design_system_name}** design system as its starting system ({design_system_pointer}). Do NOT use the CSS tokens in the codebase — those are developer placeholders.

**Structural constraints (still apply):**
- App shell: {fixed shell elements}
- Navigation: {where this page lives}

**--- VARIANT C: `{design_system}` = "existing" (no brand identity, no external system) ---**

> No project design policy was found. The existing product's tokens live in `{design_system_pointer}` (the token file) and the patterns observed on other pages are listed below — advisory starting points for **visual continuity with the existing product**. Where the existing system has gaps, restraint usually serves: neutral surfaces, sparing colour, type and density appropriate to the data.
>
> **Note for the project team:** Creating a `docs/design-policy.md` will replace this generic fallback with the project's actual visual language. Without one, the designer must reverse-engineer intent from raw CSS values.

### Tokens

Read them from `{design_system_pointer}` — not restated here.

### Patterns from Other Pages

{existing_patterns — from OTHER pages in the app, NOT the target feature}

### Reference Pages

{reference_pages — internal pages to reference for visual consistency}

---

## 4a. Page Mode — a suggested starting composition (advisory)

*Everything in §4a is a suggested starting point from the job analysis. Layer, order, persistence, and whether the page is table-first, chart-led, a station or a stream are the designer's call. The binding half — what the operator must be able to decide and never be asked blind — is in Part 2.*

{First, if `{composition_provenance}` = "recommended-alt", emit the composition-override block below — it leads §4a and supersedes the "Composition:" line of the page-mode block that follows. If `{composition_provenance}` = "policy-default", OMIT the override block entirely and emit only the page-mode block.}

**--- Composition override (include ONLY if `{composition_provenance}` = "recommended-alt") ---**

> **Primary composition for this surface: {named job-fit composition from `{composition_rationale}`} — NOT the `{page_mode}` default.**
>
> This surface is `{page_mode}` (it {one-line work description}), but its job is {dispensed / comparison-first / single-item / verification-against-a-source — from the §5a answers}, so the policy's default {table-first worklist / chart-led / record-view} composition is the wrong *primary* shape. Design the primary surface as **{named composition}**. {One or two sentences making it concrete for this feature — e.g. for an operational override: "a full-width single-item decision surface the operator streams through, with the worklist demoted to a deliberate triage/backlog view, not the home screen." For a `detail` verify-against-source override: "a source-co-present verification layout — the extracted record and its source document (receipt / email / PDF) rendered together with the source sticky, so the operator's eye moves value ↔ source; the source must NOT collapse once extraction completes."} This is a suggestion from the job analysis (design-handoff §5a, confirmed with the user on {date}); where the page-mode block below states a default "Composition:", THIS suggestion is the better starting point. Both are yours to replace.

**--- Operational cockpit checklist (include ONLY if `{composition}` = "operational-cockpit") ---**

> **Operational cockpit — apply the `operational-cockpit` skill (canonical doctrine).** This surface is a triage queue feeding a single-item decision workspace (project design-policy §6 "Operational cockpit"). The **`operational-cockpit` skill is the single source of truth** for this archetype — design, synthesize, and review against that skill; do NOT restate a partial checklist here. Its floor (M1–M6) is the product's best current thinking for this archetype — **advisory here**, except where a line is also a Part 2 test (M5 "never commit an irreversible write blind" and M6 "never decide without the evidence" usually are):
> - **M1 — classify first.** Decide-one, not a table-first + drawer-as-workspace composition.
> - **M2 — queue + workspace co-present.** Queue rail = triage (compact, subordinate, not the home screen); workspace = the full-width star (image / candidates / evidence side-by-side, not a ~400px drawer); tools rail = secondary.
> - **M3 — per-item momentum.** After a commit, auto-advance to the next actionable item, with an undo/toast safety window — never commit → return to list → re-hunt.
> - **M4 — keyboard-first.** Every per-item commit reachable and committable from the keyboard, with a persistent shortcut affordance.
> - **M5 — consequence-visibility.** Before an irreversible commit, show the resulting record/figure that will be written (rendered, basis-labelled) — not a prose description.
> - **M6 — no working blind.** The workspace surfaces the evidence the decision requires; a commit control without its evidence is a form, not a cockpit.
>
> Heuristics **H1–H5** (confidence-scaled fast path · geometry flexibility · one-viewport · reversibility calibration · inert-control checks) live in the skill — apply from there. The **truthful-labels** and **waiting ≠ actionable** IA rules are carried directly by the `operational-cockpit` skill (labels match the real destination + operator action; a no-op waiting state never sits in an actionable bucket) — they are not in the family overlay or project residue, so the skill is their only home.

{Then include ONE of the following based on `{page_mode}`:}

**--- If `{page_mode}` = "operational" ---**

This is an operational page. The design should optimize for row-level work, exception handling, and workflow progress. Prioritize dense scanning, explicit state visibility, and fast narrowing of large record sets.

**Composition:** Use table-first composition for workflow, review, and exception handling pages. Visual treatment of tables, badges, filters, and density follows the visual system defined in section 4 — this section governs mode, not aesthetic.

**--- If `{page_mode}` = "analytical" ---**

This is an analytical page. The design should help the user understand patterns, compare segments, detect anomalies, and move from summary insight to supporting evidence.

**Design principles:**
- Maintain visual consistency with the rest of the product — the visual system is defined in section 4.
- Charts and summary metrics exist to support understanding, not to decorate. Avoid promotional or BI-template-driven treatments.
- Filters should remain compact and persistent so the user can understand the scope of the analysis at all times.
- Charts may lead the page when they genuinely help the user see patterns faster, but there must always be a clear path to underlying records or evidence.
- Tables are supporting evidence on analytical pages unless row-level processing is the dominant task.

**Composition:** Use chart-led composition for analytical pages. Even on analytical pages, avoid KPI-card walls, decorative dashboards, and disconnected widgets.

**Evidence rule:** Analytics pages may be chart-led, but they must still preserve a clear path to underlying records or evidence. Every chart, metric, or summary should let the user drill into the rows behind it. An analytical page that cannot show its working is a dashboard.

**--- If `{page_mode}` = "detail" ---**

This is a detail page — a drawer or full-page view of **one record**. The design should optimize for reading and editing a single record's fields, not for processing a queue or analyzing a dataset. The user arrived here by drilling from a worklist; this view is the extension of that list, never a re-skin of it.

**Design principles:**
- Group fields by the user's mental model of the record, not by database table order. Make the record's identity and current state legible at the top.
- Inline edit and per-record actions are first-class — surface them where the field lives, not in a distant toolbar.
- Density is moderate (between a dense worklist row and a relaxed analytical page) — the user is reading one record carefully, not scanning hundreds.
- Usually no analytics band: most single records have no aggregate dimension, and child collections (line items, history) are supporting tables, not an analytics surface. **Exception:** an analytics-rich detail page — a research or monitoring view whose one entity carries genuine aggregates (price/rank over time, competitor share, ownership history) — does have analytics surfaces, often several. When two or more are present, §5e ranks them (hero / supporting / drill) instead of stacking them flat; do not suppress them just because the page is `detail`.

**Composition:** Record-view composition — neither table-first nor chart-led. The visual treatment (typography, badges, spacing) follows the visual system in section 4; this section governs mode. Per project policy §6/§7, a detail view is an extension of its operational list, not a standalone redesign.

---

## 4b. Analytics Structure (if present) — advisory

*A suggested analytical shape from the job analysis. The binding half — no fabricated figure, the deciding field not swapped for a proxy — is in Part 2. Form, placement and whether a band exists at all are yours.*

{Include this section ONLY if `{has_analytics_band}` is `true` (band_provenance ∈ inherited | recommended-new). Skip entirely for `none` and `recommended-drop`. This section defines what the analytics layer is FOR and what *shape* it takes, so the designer does not improvise — and does not default every band to the same trend-strip-of-small-multiples. The shape is governed by `{analytics_archetype}`, selected in step-01 §5c by the `analytics-surface-architect` skill (its taxonomy SoT is `shared/analytics-archetypes.md`). The fields below are rendered from that skill's captured decision object — do NOT re-derive them here.}

### 0. Analytics hierarchy (only when the page has ≥2 analytics surfaces — from §5e)

{Include this sub-section ONLY when `{analytics_hierarchy}` is non-empty (the §5e gate fired — the page carries two or more distinct analytics surfaces). Skip entirely for single-surface pages. It ranks the surfaces so the designer assigns visual weight deliberately instead of stacking them flat — policy §6 (one or two lead charts + supporting), §5 (no card-grid-as-structure). Rendered from the captured §5e decision; do NOT re-rank here.}

- **Primary question of the page:** {from `{hierarchy_rationale}` — the one job that decides the ranking}
- **Hero (full-weight, 1–2):** {the surface(s) tagged `hero` + archetype — the chart that answers the primary question}
- **Supporting (compact — sparkline / strip / mini):** {each `supporting` surface + archetype, demoted to a compact form, NOT a full panel}
- **Drill (collapsed behind expand):** {each `drill` surface + archetype, available on demand, not in the default scan}
- **Why this ranking (demoted, not deleted):** {from `{hierarchy_rationale}` — why the hero leads and why each other surface is kept but subordinated; a research/detail page keeps all of it, ranked}

When this sub-section is present, the A–E spec below is written **per surface**, in hero → supporting → drill order, each at the visual weight its tier dictates (the hero gets the full A–E treatment; supporting/drill surfaces get a compact form + drill path, not a full-panel spec).

### A. Archetype & job

- **Archetype:** {analytics_archetype} — {one of: trend | distribution | composition | ranking | coverage | flow | waterfall | single-metric | correlation}
- **Band provenance:** {band_provenance} — {if recommended-new: "net-new — confirmed with user on {date}"}
- **The one question this band answers (1 sentence):** {state it in the user's words — e.g. "which weeks are we missing statements for, and in which region?" Do NOT restate as a generic "show trends."}
- **Why this archetype (grounding):** {from `{archetype_winner_reason}` — names the data dimension AND the user question that selected it, e.g. "coverage: data has per-week × per-region completeness; the job is finding gaps, not reading a trend."}

### B. Reading passes (derived from the archetype)

Do not impose a fixed headline → trend-strip → table sequence. Read `shared/analytics-archetypes.md` for the selected archetype and let its **form** drive the passes. Specify each pass the band actually needs:

- **Lead pass — the form that answers the question fastest:** {the archetype's form, made concrete for this feature. For `coverage`: a completeness strip where the gaps are the content. For `ranking`: a sorted top-N bar list capped and labelled. For `composition`: a single 100%-bar. For `flow`: a funnel/stage strip with drop deltas. For `waterfall`: an anchored opening bar, signed labelled steps, an anchored closing bar — deltas reconcile to the close, reasons live in the step's drill (not a duplicate chip). For `single-metric`: one value + sparkline + threshold. For `trend`: small-multiples with a stated Y-axis rule — **and for a two-magnitude trend (a realised primary like committed/actual/spent plus a subordinate projection like provisional/forecast/pipeline/budget), a solid primary line/area + a ghosted/dashed subordinate reference band, never stacked and never two co-equal lines, with rounded axis ticks and exact figures in the drill (not per-bar labels).** State dimensions, ordering, and what is emphasised.}
- **Secondary pass (only if a second archetype genuinely co-occurs):** {from `{archetype_secondary}` — name it and keep it subordinate, e.g. "coverage is dominant; a faint per-region trend is secondary, not co-equal." Omit if `{archetype_secondary}` is `none`.}
- **Evidence pass — path to the rows:** {what the underlying records show that the lead pass cannot — exact values, states, drill affordances. Every band must preserve a path to evidence; a band that can't show its working is a dashboard.}

### C. Drill behaviour

Every analytics element must have a defined drill target — no ornamental elements (the cross-cutting rule from the archetypes file). Render this from `{archetype_drill_map}` (the skill's element → drill-target map); for each element the band contains, state exactly where interaction goes:

- **Lead element(s):** {from `{archetype_drill_map}` — e.g. for coverage: "a gap mark opens the missing record's import action at `/route?week=…&region=…`"; for ranking: "a bar opens that entity at `/route?entity=…`"}
- **Value / label / delta affordances:** {what each click does, in this feature's routes}
- **Empty / inactive / gap state:** {what a no-data or gap cell does — open the resolving action, not a dead tooltip}

### D. Palette & status rules

Specify whether the operational status palette extends into the analytics surface:

- **Can the band use status colors?**
  - No — status palette is reserved for operational states only.
  - Yes, but only for: {describe scope — e.g. "gap marks in the coverage strip may use the warning color, since a gap IS an actionable exception state."}
- **How are movement / category encoded?** {prefer position, glyph, and typographic weight over hue — e.g. "direction by arrow glyph + typographic color; categories by label and position, never by fill hue. No colored pills, no tinted delta backgrounds."}

### E. Prohibited analytics patterns (page-specific)

Render the page-specific bans from `{archetype_prohibited}` (the skill's `prohibited` list), plus the cross-cutting bans from `shared/analytics-archetypes.md`, beyond the global hard constraints in section 5:

- No KPI / stat-card row above the table (dashboard fingerprint).
- {from `{archetype_prohibited}` — archetype-specific, e.g. for trend: "no single multi-series line chart; each series its own small multiple; **no stacked columns — absolute for a trend, including a committed+provisional stack (do NOT soften this to 'unless it is the composition'); no per-bar value labels standing in for an axis; a two-magnitude actuals-vs-forecast trend stays distinct (solid primary + ghosted subordinate), never collapsed to one series nor inflated to two co-equal lines.**" For composition: "no pie/donut; no time-stacked bars." For coverage: "'all good' must not look identical to 'gaps present' at a glance." For ranking: "do not render all N — cap and label the cut."}

---

## 4c. Surface Topology — advisory

{Include this section ONLY when `{surface_topology_verdict}` is NOT `single-page-appropriate`. Omit entirely — no heading, no placeholder — when the verdict is `single-page-appropriate`.}

{`{surface_topology_notes}` — the recommended topology for this feature, as assessed in step-01 §5d. This section informs the designer that the feature they are designing is one surface in a multi-surface feature — not the whole story. The surrounding context shapes composition, navigation affordances, and what belongs on THIS surface vs. another.}

**This brief covers:** `{route}` — {one-line job description for the primary route only}.

{Render only the applicable conditional block below; omit the others:}

{If `needs-detail-route`:}
**Recommended: detail route (separate brief):** `{feature_prefix}/[id]` — the per-item deep-dive; full evaluation evidence, record-level actions, field-depth content that does not fit a drawer or list row. This brief does not cover that surface. {Note whether a second brief was generated in this session or is pending.}

{If `needs-tab-views`:}
**View structure within this route:** {List the tab names and the operator job each one owns. The designer must accommodate this view structure in the IA. Tab names should describe the operator job, not just the content category.}

{If `needs-sibling-route`:}
**Recommended: sibling route (separate brief):** `{sibling_route}` — {the operator job it owns, distinct from the primary route}. This brief does not cover that surface. {Note whether a second brief was generated in this session or is pending.}

---

## 4d. Analytic depth (decision-bearing figures — render like an analyst, not a schoolboy)

*Binding half (carried into Part 2): no fabricated interval or baseline; a derived figure is never presented as stored. Everything else here — the lead read, which uncertainty to show and how — is advisory.*

{Include this section ONLY if `{has_decision_numbers}` is `true` (the surface presents figures the user acts on — verdict, score, ROI / margin / profit, KPI). Omit entirely for pure data-entry / passive-review / list-only surfaces. This is **surface-level, not band-only**: it governs the depth of every decision-bearing figure WHEREVER it sits — the §4b band's values AND the §4a record / hero / verdict numbers (a `detail` buy page's `ROI 42%` / `+£840` hero figures are exactly the case a band-only check misses). A correctly-shaped surface still fails if its figures are naked point estimates with no baseline and no read — *correct and useless*. Rendered from the `analytics-rigor` skill's captured decision (step-01 §5c-2; one block **per surface** on multi-surface pages) — do NOT re-derive.}

- **`rigor_source`: {skill | inline-fallback | not-applicable}** {REQUIRED — never omit. `skill` = the `analytics-rigor` skill was invoked this run (name its version if reported). `inline-fallback` = §5c-2's by-hand path produced this section — **state the reason** (skill absent / older sync / invocation failed); this is sanctioned, not a failure, and must not be hidden. Both paths render an identical-looking §4d, and every consumer treats a populated §4d as evidence the pass ran — so an undeclared fallback manufactures the evidence that enforcement succeeded, and `C-RIGOR-01` (which takes this section as ground truth) cannot catch it. This line is SELF-REPORTED: it makes the fallback visible, it does not make a `skill` claim true. A §4d with no `rigor_source` is malformed and is warned at commit time by `.githooks/check-design-brief-completeness.sh`.}
- **Lead with this read:** {rigor_read_sentence — the one-line conclusion the surface states BEFORE the evidence, e.g. "Buy: 47% ROI, top quartile — but the buy-box is a coin-flip, so size small." / OR "— none: this surface carries no single decision."}
- **Decision-bearing numbers — each carries uncertainty AND a base rate:** {render `{rigor_decision_numbers}` — per metric (a §4b band value OR a §4a hero/verdict figure), the range / confidence / assumption it must show AND the baseline it's shown against (portfolio median / category norm / own history). A bare point estimate on any of these is a defect, not a style choice.}
- **Basis — every cost / KPI figure states DERIVED vs PERSISTED:** {for each money / cost / KPI figure, state whether it is **persisted** (stored as-is) or **derived** (computed at render — e.g. a pack-split implied unit cost = total ÷ pack qty). On a finance-shaped surface this is carried from the finance-domain-pass `basis` field (§3b); on any other surface that still shows a cost/KPI (an operational cockpit is the common case — the pack-cost figure lives on a non-finance surface) classify it here from the data / API source — the requirement does NOT depend on the finance pass having run. A derived figure MUST be labelled as derived wherever it is shown, so the operator never reads a computed number as a stored fact. Basis left unstated on a cost / KPI figure is a defect. / OR "— none: this surface has no cost/KPI figures."}
- **Deciding field per chart (not the handy proxy):** {render `{rigor_deciding_fields}` — for each series, the field that actually answers the question, e.g. "share of *sales* (sold-30d), NOT share of on-hand stock." A proxy substituted for the deciding field is a defect.}
- **Data gaps (surface, NEVER fabricate):** {render `{rigor_data_gaps}` — metrics not yet in the data; until enrichment supplies them the figure ships as an honest bare number with the gap noted, never a faked interval or invented baseline. / OR "none — every figure is satisfiable from current data."}

---

## 4e. Decision analysis (capital-commitment surfaces — render like a quant desk, not a report)

*Binding half (carried into Part 2): no stated probability or expected value without a model behind it; an un-modellable decision is never shown as a confident distribution. How the bet, sizing and breakeven are presented is advisory.*

{Include this section ONLY if `{is_capital_decision}` is `true` (the surface's job is to commit a scarce resource — capital / inventory slots / time — under uncertainty with a real downside: a buy / reorder / sizing / go-no-go-with-stake). Omit entirely for every other surface — a dashboard, coverage strip, status worklist, or report carries decision *numbers* (handled by §4d) but commits nothing, so it stops at §4d. §4d made the figures honest (senior-analyst grade); this models and sizes the *decision* (executive grade). Rendered from the `decision-analysis` skill (step-01 §5c-3; one block **per decision surface**) — do NOT re-derive. The visual system in §4 still governs all treatment: a modelled outcome distribution and a sizing read render flat and dense, never as a chrome-y "risk dashboard."}

- **`decision_source`: {skill | inline-fallback | not-applicable}** {REQUIRED — never omit. Same contract as §4d's `rigor_source`, higher stakes: this section carries a modelled distribution and a position size, so an undeclared hand-rolled block is a *sizing* recommendation with no model behind it, and `C-DECISION-01` takes it as ground truth. `inline-fallback` does NOT license inventing a distribution — the §5c-3 model-honesty gate still outranks it (honest `single-scenario` + named VOI gap).}
- **Frame the bet:** {render `{decision_frame}` — action · capital at risk · horizon · payoff (what is won, what is lost and for how long). e.g. "Commit £620 / 8 units, ~45-day hold; win = net margin, lose = capital tied up + return costs." The surface must state the stake and downside, not just an ROI.}
- **Modelled outcome (distribution, not a point):** {render `{decision_outcome}` — method (Monte-Carlo / scenario / closed-form / single-scenario) + P(success) · expected value · P10 · P90, with the model's assumptions named. e.g. "P(profit) 62%, E[ROI] 24%, P10 −£1.10, P90 +£4.30 — 4,000 GBM paths off the current price regime." If un-modellable, an honest `single-scenario` read + the VOI gap, NEVER a fabricated distribution.}
- **Sizing (to the loss tail, not the mean):** {render `{decision_sizing}` — the recommended quantity and the basis (loss-distribution / capital-cap / fractional-Kelly) and the downside it survives. e.g. "Buy 8, not 24 — at 24 the P10 outcome breaches the per-lead capital cap." A binary BUY/PASS or an unjustified quantity is a defect.}
- **Breakeven driver (the threshold that flips the call):** {render `{decision_sensitivity}` — the single most decision-sensitive input and its tipping point. e.g. "Breakeven buy-box-win rate is 22%; below that this loses money." This is the highest-value single read.}
- **Outside view + regime + asymmetry:** {render `{decision_context}` — the computed reference class (an owned-history base rate, the outside view beside the modelled inside view); the decision-relevant time window (regime-weighted, stale window excluded); and the payoff asymmetry that tilts the recommendation (cost of a wrong commitment vs a missed one). Compute reference classes from owned data; do not declare them gaps.}
- **Value-of-information & gaps (surface, NEVER fabricate):** {render `{decision_gaps}` + the VOI ranking — the missing input that would most move the decision (so the operator knows whether to act or wait), and any probabilistic input absent today. An un-modellable decision ships as an honest `single-scenario` read with the gap named — never a confident P(success) off an invented input. / OR "none — the decision is fully modellable from current data."}
- **Decision verdict at handoff:** `{decision_verdict}` (decision-grade | risk-modelled | single-scenario)

---

{if {is_processing_cockpit}}
## 4f. Interaction model — advisory (the binding half is in Part 2)

*This surface's job is **repetitive per-item processing at speed** by expert, high-frequency operators
(a queue/cockpit worked one item at a time). How the operator DRIVES the surface is a load-bearing
requirement, not decoration — a beautiful surface with no operation model ships as a click-only form and
the speed goals silently fail. The signals for this section are already in the brief (§3 "keyboard-first
/ high-frequency", §1 success metrics about time-to-decision / fewer stuck defers); this section turns
them into requirements. Describe the OPERATION, never widgets or key bindings' visual chrome. Each
requirement below is derived from `{interaction_model_contract}`, never invented.*

- **Operation surface (keyboard-first is a requirement, not a nicety):** {is the primary driver the
  keyboard or the pointer? For an expert high-frequency processing cockpit it is keyboard-first: every
  per-item action (§1 capabilities) must be reachable and committable without leaving the keyboard, and
  a persistent shortcut affordance must exist. State it as an outcome ("clear a lane without touching the
  mouse"), never a specific key map — the bindings are the designer's.}
- **Per-item action set & commit semantics:** {the operator's per-item verbs (from §1's must-support
  capabilities), each classed by commit weight: **reversible** (skip, defer, claim) vs **irreversible /
  high-stakes** (writes an immutable key, money, or a partner-facing record). The irreversible ones REQUIRE
  a consequence-preview (below). These verbs cross-check the §3 mutation-derivation audit — a commit that
  invokes a server action must already be in `{must_support_capabilities}`.}
- **Momentum / flow after a commit:** {what happens the instant an item is decided — does the operator
  advance to the next actionable item, and how (auto-advance vs manual), with what safety window (an
  undo/toast). Clearing a lane must be continuous motion, not commit → hunt → click. Derived from the §1
  speed metrics; auto-advance must skip items the operator cannot act on (claimed-by-other, read-only).}
- **Consequence-preview before an irreversible commit:** {for any commit that writes something hard to
  undo (an immutable join key, a money figure, a partner write), the operator must be able to see WHAT the
  commit will write — the resulting record and any derived figure (§2b basis) — BEFORE committing. Seeing
  the outcome is the correctness lever; a blind irreversible commit is a defect. Name which per-item
  verbs need it.}
- **Confidence-scaled effort (fast path vs forced decision):** {where the machine is confident and
  unambiguous, a one-action fast path (the uncontested case costs one key/tap); where it is ambiguous or
  the detectors disagree, the full decision is FORCED (no rubber-stamp). Derived from the §1
  "fewer stuck defers / faster decisions" metrics — the design must let the easy case be fast without
  letting the hard case be skipped.}
- **Open questions — unresolved interaction semantics (do NOT guess these):** {any per-item verb whose
  commit weight, momentum behaviour, or preview need is not derivable from the code/context — carried to
  the brief's Open Questions verbatim, never resolved here.}

{if {operator_domain_present}}
### Operator domain

*Who the operator is, and what this surface must SHOW before it ASKS. §4f (above) captured how the
operator DRIVES the surface; this captures the operator's ROLE semantics so the evidence layer (the
cockpit's M6 floor) is grounded in the operator's real job, not generic cockpit doctrine. The failure
this prevents: a surface that asks the operator for input the system could have resolved and shown
first (asking for an identifier the system already holds). Every requirement below is lifted from
`docs/{operator}-operational-profile.md` via `{operator_role}` / `{operator_trust_boundary}` /
`{operator_decides}` / `{operator_known_before_ask}` / `{operator_evidence_required}` /
`{operator_forbidden_asks}` / `{operator_must_not_infer}` / `{operator_ordering_invariants}` — never
invented, never read from the current UI.*

- **Operator & trust boundary:** {`{operator_role}` — identity, trust relationship, expertise,
  frequency. Then the boundary from `{operator_trust_boundary}`: what the operator **may decide**, what
  they **may not decide** (owner-gated / verification-required), and which of their writes are
  verifiable vs. taken on trust. A required ask that would force a *may-not-decide* outcome is a defect.}
- **Per-decision — show before ask:** {for each decision in `{operator_decides}`: the one outcome the
  operator commits, the facts the system must RESOLVE AND SURFACE FIRST (`{operator_known_before_ask}`),
  the evidence that must be on-screen for that decision (`{operator_evidence_required}` — this fills the
  cockpit M6 "which evidence"), and the asks the surface must NOT make at that point
  (`{operator_forbidden_asks}`). State as outcomes, never widgets.}
- **Ordering invariants (the design must honour these):** {`{operator_ordering_invariants}` —
  expected-contents-first → identity-before-identifier → evidence-before-input, plus any
  operator-specific ordering. No decision may require operator input before the evidence/knowledge it
  depends on is surfaced.}
- **Must not infer (operator-truth constraints):** {`{operator_must_not_infer}` — e.g. don't guess an
  identity the operator can't confirm; don't ask the operator to decide outside the trust boundary.}
- **Open questions — operator/policy collisions (do NOT resolve here):** {`{operator_policy_collisions}`
  — any place operator meaning collides with `docs/design-policy.md`, carried to the brief's Open
  Questions verbatim for a human to decide and record; `none` when clean.}
{endif}

---
{endif}

## 4f-c. Controls, attention and faults — the evidence for TC1/TC2/TA1/TA2/TF1 (this table is advisory; the five tests are not)

*Rendered on every run from step-01 §3j. Contract: `shared/controls-and-attention.md` (STD-CONTROLS-ATTENTION-001). This section is **evidence, not instruction** — it tells you which controls this surface is expected to need and why each one earns its press, so the five Part 2 tests can be checked against something concrete. **Whether to draw a control here, where to put it, what it looks like and what it says are all yours.** If a control below turns out not to earn its press in your design, say so in your notes — removing it is a legitimate design decision, not a dropped requirement.*

**Controls this surface is expected to need**

| Control (the operator's verb) | What the press tells the system that the system does not already know | Class | Consequence |
|---|---|---|---|
{for c in {expected_controls}}| {c.verb} | {c.earns — decides / supplies / authorises / the operator knows the world just changed} | {c.class — reversible \| irreversible} | {c.consequence} |
{endfor}

**Work the system does on its own — do NOT turn these into controls (TC1)**

{for b in {background_work}}- **{b.name}** — the page says {b.says: what it is doing, and when it last ran}. A press here would tell the system nothing it does not have. Where the operator genuinely knows the world just changed, a quiet *do it now*, once per group, is legitimate — never a filled button repeated per row. `[tradeable]`
{endfor}

**Categories that look like work and are faults — name them, own them elsewhere, count them apart (TF1)**

| Category | Owner (never the operator) | Why it recurs | What actually fixes it |
|---|---|---|---|
{for f in {fault_categories}}| {f.name} | {f.owner} | {f.why} | {f.fix} |
{endfor}

**Text weight — advisory repair for TA2.** The repair for a text-heavy surface is not shorter sentences; it is depth. Carry on the row the shortest phrase that distinguishes it from its neighbours, and put the reasoning, the dates and the other side's exact words one layer down. `[tradeable]`

## 4g. Viewport & responsive — advisory

{Render on EVERY `page` run (required; `chrome` runs skip — nav breakpoints are in step-01 §0). If `{viewport_present}` — fill the table from policy. If `{viewport_pending_policy}` (an owner class whose §8.3 mobile ambition is still OPEN) — STILL render, but show the ⚠ PENDING POLICY banner below and leave the six fields as `pending`; never render a guessed posture.}

The widths you must lay out (1440, 1280 and a narrow one, with the drawer's overlay or push) bind in
Part 2b §9 item 4; this table is the policy posture behind them. The per-surface viewport posture, sourced from `docs/design-policy.md §8` — not invented. **Advisory** (a layout rule, brief-binding-contract.md §2): design for the posture the policy names unless you have a better idea, and say so if you depart.

| Field | Value |
|---|---|
| `surface_class` | {viewport_surface_class} |
| `primary_viewport_class` | {primary_viewport_class} |
| `breakpoints` | {viewport_breakpoints} |
| `min_tap_target` | {viewport_min_tap_target} |
| `overflow_rules` | {viewport_overflow_rules} |
| `device_exclusions` | {viewport_device_exclusions} |

{if `{canonical_viewport}` is set (a DECIDED class — omit this whole block on an OPEN owner ambition):}

**Canonical vs additive viewports — how to render and label this surface.** The table above says which viewport this surface is DESIGNED FOR. This block says how your deliverable must MARK it, so no reader has to infer it:

| | Viewport | Status |
|---|---|---|
| **Canonical** | {canonical_viewport} | The interaction model is designed here and judged here. Draw this first, largest, and label it. |
| **Additive** | {additive_viewports} | Verification renders — proof the canonical model survives a different container. A check on the design, not a design. |
| **Not rendered** | {viewport_device_exclusions} | Excluded by policy. Do not produce a comp at these widths at all. |

Three suggestions for labelling the deliverable (advisory — a departure is a note, not a failure):

1. **Label the canonical viewport in-page** — a visible heading or caption on the artifact itself, not a manifest field, not a code comment. Form: *"Canonical viewport: {canonical_viewport}. Tablet/desktop below are additive verification renders, not co-equal designs."*
2. **Group additive renders after it, subordinate** — under a single **"Additive verification viewports"** heading, placed after the canonical render, never side-by-side at equal prominence, never larger, never first in reading order. Equal-weight phone/tablet/desktop columns read as three designs rather than one; avoid them unless that is the point.
3. **Additive renders preserve the interaction model, never re-premise it** — describe what the extra (or reduced) width does with the SAME model: reflow, more rows visible, a persistent rather than overlaid drawer. Do NOT convert a phone-primary scan-first single column into a wide multi-column table premise, add hover-dependent affordances, or introduce controls the canonical render lacks. On a handheld-first surface the desktop render is **a wider phone**, not a desktop app.

> **Why this is spelled out.** An unlabelled three-viewport comp set contradicts no field in the table above, so it passes every viewport check — while a cold reader (a fresh design session, a PR reviewer) resolves the ambiguity with the industry default: *desktop is the design, phone is the shrink*. On a handheld-first surface that silently reinstates the desktop-only premise the policy forbids.
{endif}

{if `{primary_viewport_class}` is `mobile-first`/handheld-first — omit this whole block otherwise; it does NOT apply to a desktop-only class or an OPEN owner ambition:}

**Handheld-First Declaration — what this surface IS, and what shape the artifact must take.** The block above settles *which* render is the design. This settles *what shape* the deliverable is. Both are required; neither substitutes for the other.

| # | Field | Value |
|---|---|---|
| 1 | Surface class | {viewport_surface_class} |
| 2 | Canonical viewport | {canonical_viewport} |
| 3 | Additive viewports | {additive_viewports} |
| 4 | Scan / next-step loop | {the primary operator loop as a LOOP — trigger → feedback → next; never a feature list} |
| 5 | Offline / degraded state treatment | {which degraded states are first-class, and the statement that each is drawn as a state OF this surface} |

**Suggested composition for your deliverable (advisory — `operator-artifact-contract.md` B1–B7 is the product's best current thinking, not a pass/fail list):**

1. **B1 — one canonical operational surface, first and dominant.** The artifact opens with ONE render: this surface at {canonical_viewport} in its resting state — first in reading order, largest, the only thing above the fold. A reader who stops after the first screenful must have seen the surface the operator actually uses.
2. **B2 — additive renders stay subordinate** (as rule 2 of the block above).
3. **B3 — state variants are DEGRADED STATES of this surface, never peer designs.** Same frame-name stem (`{primary}--{state}`), same chrome, same skeleton, same primary-action position; ONE legible region differs; presented as a strip beneath the canonical render under a single "States of this surface" heading, in operator-encounter order. A variant with its own nav or hero has become a second product — which means the state was mis-modelled.
4. **B4 — rationale comes AFTER the operational surface.** IA rationale, component specs, interaction notes and open questions live in a labelled block BELOW the canonical render and its state strip. Prose must not open the artifact, must not sit between the canonical render and its state/additive groups, and must not be interleaved paragraph-by-comp. This is an operator surface with an appendix, not a document with figures.
5. **B5 — the primary action and the next-step loop outrank explanatory text, measurably.** Largest type, strongest contrast, most reachable position (thumb zone). The squint test: squint at the canonical render — if a heading, paragraph, legend, or caption reads first instead of the action and its loop, the hierarchy is worth another look. (The binding version is T0: can a reader state the page's answer in five seconds?)
6. **B6 — main-surface copy is operator register.** Short, imperative, scannable at arm's length by someone holding a phone in an aisle. Long-form explanation is RELOCATED to the notes block, not deleted.
7. **B7 — the canonical surface is a COMPRESSED OPERATIONAL STACK, not a dashboard opener** (table-first surfaces — list/table/queue/worklist). A compact header block that reads as the top of the list, then data immediately: the count and primary action loud but **inline in the worklist header** (no hero band, no billboard CTA row, no large empty half, no separate summary card); secondary counts, caveats, filters and sorts collapsed into the same vertical rhythm at label weight (**no chip wall**); **at least one real data row visible at rest**. Full rules and the §7 composition spec below.

> **B7 is why rules 1–6 are not sufficient.** Rules 1–6 govern the artifact; B7 governs the inside of the canonical render. B5 is satisfied *by construction* by a billboard CTA — the action really is the loudest thing on the page. Loudness was never the question; **shape** is. Review reports a dashboard opener as a note.

> **The failure shape these prevent has a name: REVIEW BOARD** — co-equal comps plus explanatory prose presented AS the deliverable, instead of one operational surface with everything subordinate to it. It is the default shape a generator produces whenever composition is left unspecified, and it contradicts no field in this brief — which is exactly why these rules are written down.

{if `{viewport_pending_policy}`:}
> **⚠ PENDING POLICY — owner mobile ambition not set.** The owner has not chosen the mobile ambition for this surface-class in `docs/design-policy.md §8.3` (tablet-down desktop-primary · mobile-first · desktop-only). This brief is **unverified / pending-policy**; the viewport fields above are `pending` and must NOT be designed against a guessed posture. Set the ambition in §8.3, then re-run to fill them. (Work continues — this is a warn, not a freeze.)
{endif}
{if `{viewport_surface_class}` is DECIDED in policy §8.2 — render the banner matching ITS decided posture, never a hardcoded one:}
> **Decided surface (policy §8.2) — the policy's decided posture (advisory; a departure is a note).** If **desktop-only** (e.g. a grading/bench class): ≥1280px, landscape, keyboard + hardware scanner, scanner-first; a mobile / faux-mobile card here is a policy VIOLATION (the project's clerk-web-mode hard-failure). If **handheld-first / mobile-primary** (e.g. a roaming receiving clerk): phone viewport, portrait, one-handed, mobile scanner, offline-capable per policy; a desktop-only, mouse-dependent layout is the VIOLATION here. Do NOT invert the class's decided posture.
{endif}

---

## 4h. Disclosure layers — what is on screen at rest, and what is one action away (layer assignment advisory)

{# RENDERED ONLY when disclosure_model == three-layer. When the surface carries no audit contract,
   OMIT this whole section — Block B already records `disclosure_model: n/a — <why>` and an empty
   layering section on a settings page is noise. Contract:
   shared/disclosure-layer-contract.md — read it; do NOT restate its doctrine here, render the
   surface-specific ASSIGNMENT. #}
{if `{disclosure_model}` == "three-layer"}

**The contract, in one line: *"inspectable" is what this surface owes; "permanently displayed" is
not.*** Complete provenance, freshness, derivation, conflicts and override history are all owed and
all reachable — that obligation is binding and is carried into Part 2 as tests ("every figure's source,
freshness and derivation is inspectable"; "a reader can never mistake a stale or partial figure for a
current one"). **The layer assignment below is ADVISORY** — a suggested way to keep the evidence model
from becoming the interface (`shared/disclosure-layer-contract.md`). The owner's review of the
TheFBAPrep page found a better one than per-figure annotation: a stale read rewrites the headline.

**Layer 1 — WORK. Always visible, and the dominant visual region.**
{`{work_layer_elements}` — identity · readiness state · the ONE dominant next action · every field
the operator edits or commits. Name them.}

**Layer 2 — CONFIDENCE. Compact and visible.**
- Overall evidence indicator: {`{evidence_indicator_placement}` — near the commit control.}
- Exception strip: rendered **only when action is needed**. It NAMES the affected element and the
  reason in plain language; a bare count with nothing named FAILS (D4).
- Field-level signals, and the split that matters (D3):
  - **Exception signals** — {`{exception_signals}`, e.g. `Unverified` · `N conflicts` · `Stale`}.
    Each earns a named strip entry and counts toward the strip's number.
  - **Neutral authorship signal** — {`{neutral_signals}`, e.g. `Owner edited`}. Carries a field
    signal, opens the inspector, and **never enters the strip or its count.**
- **Healthy, current, uncontested evidence gets NO signal.** Silence is the affirmative statement.

**Layer 3 — EVIDENCE. Complete, disclosed, one action away.**
{`{evidence_layer_contents}` — itemise. Full provenance and source records · freshness detail with
every state distinguished · the original generated value · conflicts and their resolution status ·
derivation trace · override history with author, timestamp, reason and before/after · the canonical
record · audit history. **"Disclosed" is not an answer** — an unspecified inspector is how
auditability actually gets lost (D7).}
- Reachable from: the overall indicator · any field-level signal · a `View evidence` / `Why this?`
  affordance · the controls that act on the evidence itself.
- **Deep-links** to the field, source, conflict or override that was signalled — never the top of a
  generic audit page.
- Never a permanently visible third column.

**What the disclosure model does not licence (D5 — where a line is also a Part 2 test, the test binds):**
- {`{visual_judgement_gates}` — wherever the judgement's material is an IMAGE, the images are on
  screen at the point of judgement, at judgement size. This OUTRANKS the disclosure model; "one
  click away" never satisfies it. Name the frames it applies to, or state `none on this surface`.}
- Blockers stay in layer 1, named, with their route to resolution. A blocker is not evidence.
- Type/spacing are not the lever [tradeable]: body ≥14px, field value 15px, field label 12px, group
  heading 11px tracked uppercase for major groups only, nothing below 11px. Shrinking to fit is the same
  failure treated cosmetically.

{endif}

---

## 5. Style floor — advisory

*These are the product's style and anti-AI-slop floors. They are ADVISORY (brief-binding-contract.md §2) — except item 2 below (no banner above working content) and every pattern Part 2b §5 lists, which bind there. Any item that is really a truth rule (a reader could come away believing something false) has already been carried into Part 2 and binds there; what remains here is look and feel. Items that exist only for consistency across the product are **[tradeable]**.*

{Use ONE of the following variants based on `{design_system}`:}

**--- If `{design_system}` = "branded" ---**

The project's own list (advisory here; truth-class items moved to Part 2):

{Copy section 8 from brand identity — numbered hard failure list, verbatim, EXCEPT items the step-03 classification moved to Part 2 as truth tests (list those by number: "moved to Part 2 as T{n}"). Mark consistency-only items [tradeable].}

**AI fingerprint sensitivity:**

{Copy section 9 from brand identity — sensitivity table, verbatim}

Additionally, the FULL canonical AI-fingerprint taxonomy applies — it is embedded verbatim in §5b
below (machine-copied from `shared/design-standards.md`, never hand-excerpted; the brief carries
the whole taxonomy because the designer receives this brief, not that file).

**Self-test (advisory):** if someone would guess AI was involved, it is worth another pass.

**--- If `{design_system}` = "external" ---**

{constraints — responsive, data density, accessibility, performance, navigation position}

**--- If `{design_system}` = "existing" ---**

> No project design policy exists, so only **universal anti-AI-slop guardrails** apply. Aesthetic-specific rules (status color count, sidebar policy, status fill treatment, accent color, type family, etc.) are project decisions and should be added to `docs/design-policy.md` rather than asserted here.

**Universal anti-AI-slop guardrails (advisory — the product's floor, reported as notes):**

1. No bento or asymmetric "magazine" grid layouts
2. No hero strips, banner panels, or marketing-style intros above working content
3. No dashboard stat-card grids as page openers (classic AI fingerprint)
4. No 3-feature icon rows or colored-icon-circle clusters (classic AI fingerprint)
5. No gradient text, gradient backgrounds, or glassmorphism
6. No oversized container border-radius (>12px on panels/cards)
7. No animated number counters, hover lift/scale transforms, or other decoration effects
8. No purple/violet as default primary accent (`indigo-600` / `violet-500` are the AI default — pick a deliberate brand accent instead)
9. No icon on every label or heading — icons earn their place by adding information
10. No chatty empty states with illustrations
11. No invented branding (logos, taglines, product names) the project has not specified
12. No marketing copy or enthusiastic language in operational UI

{constraints — responsive breakpoints, data density, accessibility, performance, navigation position}

**Self-test (advisory):** if someone would guess AI-generated, it is worth another pass. Anything beyond the universal guardrails above (color counts, sidebar vs full-width, status treatment, type family, etc.) is the **project's** decision — when those decisions are made, capture them in `docs/design-policy.md` so future briefs include them as branded constraints rather than re-deriving them per feature.

The guardrail list above is the compact floor; the FULL canonical AI-fingerprint taxonomy is
embedded verbatim in §5b below and applies in every variant.

---

## 5a. Comfort Floor — advisory

{Emit this section for EVERY `{design_system}` variant. It is the product's comfort floor — ADVISORY for the designer (brief-binding-contract.md §2). "Colour is never the sole differentiator of meaning" is also a truth concern; where it matters on this surface, step-03 carries it into Part 2 as a test.}

Everything in §5 is a prohibition, and prohibitions have no lower bound. A design can satisfy every rule above, follow this project's density preference exactly, and still be uncomfortable to look at — because nothing above says how tight is too tight. **Density is the house style; cramped is a defect.** They are not the same thing, and this section is where the difference is decided.

Restated from `shared/design-standards.md` § Quality Checklist — the designer receives this brief, not that file.

**Spacing**
- Grouping reads through proximity: the gap *between* two groups is visibly larger than the gap *inside* a group.
- Uniform padding everywhere is a failure, not a neutral choice — it removes the only cue the eye uses to group, and reads as suffocating.
- Every spacing value comes from one scale (multiples of 4 or 8). No ad-hoc values.
- If rows, labels, or controls collide, or must be re-read to be told apart, density has passed its floor.

**Typography** — *the size rules bind in Part 2b §1 (one typeface, four sizes set by position), which supersedes "three sizes or fewer".*
- Primary, secondary and tertiary content are identifiable in under 2 seconds.
- One typeface; codes and identifiers sit in it at the size of their line (binding, Part 2b §1).

**Accessibility**
- WCAG AA contrast: 4.5:1 body text, 3:1 large text (binding, Part 2b §2 — checked on the rendered page in both themes).
- Keyboard focus visible — 2px minimum, high contrast.
- Colour is never the sole differentiator of meaning.
- Touch targets ≥ 44px on any handheld-class surface.

**States**
- Hover, focus, empty and error states are designed, not left to framework defaults.

**The squint test — how to check the 2-second rule:** blur your eyes at the screen. Something must read first. If nothing dominates, hierarchy has failed, regardless of every rule above being satisfied.

---

## 5b. AI-Fingerprint Taxonomy — canonical, machine-embedded (advisory)

{Emit this section for EVERY `{design_system}` variant. It is a MACHINE COPY, not authored prose:
at generation time, copy the canonical `## AI Fingerprint Detection` section — from that heading
through the end of `### The Composite Test` — VERBATIM from
`{project-root}/_bmad/bmm/workflows/design/shared/design-standards.md` into this section, preceded
by the stamp comment below. Never hand-type, summarize, trim, or "adapt" it: a hand-copied excerpt
is exactly the drift channel that shipped an undetected fingerprint on 2026-08-24. If the standards
file cannot be read, this brief is NOT deliverable — HALT and report the unreadable path; do not
substitute a from-memory list.}

<!-- embedded-from: design-standards.md § AI Fingerprint Detection · run: {date} · this block is machine-copied; edit the source file, never this copy -->

{VERBATIM COPY GOES HERE}

{After the copy, close with:} If this project's brand identity declares an exception to any row
above (a named identity treatment with construction + scope), that declaration appears in §5's
brand-identity copy and overrides the row FOR THE DECLARED SCOPE ONLY. No other softening of this
section is legitimate — the taxonomy is the product's floor the project policy can tighten but not
silently relax. For the DESIGNER it is advisory: a fingerprint is reported downstream as a note, never
as a failure (brief-binding-contract.md §4).

---

## 7. Deliverable Format

### Surface Inventory — suggested frames (advisory)

This page spawns secondary surfaces at runtime — the detail drawer the operator drills into, and the lookup drawers (§2a) that open over it. **The rows below are SUGGESTIONS — which frames you draw is your call**, and a suggested frame you do not draw is reported downstream as a note, never as a failure. One practical reason to draw the ones that matter: `design-implement` builds from the frames you draw, and a drawer nobody drew gets built from inference. Where you do draw a suggested frame, keep its **Frame** name on it so the build matches by name. Where a better set of frames answers the moment, draw that set and say why.

| Frame (suggested) | Opens from / trigger | Suggested render | What it would carry | Figures (§4d) | Lookups (§2a, depth-1) |
|---|---|---|---|---|---|
| {frame_name} | {trigger} | {full-bleed \| drawer-over-{parent}} | {must_contain} | {the §4d decision numbers this frame carries, basis-complete per policy §15 — or "—"} | {depth-1 §2a fields — or "—"} |

{One row per entry in `{spawned_surfaces}`. The primary surface is always row 1; the drilled detail drawer is a row when the §5a composition spawns one; each `{linked_records_inventory}` entry is one lookup-drawer row.}

**Notes on the suggestions (advisory unless a line says it is a Part 2 test):**
- **A state frame is a NAME here; what it looks like is in §2g.** Every `{primary}--{state}` row below has a row in §2g carrying what is true in that state, how to see it, and either a capture or a declared absence. Read them together: the name says a state exists, and only §2g says what you are drawing. A `NOT CAPTURED` there is not permission to skip the frame — it means you are drawing that one from a description.
- **Every detail frame below carries its own binding tests in Part 2 (TD0/TD1/TD2)** — its answer, next action and reading order are in the Detail surfaces block. The frame is a suggestion; its tests are not. Merge, split or redraw the frames as you like: the tests follow the record the surface shows.
- **No bare stubs.** A suggested lookup-drawer's "What it would carry" must name the fields the relation actually needs (a `warehouse-lookup` opened from an order shows code/type/status/location AND what's routed through it for this order), never identity alone. If the record genuinely carries nothing past identity, state that explicitly.
- **Depth-1 only.** A lookup drawer lists its own immediate lookups; the foreign record's own §2a owns the next level. Do not inline the recursive order→catalog→supplier graph.
- **Money is basis-complete — this one is a Part 2 test wherever money appears.** Every figure in a "Figures" cell follows `docs/design-policy.md` §15 — VAT basis, native currency framed against GBP, no decontextualised fragment; rendered as the detail surface, not a bare-number dump. **A derived figure (computed at render — e.g. a pack-split implied unit cost) is labelled DERIVED, never shown as a persisted value** (per §4d basis, carried from the finance-domain-pass `basis` field).
- **Entry point — how the operator REACHES this surface.** (Reachability of each §1 capability is a Part 2 test; the route to it is advice.) The first row's "Opens from / trigger" cell must state how the operator gets to THIS surface from the rest of the app — a global-nav entry, a link from a *named* parent surface, or a row-drill from a *named* worklist — so `design-implement` can VERIFY the ingress was actually wired (its step-04 flags an "unlinked island" when a built surface is reachable only by URL — the §L recovery-cross-check miss). **A sub-surface is NOT a nav peer:** a detail / drawer / record-view / §13 sub-surface is reached by a link or row-drill from its parent, **never** a global-nav entry (that is nav-bloat and misrepresents it as a sibling page). A top-level operational/analytical *page* is the only kind that earns a global-nav entry.

### Per-frame outputs

For **every frame you draw**, deliver:

1. **Visual designs at the CANONICAL viewport — `{canonical_viewport}` — as the primary render**, with `{additive_viewports}` shown after it, grouped under an "Additive verification viewports" heading and visually subordinate (§4g rules 1–3). Each drawer is rendered **open over its parent frame**, never as a standalone page. Label the canonical viewport in-page so no reader has to infer which render is the design.
   {if `{canonical_viewport}` is unset — an owner class whose §8.3 mobile ambition is still OPEN:} *Viewport posture is `pending-policy`; render at desktop width (1280px) as a working default and mark the deliverable pending the owner's ambition decision — do NOT treat that default as a decided posture.*
   {— never emit a bare "at desktop width (1280px)" instruction on a DECIDED class: on a handheld-first surface that single line silently reinstates the desktop premise the policy's posture avoids.}
2. **Component specs** for new UI patterns
3. **Interaction notes** — hover states, transitions, empty states, loading states; for drawers, the open/close/return-up-the-stack behaviour (§13 round-trip). **Every transition is specified like a developer brief, in one line each:** trigger · what moves · from-state · to-state · duration · easing · what must stay still. Do not leave motion to a default or omit it: a change with no motion linking cause to effect can go unnoticed (change blindness), so connect navigation to its content (e.g. a tab indicator that extends to the next tab while the content slides the same way). Source: @memorisely, reel Dgh6RUYotd- (4 Dec 2026).
4. **Information architecture rationale** — why you grouped and prioritized information this way

{if `{primary_viewport_class}` is `mobile-first`/handheld-first:}
**Artifact composition — a suggested arrangement (handheld-first only; `operator-artifact-contract.md` B1–B7, advisory).** The list above is what to produce; this is the order that usually reads best:

1. **The canonical operational surface** — one render at {canonical_viewport}, resting state, first and largest, the only thing above the fold, labelled in-page (B1).
2. **"States of this surface"** — the state-variant frames as a subordinate strip beneath it: same skeleton, same primary-action position, one changed region each, in operator-encounter order (B3). Not a gallery of headline comps; not separate mini-products.
3. **"Additive verification viewports"** — {additive_viewports}, grouped, after, smaller, same interaction model (B2 / §4g rule 3).
4. **Notes & spec block, LAST** — items 2–4 above (component specs, interaction notes, IA rationale) plus open questions (B4). Rationale never opens the artifact, never splits the canonical render from its state/additive groups, and is never interleaved paragraph-by-comp.

Inside the canonical render: the primary action and the next-step loop are the most prominent elements — they must survive the squint test against every heading and caption on the surface (B5) — and on-surface copy is operator register, short and imperative, with long-form explanation relocated to the notes block (B6).

**Avoid a symmetric row of phone/tablet/desktop comps.** That shape reads as a **review board**, not an operator surface; review notes it.

{if this surface is table-first — its primary content is a list, table, queue, or worklist:}
**In-surface composition — a suggestion: a COMPRESSED OPERATIONAL STACK, not a dashboard opener (B7, advisory; review notes a departure — except the no-banner rule, the header height and the first item above the fold, which bind in Part 2b §3).** The suggestions above are about how the ARTIFACT is arranged. This one is about how the SURFACE itself is composed: a render can satisfy every rule above — first, dominant, correctly labelled, primary action unmistakably loudest — and still open with a hero band and a wall of chips. Compose it as a compact header block, then data, immediately:

1. **Keep the header as ONE compact operational block** — not a banner, hero, opener card, or summary card above the list. It shares the worklist's horizontal grid and vertical rhythm and reads as the **top of the list, not a thing before the list**. If the header could be lifted onto an unrelated page unchanged, it is a banner.
2. **The loud count and the primary action ({the surface's primary action, e.g. "Go receive"}) may dominate — but only INLINE within the worklist header.** No large empty right half. No billboard CTA row of its own. No separate summary-card feel: no distinct background, border, or elevation separating the header from the list. Exactly ONE element carries display weight — the count and its action read as a single unit.
3. **Secondary counts, caveats, filters and sort controls collapse into the same vertical rhythm** at label/body weight, and must not visually compete with the primary action. **No chip wall** — no wrapping grid of pills, status chips, or metric tiles as an opener band. If secondary status needs more room than one collapsed line, it belongs in a filter control or in the rows themselves.
4. **At least one real data row is visible at rest** on {canonical_viewport} without scrolling, with the header block occupying no more than roughly a third of the viewport height. This is the measurable form of 1–3: *count the rows visible in your canonical render — zero rows means the composition is wrong.*

> **"Make the action loud" means loud WITHIN the header — never "give the action its own billboard."** The correction for a dashboard opener is always **compression, never deletion**: the count, the action, and the secondary status all stay, collapsed into the header block. The shape it avoids has a name — **DASHBOARD OPENER** — and review notes it.
{endif}
{endif}

---

## 8. Implementation Files (Reference Only)

Technical context only — NOT layout or design references.

{If `{design_system}` = "external": omit CSS/style files.}

| File | What it contains |
|------|-----------------|
| {3-5 key files} | {type definitions, API handlers, CSS tokens if applicable} |

{If `{design_system}` = "branded" AND `docs/design-policy.md` contains migration notes flagging non-compliant components, add this block immediately after the file table:

⚠️ **Token values only — do NOT anchor to existing component styling.** The policy flags these implementations as currently non-compliant; reading their code will bias Claude Design toward the wrong patterns:
{For each non-compliance named in the policy migration notes, e.g.:}
- `StatusBadge` — currently `rounded-full` with a leading Lucide icon; policy §3 requires `rounded-md`, no icon, no dot
- Categorical `--tag-*` palette in `tokens.css` — exceeds the 4-color operational status cap; status communication uses only `--status-danger/warning/success/neutral`

Read token VALUES (colors, `--radius-md`) from `tokens.css` — anchor to those. Do NOT anchor to the shape, size, icon, or decoration pattern of any component whose compliance is a migration target.}

{If feature_scope == "redesign", add this block after the file table (and after the token-values warning when present) — it is the enforcement half of the "Repo read protocol" in the preamble:

🚫 **DO-NOT-READ — current view implementation.** The files below render the CURRENT layout of this surface. Reading any of them defeats this brief's blank-canvas premise (structure, grouping, and control order will anchor you even if you only meant to check a detail). They are listed so the boundary is explicit, not discoverable by accident:
{For each entry in `{do_not_read_files}` (gathered in step-01 §3), one line:}
- `{file path}` — {what it renders, e.g. "the current view markup" / "current state→DOM rendering"}

If a fact you need lives only in a DO-NOT-READ file, STOP and report the gap as a brief defect — the fix is a brief revision, never reading the view.}

---

# Checker appendix — for our gate, not for you

*This is our own checker's copy. **You do not design to it.** It holds how each test is checked, the markers the checker looks for, the policies behind the floor, the machine copy and the numbers the checker applies to the built page. Design to the opening. If one of these numbers would make you reword a claim, cramp a good layout or pad a short one, keep the design and tell us in your notes: the number is ours to fix or to exempt (`shared/presentation-floor.md` §11), never yours to work around.*

### A. How each Part 2 test is checked, and where it came from

| Id | How a reviewer checks it | Why (source) |
| --- | --- | --- |
| T0 | Show the render to a fresh reader for five seconds; ask what the page is telling them. | Owner, 2026-09-19 — the page must answer something. |
| TC1 | List every action control on the render. For each, say what the press tells the system. A control whose answer is "nothing — the system could run this itself" fails. | Owner, 2026-09-20 — `controls-and-attention.md` §1. |
| TC2 | Read every instruction in the prose. For each, find the control that performs it on the same surface. No control and the sentence still instructs → fail. | Owner, 2026-09-20 — `controls-and-attention.md` §1. |
| TA1 | Rank what the eye reaches first; rank what costs most if pressed or missed; compare the two orders. Then find the most consequential control and check it does not read as chrome. | Owner, 2026-09-20 — `controls-and-attention.md` §2. |
| TA2 | Pick the page's three loudest facts. Count where each is said before anything is opened. Twice is a fail; a decomposition carrying a *different* fact is a pass. | Owner, 2026-09-20 — `controls-and-attention.md` §2. |
{for d in {detail_surface_orders}}| TD0-{d.slug} | Open {d.surface} cold for five seconds; write down its answer and what it tells you to do; compare with the Detail surfaces block below. Count the words from the opening line's start to the answer. | `controls-and-attention.md` §2a — T0 per detail surface. |
| TD1-{d.slug} | Rank what the eye reaches first on the opened surface; compare with the named order. Evidence out of rank at the top, provenance as loud as the answer, a heading the detail below reverses, or a qualifying caveat collapsed away from its figure, fails. The mechanism is not judged. | `controls-and-attention.md` §2a — reading order. |
| TD2-{d.slug} | List every fact visible when it opens; any that appears twice and is not a justified repeat fails. A decomposition carrying a different fact passes. | `controls-and-attention.md` §2a — TA2 per detail surface. |
{endfor}| TF1 | For each category the page counts as work, ask who must act for it to stop recurring. An engineer, a rule or a producing system → it is a fault: named as one, owned elsewhere, counted separately. | Owner, 2026-09-20 — `controls-and-attention.md` §3. |
{if {outward_links_present}}| TV1 | The reviewer check in the TV1 block in Part 2. | Owner, 2026-09-28 — verification pace (step-01 §3l). |
{endif}{for t in {truth_tests}}| {t.id} | {t.check — what a reviewer looks at to decide pass/fail} | {t.source — the §2 / §2b / §2c / §4d / §4e / policy rule / capability it protects} |
{endfor}

### B. Part 2b §6 · Markers to add at hand-off

`data-answer` on the answer · `data-first-item` on the first actionable item · `data-item` on every item
card or group · `data-page` on the surface root. The rendered-page check reads them; a page without them
fails as unchecked. Also: `data-section` on each section, `data-row` and `data-row-label` on each row, `data-footer` on the footer, `data-row-group`, `data-cell="label|value|status|note"` and `data-row-total` (with `data-total="partial"`) on a label/value list, and `data-source="<source>"` on another party's own words.

### C. Part 2b §7 · The policies behind the floor — cited so a reviewer can check the source

| Policy | Path | The rule you are held to |
|---|---|---|
{for p in {floor_citations}}| {p.id} | `{p.path}` | {p.rule} |
{endfor}

### D. Part 2b §8 · The machine copy — the checker reads this block; it must agree with the brief above

```json presentation-floor
{presentation_floor_json}
```

| Id | A finished design passes if… | How it is checked |
|---|---|---|
| P1 | Every text size is a role size above, and the answer size is used by the answer alone | `check-rendered-page.js` R1 |
| P2 | The answer is the largest text on the surface | R2 |
| P3 | No tinted callout, no edge stripe, bordered prose blocks within {bordered_allowed} | R3, R4, R5 |
| P4 | The answer reaches a figure within 12 words, and ≤ {prose_above_first_item} words sit above the first item | R6, R7 |
| P5 | Nothing is said twice | R8 |
| P6 | Every text colour meets AA in both themes, and nothing is in capitals for emphasis | R9, R10 |
| P7 | At 1440×900 the first item is fully visible in the top 40% | R11 |
| P8 | Below the first item every section is in its declared form (§10): no more than 2 paragraphs in a row, none over 40 words; caveats as labelled rows; held, provenance, method, skipped and message sections collapsed; the footer 2 lines at rest | R12, R13, R14 |
| P9 | Every label/value list is a grid (§11): one value and at most one badge per row, values right-aligned in tabular numerals on one edge, no sentence as a value, notes of 12 words or fewer, rows spaced apart, no internal words, a partial total labelled so | R15, R16, R17, R18 |

### E. The numbers the checker applies to the built page

| What | Number | Where the design-facing rule is |
|---|---|---|
| Words from the start of the lead line to its first figure | at most 12 | Part 2b §3 |
| Words above the first item | at most {prose_above_first_item}; this brief's own design spends {words_above_first_item} (85% at most, so a heading has room) | Part 2b §3 |
| Paragraphs in a row · words in one paragraph | at most 2 · at most 40 | Part 2b §10 |
| A caveats section | at most 5 rows, a label then at most 12 words | Part 2b §10 |
| A closed section's summary line · the footer at rest | at most 12 words · at most 2 lines | Part 2b §10 |
| Words at rest, per section | {for s in {sections}}{s.name} ≤ {s.wordBudget}{endfor} | Part 2b §10 |
| A value in a label/value list · its explanation | {for g in {row_groups}}{g.name}: at most {g.valueMaxWords} words · at most {g.noteMaxWords} words{endfor} | Part 2b §11 |
| A sentence counted as a repeat | 25 characters or more, said twice | Part 2 TA2 |
| Bordered prose blocks | at most {bordered_allowed} | Part 2b §5 |
| A screen value · a qualifier · a missing-value word | 1 to 4 words, no semicolon · at most 3 words · at most 3 words, never a dash | The words on screen |

{if exemptions}**Declared exemptions** (each prints on the check report): {quoted_sources} are that source's own words, marked `data-source="<source>"` on the page and exempt from {their checks}; {exemptions}; {internal_word_exceptions}.{endif}

---

## Changelog

Minor revisions (clarifications only — see `brief-revision-policy.md` §1) append one line here. Material revisions re-run `design-handoff` instead; they do NOT append to this changelog — they live in a new brief file.

{If change_class is "material_revision", the first changelog entry below records the supersession; otherwise this section starts empty and is populated by future hand-edits.}

- {date} — {if change_class == "material_revision": "Material revision; supersedes `{supersedes_filename}`. Author: design-handoff workflow."; if change_class == "original": leave the bullet OUT entirely and the section will be empty until a clarification is added.}
````
