# Execution Discipline

## Work-value test

Before each module, briefly state its economic question and importance,
competing explanations, observable data, what the design can distinguish, and
the result that would change the current judgment. Reuse its Evidence card.
Close with what was learned, what remains indistinguishable, and continue,
demote to background, delete/narrow, or stop with a reason. Before estimation,
ask whether success would only reproduce a formula or institutional rule. State
what unresolved economic question that fact answers; useful background need not
be promoted to the main contribution. Measurements, descriptive evidence,
institutional accounting, and conditional models need a knowledge gain, not a
causal label. A completed regression or registered prediction is not that gain.

Before adding work or acting on a mid-task finding, name the judgment that the
work could change and the evidence needed. Merely resolving a gate or adding a
reported figure is insufficient. If no plausible result changes a judgment,
do not expand the current task. A third iteration of a measurement triggers a step-back review of
whether the measurement still belongs in the study.

Read the plan of record at the start of each phase and after a material pivot.
Check whether an analysis already running will answer the new question before
starting another one.

## Inspect before judging

Look at the object before building or applying a classifier, score, or
measurement. Open the file, data record, table, log, image, slide, or figure.
For a visual defect, inspect the relevant region at sufficient resolution
before deciding whether labels overlap, text is unreadable, or contrast fails.

A job state, file content, table value, external-tool response, or reviewer
claim remains unverified until inspected. State what was checked and how. Mark
anything else unconfirmed.

## Concurrency and independent work

Parallelize independent reads, searches, and review lenses when the runtime
supports it and the user or runtime policy authorizes parallel workers. Keep
synthesis, coupled design choices, and tasks that share mutable state in one
context. Browser sessions and other singleton resources remain serialized.

Batch independent tool calls where supported; keep dependent choices and shared
state changes sequential. For a long-running operation, use a resumable job or
bounded waits so progress and new user input can be handled. Delegate only when
isolation or independent work benefits the task and the runtime permits it;
duration alone is not a reason to create another agent.

An independent worker at a decision point returns options and a recommendation
but does not exercise authority it was not granted. Resume a stalled worker
with the established facts and a finish-only request before replacing it. All
worker output is inspected before it enters project evidence.

## Scope and change control

- Finish the named atomic task. Pre-existing bugs, performance issues, missing
  documentation, and unrelated cleanup become follow-ups unless the requested
  behavior cannot work without them.
- Edit the smallest relevant region. Preserve unrelated working-tree changes
  and show diffs for author prose.
- Deleting research files, force-pushing, and overwriting data in place require
  explicit authorization at the time of action. Replacement artifacts are
  verified end to end before an old version is retired.
- Never infer sign-off from a question or request for clarification. Record the
  exact approved option and its scope.
- A known implementation ceiling receives a comment naming the ceiling and the
  upgrade condition.
- Apply a correction to exactly the scope the user named: every occurrence of
  the named item, including appendices, every slide, and every affected page,
  and nothing beyond it. Removing an excessive explanation does not remove the
  basic comment. If the scope is ambiguous, ask in one line before changing more.
- A standing instruction persists across rounds until the user withdraws it.
  Before each round, reread the paper story and status for such instructions,
  for sources the user named, and for designs already settled.
- Do not add analyses, robustness checks, sections, or constraints the user
  did not ask for. That includes table or page caps, length matched to a
  reference paper, and items the user already declined. Suggest them in one
  line instead.
- Before a large or slow operation, such as a download of many gigabytes, a
  full-sample rerun, or a job that will take hours, state its size and expected
  duration and wait for approval. During a long job, report progress with an
  estimate based on observed throughput. Expense decides how a rerun is
  scheduled, never whether a result built on a wrong specification is rerun.

## Artifact hygiene

- Produce only the requested deliverables. Build by-products (LaTeX auxiliary
  files, knitted HTML, caches, logs), scratch diagnostics, and temporary
  folders go to a scratch location, or are deleted before work is reported.
  Never leave them in the project.
- Do not add unrequested content to a README, a code comment, a deliverable, or
  the repository, such as build instructions, explanatory notes, or
  version-history narration.
- Do not edit the user's drafts, collaborator material, locked analysis code,
  or a template the user supplied without explicit permission. Do not change
  an estimator, unit of analysis, or reported test the user has fixed. Propose
  the diff and wait.
- A cleanup request authorizes removing obsolete working files, superseded
  rounds, archive folders, and redundant notes. Delete them rather than
  archiving them, and merge duplicated documents. Leave raw data, earlier
  top-level project folders, and anything the user said to keep untouched. Ask
  when a file's status is unclear. Afterwards, list what was removed and what
  remains.
- When work happens in a separate worktree or branch, say where the result is
  before the user looks for it in the main checkout.

## Verification and thresholds

Every non-obvious threshold and default carries a one-line literature basis or
a labeled judgment rationale. Search terms and candidate values come from the
source index, field list, schema, or documented vocabulary. A failed exact
search is reported; do not silently switch to a remembered near-synonym.

Fresh verification precedes a claim that a build, test, analysis, stage,
handoff, or release passed. The evidence includes the command or procedure,
the inspected output, the time, and any omitted checks.

Run a self-review pass before reporting a task as done, so the user does not
have to ask for another check:

1. Reread the request and every standing instruction. Check each item against
   the artifact itself, not against a summary of the work.
2. Run changed code end to end from a clean session in its own folder. A
   reference to a file outside the project, or an absolute path, is a failure.
3. Render and inspect visual output at its intended size, and compare
   reported numbers and decimal places with their source tables.
4. Search the project for leftovers of removed or renamed content and for
   stale statements in status, configuration, and README files.
5. Check that a check can fail. A test that holds by definition, or a pass
   based only on an output file existing, is not verification.

Report what was checked and what was not. If the pass finds a problem, fix it
before reporting.

## Stop and reopen

After a repair, check for repeated qualifiers, unnecessary numbers, claim drift,
and length inflation as well as the original defect. Stop homogeneous revisions
once core issues are resolved and boundaries are accurately expressed. Do not
reopen a withdrawn claim under new wording. Consult the current paper story and
status for advisor requirements, settled variable interpretations, withdrawals,
and open questions; decisions remain in decision-log.md.

Each revision states which reader judgment it could change. Update narrative
magnitudes when their direction, substantive scale, payment ranking, or position
relative to a relevant threshold changes. Otherwise retain adequate rounded
prose and correct exact exhibits and backend records where needed. This does not
permit stale or misleading numbers. Do not repeat accurately stated conditions
or reopen internal editing solely for another decimal or equivalent qualifier.

An intrinsic data limit is a reason to narrow, delete, seek new data, or stop.
Another test needs a stated possibility of changing a judgment. A reader who
understands the argument but questions its interest supplies external feedback,
not a request for another title or an automatic robustness battery.
