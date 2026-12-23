# Kit maintenance status

- Updated: 2026-12-23.
- Latest maintenance: patterns for each part of a paper, a model-paper step, a
  plan-first rule for substantial writing changes, a claim comparison after
  structural rewrites, content-based names, one current manuscript copy, full
  journal names, and hand-editable LaTeX decks. The advisory parenthetical
  reference pattern now covers sections and appendices. User-level instruction
  files of both runtimes load the two writing references. Evidence:
  docs/evidence/recurring-writing-corrections-2026-12-23.md.
- External workflow survey (2026-12-23): rules adapted from the OpenEcon writing
  and slides skills and one Sant'Anna skill; the noncommercial review skill and
  unconfirmed journal limits were excluded. Evidence:
  docs/evidence/external-workflow-review-2026-12-23.md.
- DiD pack update (2026-12-23): continuous-dose route and template section 8d,
  version floors after package corrections, `balance_e` warning, and two errata.
  Five approved papers were read and admitted to the canon, with rules for bad
  controls, matching, unbalanced panels, and omitted-confounder sensitivity, and
  template sections 3c and 8e. Evidence:
  docs/evidence/did-method-update-2026-12-23.md.
- Documentation (2026-12-23): README, setup guide, and workflow guide updated for
  the plan-first writing rule, single current copies, the writing guides and how
  to load them, Beamer decks, and the wider DiD pack.
- Validator fix (2026-12-23): an explicit empty `first_formal_batch_at` is valid
  before the first formal batch; ported from an unmerged branch with its tests.
  The non-smoke suite then passed with 506 tests.
- Verification (2026-12-23, after all changes of the day): full non-smoke suite passed (498 tests, 12 new);
  project parity OK; adapters match the generator; whitespace checks pass. The
  smoke tests were not run. Whether new sessions load the writing references
  has not been observed yet. Research Checkpoints B/C do not apply.
- Updated: 2026-11-20.
- Latest maintenance, three merged changes:
  1. Rules for recurring user corrections: causal default with downgrade as a
     Mandatory pause, preregistration limited to experiments and future events,
     proportionate caution, artifact hygiene, correction scope, pre-completion
     self-review, R script style, and the wider language rule. Upstream
     instruction-level changes from `7801e3c` adopted. Evidence:
     docs/evidence/recurring-corrections-2026-11-20.md.
  2. Upstream presentation and source tooling port. Evidence:
     docs/evidence/upstream-tooling-port-2026-11-20.md. User decisions: Editorial
     and Dark lab themes not made defaults; shrink-to-fit classes rejected;
     "speaker notes optional" rejected; literature-review audits every new
     entry with bibliography-audit.
  3. Upstream method-pack correctness fixes in all nine packs, the decision
     tree, and the shared bibliography (53 entries added, one orphan removed).
     Templates are straight-line with headers and equation comments. Seven
     method families record `synced_commit: 7801e3c` in the lock. Evidence:
     docs/upstream-absorption-audit.md, "Method-pack correctness sync: 2026-11-20".
- Open: three Keane and Neal size figures and two paywalled page or table
  references in the method packs remain unverified and are labelled in place.
  Template blocks for uninstalled R packages were not executed.
- Consistency review (2026-11-20): rule conflicts, method-pack routing,
  tooling defects, and local run failures fixed; canon admissions approved and
  recorded. See decision-log.md "Consistency review after the merges".
- Verification after both merges (2026-11-20): 34 contract tests and the full
  non-smoke suite (457 tests) passed; project runtime parity OK; registry CLI
  reports 2.8; offline upstream audit local_ok=31; whitespace checks pass. The
  presentation smoke and the nine template runs passed on their branches
  before merge and were not repeated. Research Checkpoints B/C do not apply.
- Updated: 2026-10-29.
- Latest maintenance: added a Stage 7 editorial preference to repeat specific
  nouns where demonstrative phrases or pronouns could be ambiguous.
  Evidence: docs/evidence/pronoun-clarity-rule-2026-10-29.md.
- Maintenance verification: registry CLI reports version 2.8; project runtime
  parity reports zero errors; scoped whitespace checks pass. The workflow
  contract test did not complete during this editorial-only change, so no new
  test pass is claimed. Research Checkpoints B/C do not apply to kit maintenance.
- Updated: 2026-10-13.
- README follow-up: expanded the landing page to 281 lines with focused skills,
  checkpoint purposes, project records, delivery layout, and configuration
  examples. Verification: 34 contract tests, 38 README links/anchors, zero
  project parity errors, and clean whitespace checks.
- Latest documentation: shortened the GitHub landing page, added setup,
  workflow, and development guides, a documentation index, and contribution
  instructions. Runtime recipes now use the installed repository environment.
- Documentation verification: 34 contract tests passed, 63 local links and
  anchors checked, project parity has zero errors, and whitespace checks pass.
- Documentation evidence: docs/evidence/github-documentation-2026-10-13.md.
- Latest maintenance: public repository hygiene. Removed 14 reading PDFs,
  12 journal-package files, and one obsolete PR draft from the index while
  retaining local copies; expanded ignore rules and documented local assets.
- Hygiene evidence and handoff: docs/evidence/public-repository-audit-2026-10-13.md.
- Hygiene validation: local-copy preservation and ignore-rule checks passed;
  project parity has zero errors. No commit, push, or history rewrite performed.
- Remaining release issue: prior commits still contain excluded assets.
- Workflow: 2.8, consistent across validator, manifest, and runtime adapters.
- Completed task: revise progression, validation, and writing rules around
  question, evidence, and inference across supported research methods.
- Follow-up completed: adjudication before repair, mechanical-only/background
  decisions, evidence dependence, actor/conflict cold read, and reader-judgment
  stopping rules. Existing review phrase gates were replaced.
- Cross-method sweep completed: shared organization, economic meaning,
  contribution and behavioral interpretation across all nine method packs and
  structural/noncausal stage paths; see migration transfer cases.
- Econometric workflow integration: identification review, rendered figures,
  research-code correctness and replication diagnosis; see upstream audit.
- Latest maintenance: README scope, installation and verification descriptions
  aligned with the implementation; upstream acknowledgments added.
  Validation: 34 contract tests passed; project parity reported zero errors.
- Current evidence: docs/evidence/workflow-2.8-iteration-review.md.
- Migration and illustrative scenarios: docs/workflow-2.8-migration.md.
- Handoff: docs/workflow-2.8-handoff.md.
- Research configuration: no active research.yaml; research.example.yaml remains
  an example, not an assertion that this maintenance task is a Stage 1 project.
- Research Checkpoints B/C: not applicable to kit maintenance. No empirical
  project was advanced or certified, and final C was not run on the kit.
- Open mandatory pause: none for this authorized maintenance task.

## Prior implementation verification

Full test suite: **448 passed**, no failures, using the existing repository .venv
through the manifest runtime CLI and a temporary test profile. `git diff --check`
is clean. Project and user parity checks both report **zero errors** for Claude
and Codex, version 2.8. The validator CLI reports `empirical-workflow 2.8`.

Runtime doctor: zero blocks, five unrelated optional/tool warnings (Node loader,
Quarto version, and three source credentials). No dependency installation or
runtime-view repair was necessary.

## Separate judgments

| Dimension | Current assessment |
|---|---|
| Data/code reproducibility | Kit test commands are reproducible in the existing test environment; no empirical pipeline was rerun. |
| Credibility of research claims | Software verification does not establish empirical claim validity. |
| Discussion readiness | Revised workflow and scenario replay are available for review; no independent manuscript cold read was performed in this maintenance task. |
| Submission delivery | Not applicable; this is a kit change, not a manuscript release. |

## Constraints and next action

Preserve immutable raw data, prospective interpretation, failure history,
reproduction, and the append-only decision log. Do not silently migrate an
existing project's kit_version or close its gates. Do not claim that passing
tests establishes improved paper quality or measured reductions in rework.

Concurrent Management Science template replacement is preserved; see its separate
decision and evidence record. This task does not claim authorship or validation
of that replacement. Shared adapter edits retain its updated template paths.

The previous 2.8 workflow revision is closed. This writing clarification is a
separate authorized maintenance task. The next project can adopt 2.8 through
the documented migration procedure.
