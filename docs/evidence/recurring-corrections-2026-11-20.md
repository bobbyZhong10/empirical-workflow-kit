# Recurring user corrections and upstream review: maintenance evidence

- Date: 2026-11-20.
- Source: local Claude Code transcripts from 56 sessions that loaded the
  empirical-workflow skill between 2026-08-23 and 2026-11-20, about 1,400 user
  messages across several research projects. Messages longer than 1,200
  characters were truncated during extraction, so the counts below are lower
  bounds. Project names, quotations, and personal details are excluded here.
- Method: user messages were extracted with the preceding assistant turn,
  read in full by independent reviewers, and grouped into correction themes.
  Each theme was then compared with the canonical rules.

## Correction themes and dispositions

| Theme | Approximate count | Prior coverage | Change |
|---|---|---|---|
| Recasting a causal paper as measurement, description, or a stop verdict; preregistration and gates stricter than the question required | 30 | Description was a valid branch, but nothing said that downgrading a causal paper required a decision | `SKILL.md`: causal default, downgrade as a Mandatory pause, and an identification standard matched to the question. Stage 3: preregistration only for experiments, analyses of future events, or on request |
| Defensive prose in notes, logs, READMEs, scripts, and prompts as well as the manuscript; reviewer comments treated as instructions | 25 | Manuscript-only rule in `writing-standards.md` | `research-writing.md`: "Proportionate caution" covering every user-read artifact |
| Unrequested files, edits, and by-products; incomplete or over-broad cleanup | 25 | "Edit the smallest relevant region" only | `execution-discipline.md`: "Artifact hygiene" |
| Completion claimed before verification; tautological checks | 25 | Fresh-verification rule | `execution-discipline.md`: self-review pass before reporting a task as done |
| Technical, abstract, or renamed-mechanism prose | 20 | Partial | `research-writing.md`: no contribution by renaming, write for a reader who has not read the paper |
| Plans and option menus instead of results | 10 | "Do not ask for confirmation before every sub-step" | `SKILL.md`: deliver the result within authorized work |
| Unrequested analyses or self-imposed limits; correction scope misread; standing instructions dropped | 20 | Atomic-task rule | `execution-discipline.md`: correction scope, standing instructions, no unrequested additions, large-operation notice |
| Replies in the wrong language | 9 | Language rule present | Protocol and router: the rule covers progress notes and recaps and survives pasted text and resumed sessions |
| Over-modular R scripts without equations | 5 | Not covered; the reference itself defined helper functions | `r-standards.md`: "Script style"; inline assertions replace helper functions |
| AI attribution in version control | 3 | Not covered in the portable contract | Protocol: no AI-tool attribution in commits, pull requests, or released files |

Two earlier instructions pulled in opposite directions: no result-dependent
selection of specifications, against no preregistration for observational
work. The change keeps result-dependent choices recorded and labelled in
`decision-log.md`, drops preregistration as a default precondition for
observational causal work, and keeps an abandoned design that supported no
reported claim out of the paper, though not out of the record.

## Upstream review

The primary upstream (`ericluo04/claude-academic-workflow`) was compared at
commit `7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c` (2026-11-17), 112 commits
after the baseline. Instruction-level changes adopted now: rerun results built
on a wrong specification, check forecasts and no-change verdicts, an
attribution ban, plain-language decision requests, and no recaps
(`RESEARCH_PROTOCOL.md`). Two documentation fixes were also adopted: the order
of zero-result relaxation in `literature-review`, and Crossref print and
online years in `bibliography-audit`.

The method packs remain at the baseline and need about 70 upstream correctness
fixes. Presentation and source tooling need ports of the canvas-sized fit check,
single-run slide capture, filter keys, and rate limiting. Both changes require
executed tests and are deferred to separate maintenance changes. See
`docs/upstream-absorption-audit.md`.

## Verification

Results are recorded in `_status.md` after execution.

## Consistency review after the merges

Four independent read-only reviews covered the core contract, the method packs,
the companion tooling, and the upstream figures flagged as unverified.

- Core contract: the causal default, Stage 3 preregistration, cleanup,
  required-work, approval, README, limitation, log, and script-comment rules
  were reconciled with existing rules. The adapter generator had drifted from
  the committed adapters; it now matches them and has a `--check` mode.
- Method packs: the on/off fixed-effects routing could not be estimated when
  every unit switched together and was corrected in four places; dose routes
  regained their conditions; canon status, dates, and attribution were made
  uniform; the user-approved canon admissions were recorded.
- Tooling: sixteen findings were fixed, including year reconciliation fields,
  slide numbering between the probe and the screenshots, accent handling in
  title overlap, Chrome cleanup on error, per-run browser profiles, and the
  profile cache directory in `paper.py`.
- Upstream figures: most were confirmed against open versions of the sources.
  One section locator was corrected. Three Keane and Neal size figures and two
  paywalled page or table references remain unverified and are labelled.
- Local runs: the analysis smoke test had been failing because the repository
  R library lacked dependencies and its Arrow build no longer matched the
  system library, and because the smoke expectations predated advisory writing
  findings. Both were fixed.
