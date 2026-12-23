# Upstream absorption audit

## Baseline audit identity

- Upstream repository: `https://github.com/ericluo04/claude-academic-workflow`
- Baseline commit: `8958cc246e65cdf7c36604f397a1c1719b7e2c14`
- Re-inspected commit: `8958cc246e65cdf7c36604f397a1c1719b7e2c14`
- Re-inspected on: 2026-09-03
- Result: upstream `main` had not changed since the baseline absorption.

The upstream commit contains 669 tracked files: 70 skill files, 151 shared slide-tooling files,
435 generated site files, five example-deck files, one agent, one output style, and six other
root files. This audit treats generated sites and examples as demonstrations, not independent
workflow instructions. Every source-bearing family is mapped below.

## Global instruction decomposition

The upstream `CLAUDE.md` is not installed as a competing runtime-specific contract. Its contents
were split by responsibility so Claude Code and Codex receive the same research behavior.

| Upstream section | Canonical destination | Disposition |
|---|---|---|
| Voice for documents, emails, code, and reports | `skills/empirical-workflow/references/research-writing.md` and operation-specific writing rules | Absorbed as durable prose, claim, limitation, quotation, and direct-language rules |
| Working style: work-value test and object inspection | `RESEARCH_PROTOCOL.md` and `references/execution-discipline.md` | Absorbed as workflow-wide execution rules |
| Working style: parallel work and critic topology | `research-council`, `manuscript-review`, and focused operation prompts | Absorbed where independent review is substantively required; not imposed as a runtime-specific blanket rule |
| Working style: destructive actions and verification | `RESEARCH_PROTOCOL.md`, `references/execution-discipline.md`, and release skills | Absorbed with explicit authority and evidence requirements |
| Working style: method selection | `references/method-governance.md` and method packs | Absorbed as literature-first method governance |
| Working style: code review | `references/code-review.md` | Absorbed as a focused review taxonomy |
| Working style: browser, paths, and local tools | `runtime-profile.example.yaml` | Converted from personal paths to portable capabilities |
| Research decisions | stage contracts, `method-governance.md`, and source skills | Absorbed into the relevant decision points |
| Research prose | `RESEARCH_PROTOCOL.md` and `research-writing.md` | Absorbed with evidence and effect-size requirements |
| Compact instructions | status, evidence, decision-log, and handoff templates | Replaced by durable cross-runtime state rather than transcript-dependent recovery |

The upstream output style controls Claude's chat presentation and does not reach other runtimes.
Its portable outcomes (answer-first reporting, concise verification, explicit open decisions) are
represented in the adapters and handoff contract. Product-specific UI commands and banned-word
preferences were not made research-validity rules.

## Skill and prompt mapping

| Upstream source | Canonical destination | Files accounted for |
|---|---|---|
| `skills/reading-papers/` | `skills/reading-papers/` facade → `skills/research-sources/` | Upstream name remains directly discoverable; `SKILL.md`, `REFERENCE.md`, and `paper.py` are owned by the canonical target, and the personal Zotero launcher was replaced by runtime-profile configuration |
| `skills/litreview/SKILL.md` | `skills/litreview/` facade → `skills/literature-review/` | Upstream name remains directly discoverable; topic discovery, ranking, deduplication, access honesty, and synthesis prompt are owned by the canonical target |
| `skills/bibcheck/SKILL.md` | `skills/bibcheck/` facade → `skills/bibliography-audit/` | Upstream name remains directly discoverable; entry-level canonical-metadata audit and corrected-copy workflow are owned by the canonical target |
| `skills/council/SKILL.md` | `skills/council/` facade → `skills/research-council/` | Upstream name remains directly discoverable; independent critic fanout and non-voting synthesis are owned by the canonical target |
| `skills/review-paper/SKILL.md` | `skills/review-paper/` facade → `skills/manuscript-review/` | Upstream name remains directly discoverable; multi-role manuscript review and severity triage are owned by the canonical target |
| `skills/referee-response/SKILL.md` | `skills/referee-response/SKILL.md` | Location verification, response drafting, and stress-test prompt absorbed |
| `skills/replication-package/` | `skills/replication-package/` facade → `skills/replication-release/` | Upstream name remains directly discoverable; the canonical target owns the skill and all four scanners, with stronger release authority gates |
| `skills/compile-latex/` | `skills/compile-latex/` facade → `skills/latex-production/` | Upstream name remains directly discoverable; the canonical target owns compile diagnostics, log patterns, and the rendered-figure loop |
| `skills/preregister/SKILL.md` | `skills/preregister/SKILL.md` | Registry-specific fields, MUST/SHOULD/MAY prompts, and retrospective-refusal gate absorbed |
| `skills/course-site/SKILL.md` | `skills/course-site/SKILL.md` | Site/deck boundary, Quarto structure, and publication workflow absorbed |
| `skills/research-talk/` | `skills/research-talk/` | Skill, starter template, four references, and house-style file absorbed |
| `skills/teaching-lecture/` | `skills/teaching-lecture/` | Skill, starter template, five references, and house-style file absorbed |
| `skills/slide-review/` | `skills/slide-review/` | Skill, three references, two scripts, and house-style file absorbed |
| `skills/causal-design/` | `skills/causal-design/` facade plus `methods/causal-design/` and `methods/selection-on-observables/` | Operational skill became the canonical `prompt.md`; thin discovery facades route both runtimes to the split design packs |
| `skills/did/` | `skills/did/` facade plus `methods/did/` | Operational skill became `prompt.md`; canon, details, R template, freshness metadata, and direct discovery retained |
| `skills/iv/` | `skills/iv/` facade plus `methods/iv/` | Operational skill became `prompt.md`; canon, details, R template, freshness metadata, and direct discovery retained |
| `skills/rdd/` | `skills/rdd/` facade plus `methods/rdd/` | Operational skill became `prompt.md`; canon, details, R template, freshness metadata, and direct discovery retained |
| `skills/synthetic-control/` | `skills/synthetic-control/` facade plus `methods/synthetic-control/` | Operational skill became `prompt.md`; canon, details, R template, freshness metadata, and direct discovery retained |
| `skills/field-experiment/` | `skills/field-experiment/` facade plus `methods/field-experiment/` | Operational skill became `prompt.md`; canon, details, R template, freshness metadata, and direct discovery retained |
| `skills/conjoint/` | `skills/conjoint/` facade plus `methods/conjoint/` | Operational skill became `prompt.md`; canon, details, R template, freshness metadata, and direct discovery retained |

`methods/fixed-effects/` is a local focused pack added for the workflow's associational panel
branch. It does not replace an upstream source.

All 20 upstream skill names are now runtime-discoverable. Seven renamed capabilities use thin,
manifest-declared compatibility facades; the facades preserve upstream trigger vocabulary while
the canonical targets remain the only owners of substantive prompts and supporting files.

## Tooling and non-skill files

| Upstream family | Canonical destination | Disposition |
|---|---|---|
| `agents/tikz-reviewer.md` | `agents/tikz-reviewer.md` and `.claude/agents/` view | Absorbed; one canonical agent file |
| `slide-tooling/` (151 files) | `presentation-tooling/` | Scripts, Quarto extension, theme, fonts, MathJax, and licenses absorbed |
| `SETUP.md` | README, `runtime-profile.example.yaml`, `scripts/ewf.py`, and runtime recipes | Decomposed; personal paths and secrets became executable, diagnosable capabilities |
| `ATTRIBUTION.md` and `LICENSE` | `THIRD_PARTY_NOTICES.md` and `docs/upstream-attribution.md` | Attribution and license obligations retained in the embedded notice and detailed lineage |
| `README.md` | repository README and this audit | Capability descriptions, warnings, prerequisites, and architecture absorbed where applicable |
| `.gitignore` | repository `.gitignore` | Relevant generated, cache, environment, and worktree exclusions absorbed |
| `examples/` (five files) | `examples/` and `tests/smoke/run_presentation_smoke.sh` | Replaced with two neutral, compact acceptance fixtures rather than copying personal example content or generated output |
| `docs/` (435 files) | No canonical implementation | Inspected as rendered examples and GitHub Pages output; reusable fonts and tooling already live in `presentation-tooling/` |
| `output-styles/concise-research.md` | Runtime adapters and handoff/reporting rules | Portable outcomes absorbed; Claude-only presentation settings remain user preference |

## Deliberate portability changes

The upstream quickstart creates independent copies under `~/.claude`. This kit replaces that
installation model with one canonical `skills/` tree and manifest-controlled runtime views. The
upstream Zotero launcher hard-codes `~/.claude/secrets/scholar.env` and a personal executable
location; the same capability is represented through `runtime-profile.yaml` and optional tool
discovery. Generated example sites are excluded because they add no research rule and would create
a second copy of the vendored presentation assets.

Because Claude Code gives a same-named personal skill priority over a project skill, the parity
tool also audits optional user-level views. It reports a regular copy as a duplicate implementation
and the installer refuses to replace an unowned collision.

These changes preserve the mature prompts and method content while removing Claude-only storage,
personal paths, duplicate implementations, and generated demonstration output from the portable
contract.

## Repeatable update audit

`upstream.lock.yaml` records the baseline Git object ID, disposition, and local destinations for
every source-bearing upstream family. `scripts/audit_upstream.py --offline` validates the local
mapping without network access. The default online run clones the current upstream ref and reports
source objects as `UNCHANGED`, `CHANGED`, `SOURCE_MISSING`, or `LOCK_MISMATCH`; use
`--fail-on-change` when any unreviewed upstream change must fail automation. The lock preserves the
upstream mirror's genericization discipline while making future re-inspection incremental.

## Writing and instruction update: 2026-10-05

Compared the baseline with upstream commit
[`fad84ebe0d0d83c8ce7d17d3cc5deff49b7d527e`](https://github.com/ericluo04/claude-academic-workflow/commit/fad84ebe0d0d83c8ce7d17d3cc5deff49b7d527e).
This is a scoped review of writing and execution instructions, not a complete
synchronization of the upstream repository. Baseline lock objects remain unchanged.

| Upstream change | Disposition in this repository |
|---|---|
| Plain technical English in CLAUDE.md and the output style (`bd9dbbe`, `d721d38`) | Adapted in research-writing.md: explicit actors, complete sentences, stable terms, and genre-sensitive explanation. No lexical whitelist or sentence-length gate. |
| Purpose-first explanations (`8643c8b`) | Adapted in research-writing.md: purpose, meaning, relevant example, then technical detail as needed. |
| Goal-based plan review (`cf7ff52`) | Adapted in research-council: explicit goal, assumptions, simplification, alternatives, and execution dependencies within existing review records. |
| Parallel tools and long-running commands | Adapted in execution-discipline.md through independent calls and resumable jobs. Agent use remains subject to runtime policy and task needs. |
| Contribution-runway script in review-paper | Not adopted. Phrase position cannot establish contribution or reader comprehension. |
| Automatic Git publication, mandatory delegation, package installation, browser-specific defaults | Not adopted as standing authority. Existing project permissions and runtime capability configuration govern these actions. |
| Presentation tooling, connector changes, and other implementation updates | Outside this scoped update; existing baseline tracking remains in effect. |

The shared contract applies to both runtimes. Upstream output-style instructions
are not installed as a separate competing policy. Existing rules for evidence
boundaries, reviewer adjudication, editorial restraint, and stopping remain in force.

## Econometric workflow adaptation: 2026-10-05

Source: [pedrohcgs/claude-code-my-workflow](https://github.com/pedrohcgs/claude-code-my-workflow),
commit `ae726177e23426b665e0a1eef5fb5bd83bd5b831`. This targeted integration covers
identification review, empirical figures, code review, and replication diagnosis.
It does not replace the separately tracked baseline for the primary upstream.

| Source path | Adaptation and canonical destination |
|---|---|
| `.claude/agents/methods-referee.md` | Evidence-strategy-specific review and resolvable concerns in identification-decision-tree.md and manuscript-review. The source credits Hugo Sant'Anna's clo-author for paper-type branching and the change-of-mind requirement. |
| `.claude/skills/credible-claims/SKILL.md` | Question, completion boundaries and inspectable evidence already reside in module cards; retain those records without introducing a second brief or claim system. |
| `.claude/agents/r-reviewer.md` | Expand code-review.md from simplification to sample, estimand, inference, numerical behavior and reproducibility, with concrete failing evidence. |
| `.claude/rules/r-code-conventions.md` and `.claude/skills/data-analysis/SKILL.md` | Saved computation, plot-ready data, explicit export dimensions, and destination-aware visual review in r-standards.md. |
| `.claude/rules/replication-protocol.md` | First-divergence diagnosis and source/display reconciliation in operational-quality-loop.md, reusing existing evidence links. |
| `.claude/rules/agent-authored-code.md` | Dry-run review for bulk edits and explicit job terminal states in operational-quality-loop.md. |

Stage 6a and 6b route material implementation changes to correctness review.
Stage 7 routes exhibits to rendered inspection and source reconciliation.
Pipeline maintenance reaches the same code-review contract through the quality
loop. Existing method packs remain the source for estimator-specific details.

Deliberate adaptations: an unexpected sign or size is investigated, not scored as
incorrect merely for contradicting theory. Numerical tolerances depend on the
target, not global cutoffs. Probability boundaries are handled according to each
operation's domain, not blanket clipping. Background transparency and font choices
depend on the output medium. Random-number streams must be reproducible without
requiring a universal seed pattern. Named specification differences explain a
replication gap but do not make different targets identical.

Weighted quality scores, automatic publication rules, extra ledgers/passports,
mandatory reviewer personas, and blanket formatting blockers were not adopted.
No estimator implementation or method canon is certified by this integration.

## Scoped re-inspection: 2026-11-20

Compared the baseline with upstream commit
[`7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c`](https://github.com/ericluo04/claude-academic-workflow/commit/7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c),
112 commits after the baseline. Instruction files were compared from `fad84eb`,
the last scoped review. Baseline lock objects remain unchanged because the
method packs and tooling have not been synchronized.

| Upstream change | Disposition in this repository |
|---|---|
| Rerun results built on a wrong specification (`4973b65`) | Adopted in `RESEARCH_PROTOCOL.md` and `execution-discipline.md`; cost decides scheduling, not whether to rerun |
| Forecasts and no-change verdicts are unverified until checked (`3e02a0b`) | Adopted in `RESEARCH_PROTOCOL.md` |
| No attribution footers or session links (`0e9a2d2`) | Adopted and extended to AI co-author trailers in `RESEARCH_PROTOCOL.md` |
| Understanding before deciding (`98fea38`) | Adapted as plain-language decision requests in `RESEARCH_PROTOCOL.md`, without interface mechanics |
| No recap in reports (`3e02a0b`) | Adopted in `RESEARCH_PROTOCOL.md` |
| Preregister skill retired (`ebdc946`) | Adapted: the skill remains callable, and Stage 3 no longer routes observational causal work to preregistration |
| Literature search relaxation order; Crossref print and online years | Adopted in `literature-review` and `bibliography-audit` |
| Method-pack Tier 1 and Tier 2 correctness fixes, dCDH routes, Rao 2026 | Deferred: about 70 items listed in `docs/evidence/upstream-delta-2026-11-20.md`; each needs executed R checks |
| Slide canvas sizing, capture script, filter keys, source rate limiter | Deferred to a tooling change; listed in the same work list |
| Editorial and Dark lab themes, shrink-to-fit overflow classes | Not adopted as defaults; overflow policy reversal requires a user decision |
| Mandatory subagent shell use, automatic commits, package installation, proxy publisher access | Not adopted, consistent with earlier dispositions |

## Presentation and source tooling port: 2026-11-20

Ported from the diff `8958cc2..7801e3c` after reading each upstream change; the
clone was not executed. `upstream.lock.yaml` stays at the baseline because the
synchronization is partial. Evidence and verification:
`docs/evidence/upstream-tooling-port-2026-11-20.md`.

| Upstream change | Disposition in this repository |
|---|---|
| Gates size the headless window to the deck's Reveal canvas | Adopted in `deck-check.mjs` and `stage-check.mjs`, restricted to pixel canvases |
| `stage-check.mjs` hand-planned slides, colour-aware dead steps, `.no-stage` leak exemption | Adopted |
| `stage-slide.lua` `auto-stage: false`, `back-returns: fixed`, `data-jump-land`, `slide-number: false` guard | Adopted in both filter copies; the `starter` reference preset is kept |
| `slide-review/scripts/capture.mjs` single headless run | Adapted: viewport derived from the deck's canvas and margin so scale is 2.0 on any pixel canvas; shared-browser and local-server flow removed from `slide-review` |
| `research-talk/references/narrative.md` | Adapted: theme-independent selection, density, wording, input-case, and notation rules; Editorial arc and "notes optional" not taken |
| `reading-papers/scripts/paper.py` rate limiter, OpenAlex budget marker, DOI aliases, open-access fallbacks | Adopted in `research-sources/scripts/paper.py`; browser User-Agent and Referer spoofing excluded |
| `litreview` per-entry verification, `UNVERIFIED` tag, text-returning searchers | Adopted in `literature-review`; foreground seed-title rule not taken |
| `litreview` audit of new entries before the reply, `% UNAUDITED` marker | Adopted by user decision, through `bibliography-audit` scoped to the run's keys |
| `bibcheck` re-dispatch of missing reports, title overlap in code | Adopted in `bibliography-audit` with a tested `scripts/title_overlap.py` |
| `tikz-reviewer` computes pixel numbers in code | Adopted |
| Stale "pdftotext not installed" text | Replaced with runtime-profile routing in `manuscript-review`, `latex-production`, `replication-release`, and the slide-review failure taxonomy |
| Editorial and Dark lab themes as defaults; shrink-to-fit overflow classes | Rejected by user decision; the starter format and the cut-or-split rule stay |
| `research-talk` "speaker notes optional" | Rejected by user decision; step-carrying slides keep notes |

## Method-pack correctness sync: 2026-11-20

Compared the baseline with upstream commit
[`7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c`](https://github.com/ericluo04/claude-academic-workflow/commit/7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c)
(2026-11-17) for the seven upstream method families. The work list was a
read-only reviewer comparison recorded on 2026-11-20 as
`docs/evidence/upstream-delta-2026-11-20.md`, section "Method packs". Each item
was checked against the focused upstream Tier 1 and Tier 2 commits and the later
fix commits, and each code item was checked against the installed package or its
source before adoption. Paths below are relative to
`skills/empirical-workflow/methods/`.

Every changed `template.R` now runs from top to bottom with no user-defined
functions or closures, opens with a purpose, inputs, outputs, and
constructed-variable header, and carries an estimating-equation comment above
each estimator call. Upstream's `clustered` branching and `lapply(function ...)`
structure were not imported.

Classes not borrowed in any pack: Tier 3 file splits and restructures (for
example conjoint `track-hb.md`/`track-experiment.md` and iv `designs.md`),
stop-point and results-sentence blocks, voice edits, description-trigger
changes, Python ports, the removal of unstructured-data content (`20e3598`), and
the retirement of `preregister` (`ebdc946`, which still exists locally). New
upstream routes that the work list did not name were left for a later decision;
they are listed per pack. Canon additions, which the local canon governance
reserves for explicit human approval, were approved on 2026-11-20 and are
recorded in each affected `canon.md` under "Approved addenda (2026-11-20)".

The lock entries for all seven families now record
`synced_commit: 7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c` and the source OIDs at
that commit. `scripts/audit_upstream.py` anchors such an entry at its own
`synced_commit` instead of the lock's `baseline_commit`.

### conjoint (upstream `dd22c65`, `2e13e7e`, `3e02a0b`)

| Work-list item | Disposition | Note |
|---|---|---|
| projoint 1.1.4 choice level needs `set_qoi()` | Adapted | The manual calls `.qoi` optional, but `R/projoint_level.R` stops at choice level without it. Levels are passed bare because `organize_data.R` adds the `attN:` prefix. |
| `decompose_pAMCE` needs `effect_name`; `target_dist` covers every factor | Adopted | `effect_name` has no default; the source checks target marginals against the sample factor and level order. `pair = TRUE, pair_id` added. |
| WTP ratio has no finite moments (Daly, Hess, and Train 2012) | Adapted | Draw-by-draw WTP from the pooled four-chain array with a sign-constrained (lognormal) price; quantiles per respondent and pooled. A normal price gave WTP means from 0.81 to 2.00 across five replications; the lognormal price gave 1.04 to 1.05. |
| Four seeded bayesm chains, R-hat below 1.01, ESS above 400 | Adapted | A `for` loop over four seeds, diagnosed with `posterior::summarise_draws` and a rank overlay. bayesm starts every chain at `betafmle`, so the text says one chain's split R-hat cannot detect chains settling in different regions. |
| Citation years and cregg version | Adopted | Ham, Imai, and Janson 2024; Goplerud, Imai, and Pashley 2025; cregg 0.4.0 (0.3.7 does not exist in the CRAN archive). |
| Factual corrections in examples | Adopted | Origin effect, removed K of 5 to 6, ocean-view 0.175 to 0.082, 4 versus 7 point sampling error, Bansak 2023 p. 502, ridge marked unconfirmed; canon lines 50, 193, 301. |
| Screening FDR q = .10; cluster by respondent | Adapted | Clustering justified by the sampling design; Romano-Wolf is the confirmatory default with Holm as fallback; PRDS labelled the skill's judgment; live `p.adjust` BH and Holm lines. |
| Rao 2026 fork rule against fractional efficient designs | Adapted | Rule added with its two reasons and the weighted-randomization exception. Rao 2026 is an approved canon addendum (2026-11-20). |
| Extra: Liu and Shiraito figures, Sonnier RMSEs, bayesm authorship, Vehtari over Rossi for MCMC practice, `cjoint` takes `df_est`, logitr `randScale = "ln"`, FindIt `screen`, package index | Adopted | FindIt argument names confirmed against open sources on 2026-11-20; the Sonnier RMSE table remains unverified. |
| Not borrowed | Rejected | Track split, canon trimming, quote-bank move, Bansak and Jenke 2025, IMCE route, Stan LKJ, AKM 2023 preprint, choice-share rule, cmdstanr route, the rest of the Rao 2026 pass (about 15 new sources), LLM-respondent paragraphs, page-only additions. |

### field-experiment (upstream `9e467a6`, `712d4e9`)

| Work-list item | Disposition | Note |
|---|---|---|
| Lee bounds trim share negative when treatment lowers observation | Adopted | Two explicit branches trim whichever arm is observed more; the bootstrap counts draws that flip the branch. The old function errored with `'probs' outside [0,1]` on such data. |
| Imbens-Manski critical value | Adapted | The `uniroot` closure became a grid on [1.6, 2] at step 1e-5; it matches `uniroot` to 1e-5. Stoye 2009 caveat added. |
| Lin adjustment under stratified assignment | Adopted | `lm_lin` includes stratum indicators (Cytrynbaum 2024; Liu and Yang 2020; Bai et al. 2024 for pairs). Overall centering of the indicators gives the same estimator as within-stratum centering. |
| Log OLS invalid with zeros (Chen and Roth 2024) | Adopted | Per-arm Poisson quasi-likelihood imputation, reported in levels and as a share of the control mean; log OLS kept only for strictly positive outcomes. |
| Design-consistent variance check | Adopted | Limited to stratified and paired designs, not clustered assignment (Abadie et al. 2023). |
| Generalized Lee bounds (Semenova 2025); confidence sequences | Adopted | Named routes; Johari et al. 2022, Waudby-Smith et al. 2024, and Ham et al. 2026 cited, not implemented. |
| Multi-arm attribution; Guo and Basse footnote | Adopted | Freedman 2008 and Negi and Wooldridge 2021, 2025. The footnote wording was confirmed against footnote 8 of arXiv v1 on 2026-11-20. |
| ri2, randomizr, Monte Carlo SE | Adopted | ri2 0.5.0 NEWS confirms too-narrow nulls with multi-term formulas; randomizr 2.0.1. Upstream's 0.018 is the SE at power 0.8 (0.022 at 0.5); both stated, and simulations raised to 2000 (SE 0.009). |
| Extra: rank RI as `y_rank ~ z`, "far less precise", network asymptotics (Leung 2022; Savje et al. 2021), Bertanha-Imbens scope, RATE name, `causal_forest` clusters only under cluster assignment, package pins | Adopted | Local estimatr is 2.0.1, not upstream's 2.0.0. |
| Not borrowed | Rejected | `clustered` branching, cluster-bootstrap closures, CV3 and wild small-G block, hand-coded Romano-Wolf, GenericML, dfadjust (not installed), new design routes (ratio metrics, CUPED, Su-Ding, rerandomization, switchback, stepped wedge, adaptive designs), an unverified probit claim, and the power "1,302" note (local 1,130 recomputes correctly). |

### rdd (upstream `2acca95`, `2af88a0`)

| Work-list item | Disposition | Note |
|---|---|---|
| `bws` is a 2 by 2 matrix; scale b with h | Adopted | Indexed by `bws["h", ]` and `bws["b", ]`; the sensitivity loop scales both. Positional indexing returned the left side only. At k = 1 the old loop gave CI [2.16, 5.57] against the main fit's [2.00, 4.67]; the new loop reproduces the main fit. The manual first-stage F now uses side-specific bandwidths. |
| `fuzzy = list(d, "ar")` | Adapted | rdlocrand 3.0 still accepts `c(d, "tsls")`, but that returned an NA p-value; `"ar"` is the weak-instrument-robust statistic. |
| Kolesar and Rothe: clustering on a discrete score undercovers | Adopted | Wording replaced in four files; RDHonestBME pointer added. Upstream's 58 percent figure not added because it was not verified. |
| `rdwinselect` takes `cutoff=` | Adopted | `c=` worked by partial matching; the change removes that fragility. |
| RDHonest data-driven M, `rdmde()`, rdlocrand 3.0, rdrobust 4.1.1 `stdvars` | Adopted | Checked against RDHonest 1.0.2 source (`MROT()` when M is missing), rdlocrand 3.0 (HC3 default, `firststage=`), and rdrobust 4.1.1 (`stdvars = TRUE`). |
| Weak fuzzy first stage | Adopted | Anderson-Rubin through `rdrandinf` in the window and Noack and Rothe 2024 in the continuity framework. Noack and Rothe 2024 is an approved canon addendum (2026-11-20). |
| Extra: local randomization "stronger and different, not nested", coverage figure attribution, Imbens-Kalyanaraman bandwidth, red flags as the skill's judgment, covariate citation, Mixtape case count | Adopted | |
| Not borrowed | Rejected | rddensity `vce` default change (explicit jackknife is correct), new routes not on the list (no-interference, Gerard-Rokkanen-Rothe bounds, Dong-Kolesar, rd2d, rdhte, Hsu-Shen, Ghosh-Imbens-Wager), methods-paragraph expansion, unverified page pointers. |

### iv (upstream `cfb10f9`, `a3c7501`, `666cfcf`)

| Work-list item | Disposition | Note |
|---|---|---|
| `ave(FUN = sample)` on single-shock strata | Adapted | Replaced by a within-stratum permutation in a `for` loop. The old call returned stratum labels instead of shock values when a stratum had one shock. |
| `feols(S[,k] ~ ...)` | Adapted | One multi-response `lm(S ~ x1 + x2)`; the old call errored, and `z_var` was undefined. |
| ivmte scoping | Adapted | The bounds closure became a `for` loop over alpha that includes the headline value. Not run: ivmte is not installed. |
| Archived cplexAPI | Adopted | Removed from the solver check (archived on CRAN 2021-11-05). |
| Shift-share `sum_shares` | Adopted | `controls = ~ x1 + sum_shares`. |
| Monotonicity test against [0, 1] | Adapted | Rejects only when the 95 percent CI misses [0, 1]. |
| Cunningham and Finlay 2013; quotation and figure attributions | Adopted | The "storms" line is Cunningham's; Chan, Gentzkow, and Yu report 39 percent of diagnosis-rate variation. |
| Keane and Neal figures; F = 10 size about 13.5 percent | Adopted, partly verified | Confirmed against the open 2021 working paper on 2026-11-20: the -0.92 correlation (Table 3), 100 percent rejections at rho 0.8, 0.2 percent power at rho 0.5, the prior-on-rho figures 26, 47, and 65 (Table 8), and the ladder certification rows (Table 1). The 13.5, 8.6, and 6.4 percent sizes and the 50 row remain unverified because the published version is paywalled. |
| LIML, CLR, Andrews and Armstrong conditions | Adapted | LIML many-instrument consistency needs homoskedasticity (HFUL otherwise); jackknife AR and LM or Yap under heterogeneity. Upstream's flat claim that CLR fails was softened to "derived for a fixed instrument count". |
| VtF is Lee et al. 2023; average monotonicity | Adopted | Sufficiency credited to FLL and necessity to GHK. |
| One-sided noncompliance identifies the ATT; scope corrections | Adopted | Huntington-Klein weighting only with non-binary Z or D; examiner clustering not justified by assignment; Stevenson figures via Cunningham's replication. |
| Extra: `gmm(type = "cue")` exists, `IVoverid` on the fitted object, AR equals the reduced-form t only at a zero null, Moreira 2009 UMPU conditions, Imbens 2014 attribution, jackknife test names, UJIVE "approximately unbiased" | Adopted | `IVoverid` usage and the Imbens 2014 numbers were confirmed against open sources on 2026-11-20. |
| Not borrowed | Rejected | designs.md split, refusal paragraphs, flagged addenda (Wang-Zhang, Coulibaly et al., Słoczyński, FEJIV, Mogstad-Torgovitsky, Ferman, Hahn et al.), KMOR 2025 route, clusterIV and ssBartik rows and block, ManyIV `inference=` expansion, Mixtape renaming. |

### synthetic-control (upstream `b94b2ac`, `cbae15b`)

| Work-list item | Disposition | Note |
|---|---|---|
| augsynth fails on a column named `unit` | Adapted | Single-treated `augsynth()` errors ("Column `1` doesn't exist") at augsynth 0.2.0 @ `7e70072`. Upstream's claim that `multisynth` also fails is wrong at that commit: it ran with identical results, so only the single-treated path is named. `progfunc` options, missing `n_factors`, and the ggrepel dependency were checked in the source. |
| SCtools masks `plot_placebos` | Adopted | Namespaced `tidysynth::plot_placebos` and `SCtools::plot_placebos`; the signatures differ (checked in source; SCtools not installed). |
| scinference needs `ci = TRUE` | Adopted | The default `ci = FALSE` returns NA bounds (checked in source; not installed). |
| Attribution and wording corrections | Adopted or adapted | "Do not use canonical SC" routes to SDID or augmented SC; Abadie 2021 attribution; Kaul et al. 2022 on outcome-lag predictors with an all-lags benchmark; "must be large too"; gsynth parametric bootstrap coverage under unequal error variances; separate BSTS and Bayesian SC rows; `future` `multiprocess` now errors; fect `cv.rule = "1se"`. Abadie (2021) footnote 9, sections 5 and 6, and the CausalImpact discussion in section 8 were confirmed on 2026-11-20; the sparsity locator was corrected from section 5 to section 4, and the Li-Sonnier package sentence now says no R package implements it and mlsynth does in Python. Li-Sonnier pages 457 and 468 remain unverified. |
| Extra: tidysynth `i_time` is the last pre-period, augsynth pin `7e70072`, anticipation costs, sparsity condition, large-J qualification (Ferman 2021), one treated unit routes to did Fallback B | Adopted | |
| Not borrowed | Rejected | Staggered SC routes, sequential SDID, GeoLift and market selection, MUSC, pretrend test, upstream's flagged canon addenda, Mixtape title change (unverified), CausalImpact tuning advice. |

### causal-design, selection-on-observables, fixed-effects (upstream `68457df`, `2602d40`, `805a546`)

| Work-list item | Disposition | Note |
|---|---|---|
| fixest keeps units without variation | Adopted | Confirmed in fixest 0.14.2: all rows and unit effects are kept when some units never vary. fixed-effects template counts those units. |
| Clustered SEs conservative only asymptotically | Adopted | In shared-rules and canon, with the AAIW correction and a small-G rule (CV3 with wild restricted bootstrap, CR2 cross-check; one treated cluster routes to synthetic control or Fisher randomization inference). |
| Romano-Wolf versus Holm | Adopted | "At least as powerful as Holm; the gain grows with dependence." |
| On/off treatment routing | Adapted | Upstream's rule, plain FE only when all units switch together, was corrected on 2026-11-20: when every unit switches on the same dates, d_it = d_t and the period effects absorb it. Two-way FE needs timing variation across units; simultaneous switching is a before-after design with no time control and returns to causal-design triage; staggered or on/off switching with heterogeneous effects goes to dCDH; a continuous intensity with no stayers goes to did. fixed-effects, causal-design, did, and the decision tree state the same rule. |
| Exemplar venues | Adopted | |
| Matching bias and trimming | Adopted | Abadie and Imbens 2006; trimming breaks double robustness. The work-list lines `prompt.md:186` and `selection-on-observables/details.md:12` concern Rosenbaum design sensitivity, which was renamed and separated (Rosenbaum 2004). |
| Package versions | Adapted | WeightIt 2.1.0, MatchIt 4.8.1, marginaleffects 1.0.0, cobalt 5.0.0, policytree 1.2.5 match the installed versions; estimatr is 2.0.1 locally. estimatr 2.x with `fixed_effects` and `clusters` defaults to CR0, which upstream's `packages.md` misstates. No `packages.md` was created. |
| Oster delta (Masten and Poirier 2026) | Adapted | Upstream drops the delta. Locally it is not a reporting standard; when a coauthor or referee asks, report it beside the Cinelli-Hazlett values and state its limits. Diegert, Masten, and Poirier and the Long Story Short bounds are added. |
| Orphan `clarke2020romano` | Adopted | Removed; nothing in the repository cites it. |
| Extra: Arkhangelsky-Hirshberg claim, TWFE scope and stacked caveat, gsynth bootstrap bias, judge-dummy 2SLS bias, adoption-date panels to did, AIPW attribution, surrogate-index assumptions, interference scope, machine-coded variables, cluster-level RATE split, `lm_weightit(cluster=)` | Adopted | The old unit-level RATE split put every cluster in both halves. |
| Not borrowed | Rejected | Interrupted-time-series route, copula pointers, the selection-on-observables refusal rule, Imbens-Xu placebo, overlap citation, bandit route, ex-post power section, FDR rewording, and upstream bibliography metadata edits for other keys that could not be verified. |

### did (upstream `ea3018e`, `b655a26`, `f810b6e`, `ffeb8a7`, `3e02a0b`)

| Work-list item | Disposition | Note |
|---|---|---|
| csdid 2.0.0 defaults | Adopted | Universal base period and not-yet-treated controls are the defaults; `long2` applies only to 1.8x. Confirmed against open sources on 2026-11-20. |
| Variance-weighted ATT | Adapted | The old text set VWATT against the simple ATT under constant effects, where the two are equal. Now: with effects that differ across units but not over time, TWFE identifies the VWATT; effects that change over time add a further bias term. |
| Selection on baseline Y(0); martingale condition | Adopted | Ghanem et al. Corollary 3.3; mean reversion is the Ashenfelter dip; HonestDiD anchor. |
| Saturated DDD invalid with covariates or staggered timing | Adopted | New `triplediff::ddd()` and `agg_ddd()` block, checked against the 0.2.4 help and run. |
| Plain stacked regression identifies no ATT | Adopted | Wing et al. 2024. |
| Citation and claim corrections | Adopted | Arkhangelsky and Hirshberg 2023; unit index; BJS underidentification; joint F; Roth 2022 figures; Daw and Hatfield, the bracketing direction, Ding and Li; Roth and Sant'Anna 2023; Gourieroux et al. 1984 in place of Wooldridge 1997; negative-weights citation is dCDH 2020 and Sun-Abraham; clustering cites AAIW 2023 and reports G; `DIDmultiplegt` is a `mode` wrapper; Bellégo 2025; two lpdid versions; MNW scope and RI-t caveat. |
| Single treated cluster | Adopted | CV1, CV3, and wild cluster bootstrap fail; routes to synthetic control or Fisher randomization inference. From `3e02a0b`: two or more treated units with passing pretrends stay in did with RI or Conley-Taber. |
| dCDH routes: `did_had`, `did_multiplegt_stat`, several treatments | Adapted | Calls verified against installed DIDHAD 2.0.0 and DIDmultiplegtSTAT 1.0.0 and run on simulated data. They live in details.md, not the template, because they need a different data layout. `references/identification-decision-tree.md` now routes dose-response and heterogeneous adoption to them with their conditions. |
| Inline the `honest_did` S3 adapter and `norm_diff` | Adopted | The straight-line HonestDiD code reproduces the adapter exactly (`all.equal` TRUE for both sensitivity tables and the original CI). |
| Extra: summclust 0.7.0 reports the wrong G, `DIDmultiplegtDYN` needs `polars`, `att_gt` argument notes, refusal list, "imputation is no covariate route", on/off plain-FE rule, cdid version | Adopted | Both package traps reproduced locally. cdid is 1.3.0.1 on CRAN, not upstream's 0.1.1. |
| Not borrowed | Rejected | Machine-coded-variable handoff (added and later removed upstream), Deb et al. aggregation weights, Liu 2025 cohort-anchored HonestDiD, Caetano et al. bad controls, scpi and stagsynth routing, stepped-wedge handoff. The new keys were approved as canon addenda on 2026-11-20. |

### Decision tree

`references/identification-decision-tree.md`: the dose rows route a dose that
every treated unit starts on one date to 2SLS on a positive-dose indicator when
never-treated units exist and to `did_had` when they do not, a changing dose
with stayers and no dynamic effects to `did_multiplegt_stat`, and a changing
dose with no stayers to the did pack; on/off treatment goes to plain FE only
when switch dates differ across units and a constant effect is defended,
simultaneous switching for every unit is flagged as a before-after design with
no time control, and heterogeneous effects go to `did_multiplegt_dyn`; the
fixed-effects row is limited to those cases; Q2 adds several treatments and
one-treated-cluster routing; and the "fewer than 40 clusters, use the wild
cluster bootstrap" line is replaced by the shared-rules clustering rule.

### Bibliography

`causal-design/references.bib` drops the orphan `clarke2020romano` and gains 53
entries copied from upstream `causal.bib` at `7801e3c` with their upstream
verification comments (386 entries, no duplicate keys or DOIs). These entries
were not re-resolved locally; run `bibliography-audit` on them before a
manuscript cites them.

### Template execution on synthetic data (2026-11-20, R 4.6.1)

Each template was copied to a scratch directory, its CONFIG data lines were
replaced by a synthetic generator, and calls to packages that are not installed
were commented out in the copy only. All nine copies exit 0. No package was
installed for this check.

| Template | Synthetic data | Not executed (package not installed, or commented in the template) |
|---|---|---|
| conjoint | 300 respondents by 5 paired tasks with a repeated task; HB data of 120 respondents by 12 tasks with a lognormal price | projoint, ashr, cjoint, CRTConjoint, factorEx, FindIt, logitr |
| field-experiment | 600 units in 6 strata with clusters, 30 percent zero outcomes, attrition raised and lowered by treatment | ri2 calls; commented RobinCar, wildrwolf, PowerUpR, DeclareDesign lines |
| rdd | 3,000 units, fuzzy take-up at the cutoff, two covariates | section 8 (rdmulti, commented in the template) |
| iv | 600 units in 60 clusters, examiner cells, shift-share shocks with single-shock strata | ivDiag, bpbounds, ShiftShareSE, ivmte; ManyIV replaced by a stand-in that checks control flow only |
| did | 200 units by 20 periods in 40 clusters, three cohorts and never-treated, eligibility partition; run with and without a covariate | none |
| synthetic-control | 25 units over 1970 to 2000 from a one-factor model | SCtools, scinference, CausalImpact (commented in the template) |
| causal-design, selection-on-observables | 60 clusters of 25 units, confounded treatment, heterogeneous effect | none |
| fixed-effects | 80 units by 8 periods, 11 units without within variation | none |

Old-code failures reproduced on the same data: field-experiment Lee bounds
error when treatment lowers observation; rdd sensitivity loop CI that ignored
the main fit's pilot bandwidth; iv `ave(FUN = sample)`, `feols(S[,k] ~ ...)`,
the undefined `z_var`, and `df` resolving to `stats::df`; synthetic-control
`augsynth()` with a `unit` column; did summclust G miscount and the missing
`polars` load; conjoint WTP means without finite moments; causal-design
unit-level RATE split under cluster assignment.

### Open items

- Canon admissions were approved on 2026-11-20 under the canon governance
  rule: Noack and Rothe 2024 (rdd), Rao 2026 and the other single-rule
  conjoint sources, and the new did, iv, synthetic-control, causal-design, and
  field-experiment bibliography entries, whether prompt.md and details.md cite
  them by key or by author and year. Each is recorded under "Approved addenda
  (2026-11-20)" in its canon.md with a Read line; none was read in full in this
  kit.
- Fact check of 2026-11-20. Confirmed against open sources: the Keane and Neal
  -0.92 correlation (2021 working paper, Table 3), 100 percent rejections at
  rho 0.8, 0.2 percent power at rho 0.5, the prior-on-rho figures 26, 47, and
  65 (Table 8), and the ladder certification rows (Table 1); the Imbens 2014
  numbers; `IVoverid` usage; the Guo and Basse footnote (footnote 8, arXiv v1);
  the FindIt argument names; Abadie (2021) footnote 9 and sections 5 and 6;
  CausalImpact in Abadie (2021) section 8; and the csdid 2.0.0 defaults.
  Corrected: the Abadie sparsity locator (section 5 to section 4) and the
  Li-Sonnier package sentence. Still unverified because the published versions
  are paywalled: the Keane and Neal 13.5, 8.6, and 6.4 percent sizes and the 50
  row, Li-Sonnier pages 457 and 468, and the Sonnier RMSE table.
- Upstream additions outside the work list that were left for a later decision
  are listed under "Not borrowed" in each pack table. The largest are the rest
  of the Rao 2026 conjoint pass and the rdd no-interference and
  Gerard-Rokkanen-Rothe routes.
- The 53 bibliography entries keep upstream's verification notes but were not
  re-resolved here.

## External workflow survey: 2026-12-23

Scoped review of `hanlulong/awesome-ai-for-economists` (as pushed on
2026-11-07) and the tools listed on openecon.ai. Only rules that add to this kit
and agree with recorded user decisions were adapted. Details:
`docs/evidence/external-workflow-review-2026-12-23.md`. No lock entry was added,
because no source file was imported.

## DiD method update: 2026-12-23

The 57 commits of `pedrohcgs/claude-code-my-workflow` from `ae72617` to
`fe70774` contain no DiD method change. The DiD pack was updated from package
releases, published errata, and the journal version of the continuous-treatment
paper instead. See `docs/evidence/did-method-update-2026-12-23.md`.
