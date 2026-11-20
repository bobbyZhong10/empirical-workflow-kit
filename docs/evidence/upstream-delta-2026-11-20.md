# Upstream delta not yet absorbed: work list

- Date: 2026-11-20.
- Upstream: `ericluo04/claude-academic-workflow`, baseline `8958cc2`, compared
  at `7801e3c` (2026-11-17).
- Status: these are reviewer findings from a read-only comparison. Verify each
  item against the upstream diff and run the affected code before adopting it.
  Paths are relative to `skills/empirical-workflow/methods/` unless stated.
  Line numbers refer to the files as they were on 2026-11-20.

## Method packs

The local packs match the baseline apart from path rewrites and governance
headers, so every upstream correctness fix below is still missing. Port fixes
as straight-line code following `references/r-standards.md` "Script style".
Upstream templates moved toward closures and branching; do not import that
structure.

### conjoint (upstream dd22c65, 2e13e7e)
- projoint 1.1.4: a choice-level call needs a `set_qoi()` object (`template.R:70-75`).
- `decompose_pAMCE` requires `effect_name`; `target_dist` needs every factor (`template.R:137`).
- WTP ratio has no finite moments when the price coefficient has density at zero (Daly, Hess, and Train 2012): compute it draw by draw with a lognormal price and report quantiles (`prompt.md:291`).
- One bayesm chain cannot give R-hat: run four seeded chains and check R-hat below 1.01 and ESS above 400 (`details.md:243`, `template.R:189`).
- Citation years: Ham, Imai, and Janson 2024; Goplerud, Imai, and Pashley 2025; cregg 0.4.0 (`canon.md:325,327`, `details.md:314`).
- Factual corrections in examples (`prompt.md:102,106,116,139,225`, `canon.md:50,193,301`).
- Screening FDR at q = .10; cluster by respondent (`prompt.md:153,178`, `details.md:203`, `template.R:87`).
- Rao 2026 fork rule against fractional efficient designs.

### field-experiment (9e467a6, 712d4e9)
- Lee bounds trim share goes negative when treatment lowers observation (`template.R:127`): use two explicit branches.
- Lin adjustment under stratified assignment needs stratum indicators (Cytrynbaum 2024; Liu and Yang 2020) (`prompt.md:89,224`, `template.R:66`).
- Log OLS is invalid with zeros: Poisson quasi-likelihood or imputation (Chen and Roth 2024) (`prompt.md:112`, `details.md:180`, `template.R:92`).
- Design-consistent variance check applies only to stratified or paired designs (`prompt.md:202`).
- Generalized Lee bounds under monotonicity failure (Semenova 2025) (`prompt.md:159`); confidence sequences exist (`prompt.md:82`).
- Attribution: the multi-arm rule is Freedman 2008 and Negi and Wooldridge; the Guo and Basse footnote concerns HC0 and HC3 (`details.md:112,52`).
- ri2 before 0.5.0 gives anti-conservative nulls with `y ~ z*x`; randomizr 2.0; Monte Carlo SE about 0.018 at 500 draws (`details.md:193,195`, `template.R:45`).

### rdd (2acca95, 2af88a0)
- `rdwinselect` takes `cutoff=` (`prompt.md:230`).
- `bws` is a 2 by 2 matrix: index rows `"h"` and `"b"`, and scale b with h in the sensitivity loop (`template.R:64,114,117`).
- `fuzzy = list(d, "ar")` (`template.R:97`).
- Kolesar and Rothe: a CI clustered on a discrete score undercovers (`prompt.md:117`, `template.R:51`, `canon.md:78`).
- RDHonest data-driven M; `rdmde()`; rdlocrand 3.0; rdrobust 4.1.1 `stdvars` change (`details.md:11,15,91`).
- Weak fuzzy first stage: Anderson-Rubin through rdrandinf or Noack and Rothe.

### iv (cfb10f9, a3c7501, 666cfcf)
- Template bugs: `ave(FUN = sample)` on single-shock strata; `feols(S[,k] ~ ...)`; ivmte scoping; archived cplexAPI; shift-share `sum_shares` (`template.R:276-373`).
- Monotonicity test compares the 95 percent CI with [0, 1] (`template.R:229`).
- Cunningham and Finlay 2013 (`prompt.md:371`); quotation and figure attributions (`prompt.md:51,80`).
- Keane and Neal figures; F = 10 worst-case size about 13.5 percent (`details.md:29`, `canon.md:52`, `prompt.md:121`); verify against the source table.
- LIML many-instrument consistency needs homoskedasticity; CLR with many instruments; Andrews and Armstrong conditions (`details.md:57-58`).
- VtF is Lee et al. 2023; average-monotonicity sufficiency and necessity (`canon.md:169,202`, `prompt.md:299,382`, `template.R:235`).
- One-sided noncompliance identifies the ATT (`prompt.md:85`), and further scope corrections (`prompt.md:92,280`, `details.md:276,326`).

### did (ea3018e, b655a26, f810b6e, ffeb8a7, 3e02a0b)
- csdid 2.0.0 defaults: universal base period and not-yet-treated controls (`details.md:24`).
- Variance-weighted ATT needs effects constant over time (`prompt.md:201`, `template.R:174`).
- Selection on baseline Y(0) and the martingale condition (`prompt.md:300`, `details.md:148`).
- Saturated DDD OLS is invalid with covariates or staggered timing: `triplediff::ddd` (`prompt.md:350`).
- Plain stacked regression identifies no ATT (Wing et al. 2024) (`details.md:268`).
- Citation and claim corrections (`prompt.md:69,220,246,257,336-338,358,383,536`, `details.md:23,240,260`, `canon.md:120`, `template.R:277`).
- A single treated cluster: CV1, CV3, and wild cluster bootstrap fail, so route to synthetic control or Fisher randomization inference (Conley and Taber).
- New routes: dCDH heterogeneous adoption (`did_had`), `did_multiplegt_stat`, several treatments; point `references/identification-decision-tree.md` dose-response routing at them.

### synthetic-control (b94b2ac, cbae15b)
- augsynth fails on a column named `unit`; SCtools masks `plot_placebos`; scinference needs `ci = TRUE` (`template.R:57,143,192`, `details.md:196`).
- Attribution and wording corrections (`prompt.md:46,48,97`, `details.md:39,99,135,188,193-194`).

### causal-design and shared rules (68457df, 2602d40)
- fixest keeps units without variation (`causal-design/prompt.md:146`).
- Clustered SEs are conservative only asymptotically in the number of clusters (`shared-rules.md:26,32`, `canon.md:140`).
- Romano and Wolf versus Holm claim is overstated (`shared-rules.md:82`).
- On/off treatment routes to plain FE only when all units switch together; otherwise dCDH (`prompt.md:68`).
- Exemplar venue corrections (`details.md:90-91`); matching-bias and trimming corrections (`prompt.md:172,186`, `selection-on-observables/details.md:12`).
- Package versions: WeightIt 2.1.0, MatchIt 4.8.1, estimatr 2.0.0, marginaleffects 1.0.0 (`details.md:161-165`).
- Oster delta (Masten and Poirier 2026): adapt with a recorded decision.
- Orphan bibliography entry `clarke2020romano` (`references.bib`).

Not to borrow: upstream Tier 3 file restructures, duplicated stop-point and
results-sentence blocks, voice edits, Python ports, and the removal of
unstructured-data content.

## Presentation and source tooling

- `slide-tooling/deck-check.mjs` and `stage-check.mjs`: size the headless window
  to the deck's Reveal canvas instead of 1050 by 700 (`presentation-tooling/`).
- `skills/slide-review/scripts/capture.mjs`: one headless Chrome run for the
  probe and per-slide PNGs at a fixed scale, replacing the shared browser and
  local server flow in `skills/slide-review/SKILL.md`.
- `stage-slide.lua` filter keys `auto-stage: false` and `back-returns: fixed`.
- `research-talk/references/narrative.md`: slide-as-prompt density rules,
  without the theme-specific arc.
- `reading-papers/scripts/paper.py`: cross-process per-host rate limiter, daily
  budget marker, Crossref DOI aliases, and open-access fallbacks, ported into
  `skills/research-sources/scripts/paper.py`. Exclude browser User-Agent and
  Referer spoofing.
- `literature-review`: verify each BibTeX entry by identifier or tag it
  `UNVERIFIED`; delegated searchers return text rather than report files.
- `bibliography-audit`: re-dispatch entries that returned no report, and
  compute the title-overlap comparison in code.
- `agents/tikz-reviewer.md`: compute every pixel number in code.
- Remove stale "pdftotext not installed" text and route PDF reading through
  `runtime-profile`.

Not to borrow: the new Editorial and Dark lab themes as replacements (taste),
their shrink-to-fit overflow classes (they reverse the local "cut or split"
rule unless the user decides otherwise), mandatory subagent shell use,
automatic commits, package installation authority, proxy-based publisher
access, connector renames, and README product tips.
