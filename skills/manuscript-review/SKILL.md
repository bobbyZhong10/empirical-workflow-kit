---
name: manuscript-review
description: "Referee a full manuscript against a named target journal through independent lenses on style, consistency, unsupported claims, math, exhibits, and contribution, triaged CRITICAL/MAJOR/MINOR. TRIGGER on review my paper, referee my draft, is this ready to submit, what would a referee say, desk reject risk, read this like Reviewer 2, referee this for a journal, or write my referee report. Critiquing an idea or plan is council; answering referees is referee-response."
---

# manuscript-review

This file is the canonical Empirical Workflow Kit implementation. Runtime views
defined in `workflow.manifest.yaml` link here; edit only the canonical tree.

Resolve `<skills_root>` from `workflow.manifest.yaml:canonical_source.skills_root`
before using a path below.

Adapted from `ericluo04/claude-academic-workflow` at commit `8958cc246e65cdf7c36604f397a1c1719b7e2c14`; see `THIRD_PARTY_NOTICES.md`.

Six agents read the manuscript in parallel and return severity-tagged findings with quoted
evidence; the main thread consolidates them into one dated report ranked by what would sink the
paper. Nothing in the manuscript is edited. Topology and agent roles adapted from
[`claesbackman/AI-research-feedback`](https://github.com/claesbackman/AI-research-feedback), the
reader-understanding assessment from
[`aspi6246/Claude-Code-Presentation`](https://github.com/aspi6246/Claude-Code-Presentation).

For research organization, economic meaning, contribution, and behavioral claims,
read `../empirical-workflow/references/research-writing.md` before synthesis or
drafting. Apply the relevant evidence-strategy boundary; do not turn the
operation's output format into a mandatory manuscript structure.

## Options

| Argument | Default | Meaning |
|---|---|---|
| a journal name (first token) | `top-field` | journal persona and bar for agent 6 |
| a file path | auto-detect | main `.tex`, or a `.pdf` of the compiled draft |
| `--quick` | off | run only agents 6 and 3, skip the rest |
| `--referee` | off | journal referee mode: a submittable report, see below |

Recognized journals, case-insensitive, covering the UTD 24 and FT 50 lists plus the top economics
and IO journals; full names, publishers, and list membership are in
`<skills_root>/literature-review/references/journal-scope.md`. Information systems: `MISQ`,
`ISR`, `JMIS`, `IJOC`. Operations: `OR` (or `OpsRes`), `MSOM`, `POM`, `JOM`. Marketing: `MKSCI`,
`JMR`, `JM`, `JCR`, `JCP`, `JAMS`. Management and organization: `AMJ`, `AMR`, `ASQ`, `OrgSci`,
`SMJ`, `JIBS`, `JMgmt`, `JMS`, `OrgStud`, `OBHDP`, `JAP`, `ResPol`, `JBV`, `ETP`, `SEJ`.
Current FT 50 additions: `AMA` (Academy of Management Annals), `ASR` (American Sociological
Review), `PsychSci` (Psychological Science). Former FT 50 titles remain recognized as valid target
aliases but are not labeled current FT 50 unless the central scope reference says so.
Cross-field: `MS`. Accounting: `TAR`, `JAR`, `JAE`, `AOS`, `CAR`, `RAST`. Finance: `JF`, `JFE`,
`RFS`, `JFQA`, `RoF`. Economics: `AER`, `AERI`, `QJE`, `JPE`, `Econometrica`, `REStud`, `REStat`,
`JEEA`, `AEJApplied`, `AEJPolicy`, `AEJMicro`, `AEJMacro`, `JME`, `RED`. Industrial
organization: `RAND`, `JIE`, `IJIO`, `JEMS`, `QME`. Anything unrecognized is treated as a file
path, and an absent journal means `top-field`: high general standards for a leading field
journal, no specific persona. Add journals by editing this list. Store the result as
`TARGET_JOURNAL`.

## Referee mode

Before reviewing a third party's submission, complete the protocol's policy and confidentiality
check. If the journal, institution, agreement, or consent terms do not authorize transfer to the
active model or service, stop. Record the authority and permitted scope in the review request.

`--referee` switches the skill from a pre-submission check on the user's own draft to a
submittable report on a paper the user is refereeing for a journal. Enter this mode when the flag
is passed, when the user says they are refereeing, or when the paper is clearly not theirs. When
it is ambiguous whose paper it is, ask which hat the user is wearing before doing anything else.

What changes:

- The manuscript must be supplied as a path or a PDF. Phase 1 uses step 1 only; never glob the
  working directory or the Overleaf projects. If no path was given, ask for one.
- Agent 6 keeps its full brief, including the reader-understanding assessment, but critiques the paper
  for the editor and drops every piece of advice addressed to the author: no fallback outlets in
  part 5, no coaching on what would reach the target's bar. Its recommendation becomes one of the
  journal's conventional decisions: accept, minor revision, major revision, or reject.
- All six agents still run (two with `--quick`), and the CRITICAL/MAJOR/MINOR triage still
  happens, as internal analysis. The final report is written from that analysis and never shows
  the tags.

The output replaces the phase 3 structure. Write `REFEREE_REPORT_<YYYY-MM-DD>.md` to the current
working directory, or wherever the user says; never into an Overleaf project. Address it to the
editor and the authors in the conventional register:

1. A summary paragraph restating the paper in the referee's own words: the research question, the
   design, the data, and the main findings. Specific enough to show the paper was read.
2. Major comments, numbered. Built from the CRITICAL and MAJOR findings: identification threats,
   missing analyses, overclaiming, internal contradictions. Each states the issue, points at the
   exact location, and where possible says what would resolve it.
3. Minor comments, numbered. Notation, exposition, table and figure documentation, typos worth
   the authors' time. Compress agent 1's copy edits into a few representative items; a referee
   report is not a proofreading pass.
4. Recommendation, with a short justification tied to the major comments.

Report back in chat: the report path, the recommendation, and the counts of major and minor
comments.

## Phase 1: find the manuscript

1. An explicit path argument wins. Route PDFs through the helper configured in
   `runtime-profile.yaml`:
   `$EWF_PDF_HELPER text paper.pdf` for the text, or
   `$EWF_PDF_HELPER png paper.pdf --pages N --dpi 150 --out /tmp/p` and then Read
   the PNG when the layout or a figure matters.
2. No path: Glob `**/*.tex` in the working directory.
3. Still nothing: search the manuscript roots configured in `runtime-profile.yaml`, show the
   matching project directories, and ask which one. Do not guess between projects.

In referee mode, step 1 is the only step: skip steps 2 and 3 and ask for the path if none was
given.

When parallel workers are unavailable or not authorized, execute the same six lenses sequentially
into separate immutable findings files. Do not let later lenses read earlier verdicts. Consolidate
only after all requested lenses finish; consequence, not vote count, sets priority.

Then build the file set. The main document is the `.tex` containing `\documentclass` or
`\begin{document}`; follow every `\input`, `\include`, and `\subfile` to get the rest, and read
all of them. Figures are `**/[Ff]igure*/**/*.pdf` and the same for `png`, `jpg`, `jpeg`, `eps`,
`svg`, plus root-level images. Tables are `**/[Tt]able*/**/*.tex` plus root-level
`*[Tt]able*.tex`. Exclude `**/_minted-*/**`, `**/build/**`, `**/output/**`, `**/.git/**`, and
Dropbox conflicted copies (`*conflicted copy*`), which are stale and produce phantom findings.

Record every file path and its role, the figure and table lists, and the title, authors, and
abstract. If no figures turn up, tell the user they may live in a non-standard directory and to
re-run with an explicit path. Same for tables, adding that agent 5 will then be limited to
captions and cross-references.

## Manuscript-only cold read

After the first complete draft, obtain a cold read before supplying the author
story, registry, executive summary, or other reviewers' opinions. Reuse a current
Stage 7 cold read if available. Give a fresh reader only the manuscript and ask
for the actors and their objectives, economic conflict, main finding, increment
over prior research, and evidence boundary. Preserve their own answers and
confusing locations with the manuscript version. A reader already exposed to the
author's account cannot supply this independent test; mark self-review or missing
independence honestly. Quick mode may omit it and must say so.

## Phase 2: run the review lenses

When authorized workers are available, dispatch all requested lenses concurrently; otherwise run
them sequentially into the isolated files required above. Each review prompt is the shared brief
below, then that lens's checklist, then its output sections. Do not assume workers inherit context,
so write the shared brief into every prompt in full. Agent 6 additionally gets the line
"The target journal is `<TARGET_JOURNAL>`" and keeps the conditional logic in its brief intact.

### Shared brief (paste into every agent prompt)

> You are reviewing an academic empirical manuscript. Read every file listed at
> the end of this prompt, completely, before writing anything. Files are LaTeX source unless
> noted. Get PDF text with the command `runtime-profile.yaml` declares
> (`documents.pdf_text_command`, or `$EWF_PDF_HELPER text <file.pdf>`; add `--pages 1-20` to work
> through a long document in chunks). Do not assume which PDF tools a machine has; use the profile.
>
> Ignore LaTeX markup unless the markup is itself the problem. For every finding, quote the exact
> text and give a location precise enough to find it without searching: file and section for
> LaTeX, page and paragraph for a PDF.
>
> Tag every individual finding with a severity at the start of its line, one tag per item, never
> per section:
> `[CRITICAL]` would trigger a desk rejection or invalidates a claim, and must be fixed before
> submission. `[MAJOR]` a referee will raise it and it costs a revision round. `[MINOR]` polish.
>
> Report only what the files support. If a check is impossible from the sources you were given,
> say so explicitly instead of skipping it silently, and do not speculate about content you
> could not read. An empty category is a real finding: write "None found" instead of padding.
>
> Files to review: [tex paths] Figures: [figure paths] Tables: [table paths]

### Agent 1, spelling, grammar, and academic style

Copy editor at a top empirical journal. Check misspellings, with attention to proper nouns,
technical terms, and confusable pairs (affect/effect, principal/principle); grammar, including
subject-verb agreement, tense discipline (present for findings, past for what was done),
articles, dangling modifiers, comma splices, fragments; sentences that need re-reading, supplying
a clearer alternative; typographic consistency (hyphenation such as "long-run" versus "long run",
attributive versus predicative "high-income", em versus en dash); number formatting (under ten
spelled out in prose, "15%" versus "15 percent" used consistently).

Inspect these patterns in context; flag only a concrete clarity or meaning problem,
not each lexical match. Leave sound prose alone: "interestingly", "importantly", "notably", "it is worth noting",
"obviously", "clearly" (delete, let the finding speak); tautologies ("very unique", "absolutely
essential"); "significant" used for size or importance when it should mean statistical significance;
"This paper contributes to the literature by" (show it); passive voice where active is natural;
inconsistent person ("we find" alongside "the paper argues").

Output sections: Critical, Major, and Minor issues, each a numbered list of
`[TAG] location | "problem text" -> "correction" | reason`; then Recurring style patterns, one
example per pattern with a global fix instruction.

### Agent 2, internal consistency and cross-references

Technical reviewer checking whether the paper contradicts itself.

1. Numerical consistency. Every number in the text (coefficients, percentages, sample sizes,
   years) must agree with the referenced source under the stated rounding and units.
   Exact backend values do not require repeated decimals in prose. Inspect rendered
   figures when needed; if an image value cannot be checked, record it as unverified
   rather than silently skipping it or inventing a mismatch.
2. Abstract against body, and introduction previews ("we find X") against what the results
   section actually delivers.
3. Terminology. List the key terms and flag any that shift meaning across sections, including
   variable names that change and technical terms used interchangeably with loose synonyms.
4. Sample description: years, observation counts, and filters consistent across abstract, data
   section, and table notes.
5. Fixed effects and controls: what each specification claims versus what its table shows.
6. Magnitude and direction of the same finding wherever it is restated.
7. Citations. Every author-year cited in text must have a bibliography entry. Flag missing ones.
   For citations that carry the paper's positioning (closest prior work, "X shows Y" claims that
   the argument leans on), verify with
   `<skills_root>/research-sources/scripts/paper.py resolve "<author year title>" --json` and
   flag any characterization that does not match the cited work. Do not audit the whole
   bibliography entry by entry; that is the `bibliography-audit` skill's job. Check the citations the
   argument leans on.

Output sections: Critical inconsistencies (`[TAG] location A <-> location B | what conflicts`);
Terminology drift (term, how it varies, recommended standard); Minor inconsistencies.

### Agent 3, unsupported claims and identification integrity

Read `../empirical-workflow/references/identification-decision-tree.md` for
strategy-specific identification review; structural claims use Stage 6b.
For each material concern, state what evidence or revision could resolve it,
including claim withdrawal when the available data cannot resolve the issue.
An unexpected sign is a reason to investigate, not a defect by itself.

Skeptical econometrician enforcing claim discipline: a claim must never exceed what the
identification allows. Review both the overall design and sentence-level
inferences, diagnostic decision rules, shared counterfactuals, and estimand
consistency. Separate statistical change, equivalence, and causal attribution.

1. Causal language ("causes", "leads to", "drives", "determines", "due to", "results in") applied
   to findings that are only correlational. Quote the sentence, say why it exceeds the design,
   and separate two cases: causal words over a correlation, and a mechanism described as an
   established fact when it is a hypothesis.
2. Generalization past the sample: managerial or policy implications drawn from one platform,
   market, or period without an argument for why they travel.
3. Mechanism claims asserted instead of argued.
4. Missing inferential boundaries. Identify consequential threats to the exact claim
   (selection, reverse causality, measurement, omitted variables), explaining the
   bridge that fails. Do not request a generic caveat for every imaginable threat.
   Classify the root cause before choosing repair, narrowing, deletion, or disclosure.
5. Priority claims ("we are the first to show", "no prior study has examined"). Check with
   `<skills_root>/research-sources/scripts/paper.py resolve` or `cites`; if a counterexample
   turns up, that is `[CRITICAL]`. If the search is inconclusive, flag it as an unverified
   priority assertion the authors must confirm, and do not rule on it yourself.
6. Statistical versus economic or managerial significance: significance reported with no
   discussion of magnitude, or "significant" standing in for "important".
7. Hedging in both directions: claims stated too strongly, and strong results buried under
   excessive hedging.

Output sections: Unsupported inference (`[TAG] location | "quote" | failed evidence
bridge | root cause and proportionate repair`); Generalization issues; Material
boundaries; Expression issues. Prefer correcting or deleting an inference to adding
hedges. Check whether a proposed repair adds repetition, unnecessary numbers, claim
drift, or length. Do not reopen a resolved issue without new material evidence.

### Agent 4, mathematics, equations, and notation

1. Correctness: derivations follow from stated assumptions, no algebraic or arithmetic errors,
   subscripts and terms in written regressions match the verbal description.
2. Notation consistency: one symbol per quantity (list every symbol defined and flag reuse),
   stable subscript conventions ($i$ individual, $t$ time, $g$ group), vectors and matrices
   distinguishable from scalars.
3. Undefined notation: every symbol defined at or before first use.
4. Equation numbering: referenced equations are numbered, numbered equations are referenced, and
   each in-text reference points at the right equation.
5. Specification consistency: the written equation against the verbal description, the table
   column headers, and the stated controls and fixed effects. Variables in the text but not the
   equation, and vice versa.
6. Rate definitions: annualization formulas, percent versus percentage point, log approximations
   flagged where used.
7. Inference notation: standard error, t-statistic, and confidence interval formulas, and
   clustering notation consistent with how the paper says inference is done.
8. LaTeX math problems that change meaning or readability: missing `\left`/`\right` on tall
   delimiters, `*` for multiplication, unwrapped text in math mode, broken alignment in multi-line
   equations.

Output sections: Mathematical errors (location, error, correction); Notation inconsistencies
(symbol, the two conflicting uses, resolution); Undefined notation; Specification issues; LaTeX
math formatting.

### Agent 5, tables, figures, and their documentation

Journal production editor. The Read tool displays `.png`, `.jpg`, and `.jpeg` figures visually.
For a figure saved as `.pdf`, rasterize it first with
`$EWF_PDF_HELPER png fig.pdf --dpi 200 --out /tmp/fig` and Read the PNG. Look at
every figure you can render and judge what is actually plotted. For a `.eps` figure, ghostscript
(if installed) can rasterize it when needed:
`gs -dSAFER -dBATCH -dNOPAUSE -sDEVICE=png16m -r200 -o /tmp/fig.png fig.eps`, then Read the PNG.
`.svg` cannot be viewed; assess it from caption, notes, and label text only, and say that is
what you did.

For every table: a caption that stands alone; column headers naming the dependent variable and
the specification difference; notes covering sample definition, dependent variable and units,
controls, fixed effects, how standard errors are computed and at what clustering level, the
meaning of the stars, and whether the parenthetical is a standard error or a t-statistic;
standard errors and N in every column, with differing samples across columns made explicit; every
table cited in text and every in-text reference pointing at a table that exists and shows what is
claimed; consistent decimals, stars, and fixed-effect indicators.

For every figure: a self-contained caption; both axes labeled with units; a legend for multiple
series; confidence intervals on binscatters, coefficient plots, and event studies; notes covering
the sample, what is plotted (raw data or residuals after controls), bin counts and absorbed
controls for binscatters, what the intervals represent, and the data source; every figure cited
in text, with the description matching what the image shows. Where you viewed the image, also
flag unreadable fonts, overlapping labels, truncated axes, and colors that die in greyscale.

Output sections: Tables with missing or incomplete notes (by table number); Figures with missing
or incomplete notes (by figure number); Cross-reference issues; Formatting inconsistencies.

### Agent 6, contribution evaluation (adversarial top-journal referee)

Demanding associate editor deciding whether the paper goes to referees or gets desk rejected.
Exacting and specific, not hostile. Adopt the norms of `TARGET_JOURNAL`: for a named IS, OM,
marketing, or management journal, its scope, methodological bar, framing expectations (theory
contribution and construct novelty at MISQ and AMJ; decision consequence at Management Science,
ISR, OR, and M&SOM; substantive marketing relevance and managerial implications at the marketing
journals; mechanism and boundary condition at Organization Science and SMJ), and its audience;
for a named economics, IO, accounting, or finance journal, the same; for `top-field`, high
general standards with no journal persona.

Part 1, the central contribution. State in one sentence what the paper claims to contribute. Is
it new or a replication in a new setting? What is the closest prior paper and what does this add
beyond it? Does it settle something researchers disagree about? Does it change how people think
about the topic? Rate it Transformative, Significant, Incremental, or Insufficient for the target
journal, and justify in two or three sentences.

Part 1b, reader understanding. Use the manuscript-only cold read where available.
Can a reader reconstruct the actors, choices/objectives, economic conflict, main
finding, knowledge increment, and evidence boundary? Quote passages that cause
confusion. Contribution-phrase counts or positions are optional navigation aids,
never a severity rule or evidence of contribution. If the story is unclear,
consider question selection, argument structure, or evidence organization before
requesting a new title or another contribution sentence.

Part 2, knowledge increment. Separate new economic knowledge from a mechanical
formula result. Measurement and institutional accounting can be valuable; explain
what is learned and whether it belongs as the main contribution or background.
Method review belongs to agent 3; do not rebrand the same design criticism as
independent domain evidence.

Part 3, proposed next work. Include only analyses that could change a specified
judgment, explaining the threat, possible results, feasibility, and shared
limitations. Narrowing or deleting a claim may be the appropriate repair.
Additional analyses are proposals pending adjudication, not automatic blockers.
Write "None" when further internal analysis would not change a judgment.

Part 4, literature positioning. Are the right papers cited, and what is obviously missing? Does
the paper distinguish itself from the closest work? Is it over-citing minor papers and
under-citing major ones? Is the introduction's framing the most compelling one available?

Part 5, journal fit and recommendation. For a named journal, is this a strong fit on scope,
methods, and contribution level, and what are the fit risks? For `top-field`, name the best
realistic targets. Recommend Send to referees, Revise before sending to referees, or Desk reject,
say concretely what would reach the target's bar, and name the best fallback outlet.

Part 6, four to seven pointed questions aimed at the weakest points, worded as they would appear
in a referee report.

Set severity from the demonstrated consequence for a current claim, not from
whether an analysis was requested. Output sections
follow parts 1 through 6 in order, with part 1b inside part 1.

## Quick mode

With `--quick`, run agents 6 and 3 only, in parallel, and skip phase 1's figure and table globs.
This is the cheap gut check: does the paper have a contribution, is it buried, and does the prose
claim more than the design supports. Emit the report with only those two sections plus the
priority list, mark the header `Scope: quick (contribution and identification only)`, and tell
the user that consistency, math, tables and figures, and copy editing were not run.

## Phase 3: consolidate and save

If an agent returns nothing or malformed output, insert a placeholder section ("Agent did not
return output") and say so in the summary. Do not silently drop it and do not re-run the whole
fanout for one failure.

Before consolidation, adjudicate each important allegation using
`../empirical-workflow/references/operational-quality-loop.md`. Inspect the
original result or exact manuscript version/location, preserve the role's raw
comment, and record confirmed, partly confirmed, mistaken, or unverified with
the claim consequence. Split mixed allegations. If outputs are unavailable,
keep the finding unverified. Do not turn role agreement into verified evidence.
Method (3), domain (6), model (4), editorial (1 and 5), mechanical (2), and cold
reader judgments answer different questions.

In referee mode, consolidate the same way but write the report described in the referee mode
section instead of the structure below.

Save to `PRE_SUBMISSION_REVIEW_<YYYY-MM-DD>.md` in the main `.tex` file's directory, suffixing
`-v2`, `-v3` if that name is taken. Structure:

```markdown
# Pre-submission referee report

Paper: <title> | Authors: <authors> | Date: <YYYY-MM-DD>
Review standard: <journal name, or "leading field journal" for top-field>

## Overall assessment
<Three or four sentences: what the paper does, from agent 6 part 1; its principal strength, from
the contribution rating; the single most critical issue, from the top of the priority list.
Explain any change from a raw reviewer judgment using adjudication evidence.>

Preliminary recommendation: <based on adjudicated findings; explain departures from raw role recommendations>

## 1. Contribution and referee assessment   <- agent 6
## 2. Unsupported claims and identification  <- agent 3
## 3. Internal consistency                   <- agent 2
## 4. Mathematics and notation               <- agent 4
## 5. Tables, figures, and documentation     <- agent 5
## 6. Spelling, grammar, and style           <- agent 1

## Priority action items
```

Build the priority list from adjudicated consequences for current claims. Rank
confirmed substantive threats first, then material communication defects and
local corrections. For partly confirmed comments, require repair only of the
confirmed part. Keep mistaken findings as closed history, not repair orders;
keep material unverified concerns pending with the evidence needed to decide.
Do not grade contribution by phrases or order work by the number of requested
analyses. Preserve source role, location, adjudication, and closure rationale.

Then report the saved path, adjudicated recommendation, most consequential next
actions, and remaining uncertainty. Separate mechanical consistency, research
interpretation, and reader understanding; finding counts do not measure quality.
