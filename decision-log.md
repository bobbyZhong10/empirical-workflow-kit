# Maintenance decision log

## 2026-10-04: Question, evidence, and inference revision

Revise research progression, validation, and writing around economic questions,
evidence, and warranted inference. Preserve raw-data protection, prospective
interpretation rules, failed results, baseline reproduction, and decision history.
Reuse existing project artifacts rather than introduce a parallel tracking system.

Separate mechanical checks from substantive and editorial judgment. Treat lexical
heuristics as review prompts, retain evidence-based gate closure, and prohibit
retroactive conversion of failed results into passes. The scope is kit maintenance;
external research data and project registries remain unchanged.

## 2026-10-04: Management Science template replacement

Replace the repository template with the supplied June 2024 distribution while
retaining the existing template directory. Install the 12-file set and update the
Stage 7 adapter to use `informs4.cls` and the replacement sample source. The class
contains marked circulation edits; submission compliance requires a separate
assessment. See `docs/evidence/mnsc-template-update-2026-10-04.md`.

## 2026-10-05: Management Science template comment adjustment

Synchronize four bibliography comments in `INFORMS-MNSC-Template.tex`. The comments
clarify that the supplied bibliography uses full journal names and that the
bibliography style prints the journal field as supplied. No class, style, or
adapter behavior changed. See
`docs/evidence/mnsc-template-adjustment-2026-10-05.md`.

## 2026-10-05: Workflow 2.8 implementation

Implement question-led progression, claim-specific evidence boundaries, estimand
alignment, diagnostic interpretation, separation of internal records from prose,
root-cause repair, independent cold reading, issue dispositions, and stopping
rules. Lexical/editorial findings become advisory; source, numerical, dependency,
and documented-closure checks remain executable.

Synchronize version 2.8 across the validator, manifest, runtime adapters, and test
fixtures. Recorded verification: 447 tests passed; project and user runtime parity
reported zero errors; whitespace checks passed. Numerical and anchor fault
injections remained detectable. These results concern software behavior, not
research quality. Research checkpoints do not apply to kit maintenance.

## 2026-10-05: Review adjudication and execution-path repair

Require adjudication of material reviewer allegations before assigning repairs.
Retain confirmed, partly confirmed, mistaken, and unverified findings with their
evidence and consequences. Replace contribution-phrase positioning rules and
automatic adoption of a review role's recommendation with substantive assessment.

At module entry, assess whether successful estimation would yield only a mechanical
fact. At exit, allow background status. Inspect units, constructs, estimands,
shared inputs and counterfactuals, and bridge assumptions. Introduce manuscript-only
cold reading after the first complete draft and require each revision to identify
the reader judgment it could change. Correct understatement as well as overreach.
Use existing review and response records without adding a new state system.

Recorded verification: 447 tests passed; runtime parity reported zero errors;
review templates parsed successfully; whitespace checks passed. Independent
manuscript quality and reductions in rework were not measured.

## 2026-10-05: Cross-method interpretation and organization

Centralize manuscript organization, economic meaning, contribution, and behavioral
interpretation in `research-writing.md`. Route all nine method-pack prompts,
method facades, relevant stages, and companion writing operations through this
contract while retaining method-specific technical obligations.

Remove forced theoretical novelty, mandatory mechanism framing, and contribution
quotas. Correct instructions that treated post-treatment conditioning as a
mechanism test or significance decisions as categorical design verdicts. General
writing rules do not authorize unsupported methods or establish identification.

Recorded verification: 448 tests passed; project and user parity reported zero
errors. A routing check accepted a valid temporary method pack and rejected a
removed shared-reference link. This verifies routing, not interpretation quality.

## 2026-10-05: Scoped upstream writing and instruction update

Review upstream changes through `fad84ebe0d0d83c8ce7d17d3cc5deff49b7d527e`.
Adapt genre-sensitive technical explanation, purpose-first exposition, explicit
plan objectives, simplification review, and responsive execution into existing
shared references. Retain current evidence boundaries and authorization rules.
Do not adopt phrase-position quality gates or blanket publication, installation,
or delegation defaults. Record source attribution and disposition in
`docs/upstream-absorption-audit.md`; retain the baseline lock for other families.

Verification: 34 workflow contract tests passed. Project runtime parity and
offline upstream mapping validation passed. Whitespace checks passed.

## 2026-10-05: Econometric review and exhibit integration

Adapt selected guidance from `pedrohcgs/claude-code-my-workflow` at
`ae726177e23426b665e0a1eef5fb5bd83bd5b831`. Strengthen identification review by
evidence strategy, code review of the data-to-estimate path, rendered exhibit
inspection, and replication discrepancy diagnosis. Route these through existing
stage contracts and references. Preserve current estimand, evidence, authority,
and review-adjudication rules; add no separate state system or quality score.

Unexpected results require investigation rather than automatic rejection.
Numerical tolerances, random streams and display settings remain appropriate to
the design and output. Attribution and deliberate exclusions are recorded in
`docs/upstream-absorption-audit.md`.

Verification: 34 workflow contract tests passed; project runtime parity reported
zero errors; whitespace checks passed. This validates contract compatibility,
not a new empirical implementation or the statistical claims of the source.

## 2026-10-05: README alignment and acknowledgments

Align the README with the current research scope, stage exits, mechanical
validation limits, installation dependencies, and upstream audit coverage.
Distinguish the locked upstream baseline from selective later adaptations.
Add acknowledgments for the academic and econometric workflow sources, linked
to detailed attribution and license records. Correct a historical attribution
entry for a retired contribution gate.

Verification: 34 workflow contract tests passed; project runtime parity reported
zero errors. README local link targets and whitespace checks passed. Installation
commands were checked against the implementation; a fresh installation was not
performed.

## 2026-10-13: Public repository hygiene

Exclude local reading copies, the journal template package, and the obsolete
PR body from the public source tree while preserving every file locally.
The journal package includes explicit TNQ distribution restrictions; no
redistribution authorization is recorded for the reading corpus. Add credential,
environment, editor, cache, and LaTeX auxiliary ignore rules while retaining
examples, test fixtures, runtime links, and licensed presentation dependencies.
Update setup instructions to identify the journal assets as a local dependency.

Evidence: `docs/evidence/public-repository-audit-2026-10-13.md`. Ignore checks,
local-copy preservation, project parity, and whitespace validation passed.
No empirical checkpoint applies. No commit, push, or history rewrite is part
of this maintenance action; prior commits retain excluded files.

## 2026-10-13: GitHub documentation entry points

Reorganize the README around purpose, setup, capabilities, and documentation
navigation. Preserve detailed instructions in setup, workflow, and development
guides. Add a documentation index and contribution instructions. Recommend a
separate research directory and distinguish kit maintenance records from project
state. Align runtime recipes with the installed repository Python environment.

Evidence: `docs/evidence/github-documentation-2026-10-13.md`. All 34 workflow
contract tests passed, 63 local links and anchors checked successfully, project
parity reported zero errors, and whitespace checks passed. This documentation
change does not modify research rules or certify a fresh installation. No
commit or publication was performed.

## 2026-10-13: Expand the public README overview

Restore moderate detail to the landing page while retaining its quick-start
structure. Add focused skill links, checkpoint purposes, project records,
delivery layout, and profile/validator examples. Detailed guides remain the
reference for setup and maintenance. Verification: 34 contract tests passed,
38 README links and anchors passed, project parity reported zero errors, and
whitespace checks passed. Evidence remains in
`docs/evidence/github-documentation-2026-10-13.md`. No publication performed.

## 2026-10-29: Clarify pronoun references in manuscript prose

Add a Stage 7 editorial preference to repeat a specific noun when a generic
demonstrative phrase or pronoun could have an unclear referent. This responds
to the requested writing guidance and belongs in the canonical writing
standard. Treat it as an editorial judgment, not a mechanical Checkpoint C
rule. Evidence: `docs/evidence/pronoun-clarity-rule-2026-10-29.md`.

## 2026-11-20: Rules for recurring user corrections and scoped upstream review

A review of 56 local sessions that used the workflow found recurring corrections
that existing rules did not prevent. The main ones: a causal paper recast as
measurement or a stop verdict; defensive prose outside the manuscript;
unrequested files and edits; completion claimed without a self-review; abstract
prose; option menus instead of results; the wrong reply language; and
over-modular R code. Add a causal default with downgrade as a Mandatory pause,
proportionate-caution, artifact-hygiene, correction-scope, and self-review
rules, an R script style with inline assertions, and a wider language rule.
Stage 3 now limits preregistration to experiments, analyses of future events, or
explicit requests. Result-dependent choices remain recorded and labelled.

A scoped upstream comparison at `7801e3c` adopted five instruction-level rules
and two literature-tool fixes. Method-pack correctness fixes and tooling ports
are deferred to separate changes with executed tests. Evidence:
`docs/evidence/recurring-corrections-2026-11-20.md` and
`docs/evidence/upstream-delta-2026-11-20.md`. No empirical checkpoint applies.

## 2026-11-20: Port upstream presentation and source tooling

Port the presentation and source tooling listed in the 2026-11-20 upstream
delta after checking each item against the upstream diff `8958cc2..7801e3c`.
The fit and step-0 gates now size their window to the deck's canvas, and
`stage-slide.lua` accepts `auto-stage: false` and `back-returns: fixed`.
`slide-review` captures through one headless `capture.mjs` run whose viewport
is derived from the deck's canvas, so screenshots are at scale 2.0 on any pixel
canvas, and it no longer drives a shared browser or a local server.
`paper.py` gains a cross-process per-host rate limiter, a daily OpenAlex budget
marker, Crossref DOI aliases, and open-access fallbacks, without browser
User-Agent or Referer spoofing. `literature-review` verifies each BibTeX entry
by identifier or tags it `UNVERIFIED`; `bibliography-audit` re-dispatches
entries with no report and computes title overlap with a tested script;
`tikz-reviewer` computes its numbers in code; stale PDF-tool text routes
through `runtime-profile.yaml`. `research-talk` gains a theme-independent
narrative reference.

User decisions on the four open items: the Editorial and Dark lab themes are
not made defaults; their shrink-to-fit overflow classes are rejected, so the
local "cut or split, don't shrink" rule stands; upstream's "speaker notes
optional" rule is rejected; and `literature-review` now runs
`bibliography-audit` on every entry a run adds before replying, marking the
`.bib` `% UNAUDITED` when the audit cannot run. Evidence:
`docs/evidence/upstream-tooling-port-2026-11-20.md`.

## 2026-11-20: Port upstream method-pack correctness fixes

Port the upstream Tier 1 and Tier 2 correctness fixes and the later did,
conjoint, and iv fixes from `ericluo04/claude-academic-workflow` at `7801e3c`
into all nine method packs. Each work-list item in
`docs/evidence/upstream-delta-2026-11-20.md` was checked against the upstream
commits and, for code, against the installed package or its source. Where
upstream was wrong at the installed version (augsynth `multisynth` with a
`unit` column, estimatr pins, cdid version, CLR with many instruments), the
local text follows the checked behavior instead.

Templates are straight-line reference scripts: user-defined functions,
closures, and S3 adapters were inlined, each opens with a purpose, inputs,
outputs, and constructed-variable header, and each estimator call has an
estimating-equation comment. Upstream's `clustered` branching and closure
structure were not imported, and Tier 3 restructures were rejected as a class.

Oster's delta: the family does not treat it as a reporting standard (Masten
and Poirier 2026). When a coauthor or referee asks for it, report it beside
the Cinelli-Hazlett values and state its limits. This adapts upstream, which
drops the delta.

The decision tree routes dose-response and heterogeneous adoption to dCDH
`did_had` and `did_multiplegt_stat`, sends on/off treatment to plain FE only
when all units switch together, and replaces the "fewer than 40 clusters"
bootstrap rule with the shared-rules clustering rule. `scripts/audit_upstream.py`
accepts a per-entry `synced_commit`, and the seven synced lock entries record
`7801e3c`. New canon admissions (Noack and Rothe 2024, Rao 2026, and the new
did, iv, and synthetic-control keys) await user approval.

Verification: all nine templates ran to exit 0 on synthetic data, with blocks
for uninstalled packages not executed (listed in the audit). Contract tests,
method-facade and upstream-audit tests, project parity, and `git diff --check`
passed. Dispositions: `docs/upstream-absorption-audit.md`, section
"Method-pack correctness sync: 2026-11-20".

## 2026-11-20: Consistency review after the merges

An independent review of the merged changes found rule conflicts and local
run failures, and the following decisions resolve them.

- The causal default lists repairs and other sources of identifying variation,
  then brings any downgrade to one Mandatory pause; a new identifying strategy
  follows that decision. A null estimate follows the Backtracking rule.
- Stage 3 keeps the confirmatory lock for all confirmatory work. Experiments
  and analyses of future events use the preregistration template; observational
  work on existing data uses a dated `decision-log.md` entry written before
  results are inspected, and a later choice is labelled exploratory.
- Cleanup never deletes the decision log, evidence cards, failure or closure
  records, review adjudications, raw data, or referenced data versions.
- Two-way fixed effects require switch timing that varies across units. When
  every unit switches on the same dates, the design is a before-after
  comparison without a time control and returns to triage. This supersedes
  the routing sentence in the method-pack entry above.
- The user approved the pending canon admissions; each affected canon records
  them in one "Approved addenda (2026-11-20)" section with a read-status line.
- The repository-local R library now installs dependencies in isolation, and
  the Arrow bootstrap builds the release that matches the system Arrow C++.
  The smoke test treats lexical writing-strength findings as the pattern-only
  warnings the validator has issued since workflow 2.8.
- The adapter generator matches the committed adapters and gains a `--check`
  mode covered by a contract test.

Evidence: `docs/evidence/recurring-corrections-2026-11-20.md` (consistency
review section) and `docs/upstream-absorption-audit.md`.

## 2026-12-23: Part-by-part writing patterns and loading of the writing rules

A review of sessions since 2026-11-18 found twelve recurring writing and
delivery requests that the rules did not cover or covered in part, and two
rules that contradicted user decisions. The user approved the proposed plan.
Add patterns for each part of a paper, a model-paper step, a plan-first rule
for substantial writing changes, a claim comparison after structural rewrites,
content-based names, a single current copy, and hand-editable LaTeX decks.

Two rules are superseded: abbreviated journal names for INFORMS outlets are
replaced by full names, and the versioned manuscript artifact is replaced by
one current manuscript identified by commit or checksum. An event date found
by estimation is reported as estimated and is not attributed to an event.

`PROSE_PARENTHETICAL_REFERENCE` now also reports section and appendix pointers.
It remains advisory, so no registry verdict changes and `kit_version` stays 2.8.
The user-level instruction files for Claude Code and Codex now load the two
writing references before academic prose work, because most writing sessions
had not loaded the kit. Evidence:
`docs/evidence/recurring-writing-corrections-2026-12-23.md`. No empirical
checkpoint applies.

## 2026-12-23: Survey of external economics workflows

At the user's request, review the workflows collected in
`hanlulong/awesome-ai-for-economists` and on openecon.ai, and adopt only rules
that add to the kit. Adopt guidance on titles, data sections, equations and
propositions, conclusions, log-point conversion, talk claims and timing,
consumers of changed interfaces, newer user copies, and submission
requirements. User decisions on abstract length, em dashes, roadmap paragraphs,
literature placement, and slide style take precedence over the sources.

The paper-review skill is excluded because its noncommercial license does not
fit this MIT repository. Journal limits from third-party packs are not encoded,
because at least one could not be confirmed. Evidence:
`docs/evidence/external-workflow-review-2026-12-23.md`. No tool was installed,
and no empirical checkpoint applies.

## 2026-12-23: DiD pack update

Review the newer commits of the Sant'Anna workflow and check DiD methods at
their sources. The commits contain no method change. Update the pack for the
published continuous-treatment paper, whose working paper was already in the
canon, and add a route that separates level effects from dose response, with a
tested contdid section. Set version floors for contdid, ptetools, DRDID, and
DIDmultiplegtDYN after corrections that change estimates or standard errors, and
warn about `balance_e` on uneven time grids. Record two errata that change no
estimate. The key `callaway2024continuous` is replaced by
`callaway2026continuous`.

New papers are listed as proposals in the evidence file and do not enter the
canon without user approval. Evidence:
`docs/evidence/did-method-update-2026-12-23.md`. No empirical checkpoint applies.

## 2026-12-23: Admit five DiD papers to the canon

The user approved four proposals, covering five papers: omitted variable bias in
DiD, bad controls, TWFE re-estimation evidence for economics and for business
journals, and post-matching TWFE. Each main text was read before admission, and
the testable results were reproduced on simulated data. The pack gains rules for
covariates that respond to treatment, matching before a DiD regression,
unbalanced-panel defaults, and robustness values where no pre-period exists,
with template sections 3c and 8e. HonestDiD stays the default sensitivity
analysis, and the robust estimator stays the headline. "Approximately Parallel
Trends" is not admitted. Evidence:
`docs/evidence/did-method-update-2026-12-23.md`.

## 2026-12-23: Accept an empty first formal batch timestamp

Port commit `2dff6c0` (2026-08-25), which had stayed on an unmerged branch. The
scaffold writes `first_formal_batch_at: ""`, but the validator rejected it with
`SCHEMA_INVALID`, so a project at Checkpoint B had to record a run that had not
happened. An explicit empty string now means that no formal batch has run. The
key stays required, any other unparseable value is rejected, and a pipeline with
a gate evaluation still needs a real timestamp. Every registry that passed
before still passes, so `kit_version` stays 2.8.
