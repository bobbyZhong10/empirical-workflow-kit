# DiD canon

## Canon governance

- Verified through: 2026-11-20, using the source and version notes recorded below.
- Role: authority for DiD, event-study, and DDD design and inference.
- Settles: estimator choice under timing heterogeneity and the required assumption/diagnostic battery.
- Binds when: treatment timing and credible untreated or not-yet-treated comparisons identify effects.
- Implement: follow the estimator/package crosswalk and `template.R` after locking the estimand.
- Scope limits: failed parallel trends, anticipation, spillovers, or unsupported comparisons can stop the design.
- Named disagreements: defaults and conditions for departing from them are preserved below.
- Excluded: staggered-adoption TWFE as the main result without a defended homogeneity argument.

Current as of 2026-11-20, with the addenda of 2026-12-23. These sources are hand-picked; nothing
enters this file without explicit human approval. The date in each "Approved addenda" heading is
the approval date. BibTeX keys point into ../causal-design/references.bib. Refresh:
literature-review on the method since the date above, results proposed as flagged addenda.

## Roth, Sant'Anna, Bilinski, and Poe (2023)

Journal of Econometrics 235(2): 2218-2244. Key: `roth2023whats`.

- Role: synthesis and default workflow; the triage checklist.
- Settles: TWFE failure modes under staggered adoption (negative weights, forbidden comparisons,
  event-study contamination); the CS-vs-imputation baseline tradeoff; pre-trend tests are
  underpowered with quantified stakes (Roth 2022 numbers); conditional PT wants RA/IPW/DR, never
  bare controls; cluster where treatment is independently assigned; the few-clusters map keyed
  to homogeneity assumptions.
- Binds when: any staggered design; any pre-trends discussion; any few-clusters problem.
- Implement: the package table (did/csdid, did2s, didimputation, DIDmultiplegt, fixest::sunab,
  HonestDiD, pretrends, bacondecomp, TwoWayFEWeights, staggered).
- Quote: "The lack of a significant pre-trend does not necessarily imply the validity of the
  parallel trends assumption."

## Baker, Callaway, Cunningham, Goodman-Bacon, and Sant'Anna (2026)

Journal of Economic Literature 64(2): 498-557. Key: `baker2026did`.

- Role: the build-order guide; forward engineering from estimand to estimator; worked Medicaid
  application with public R and Stata replication code (AEA materials 25430, 25431).
- Settles: weights define the estimand (unit vs person average, +0.1 vs -2.6); the three formal
  staggered PT variants (Nev, NYT, all) and the estimator-to-assumption crosswalk; TWFE with
  covariates fails even in the 2x2 (Caetano-Callaway); DR default with 0.995 propensity
  trimming; balanced-event-time aggregation; repeated-cross-section composition rules
  (Sant'Anna-Xu); the DDD warning (Ortiz-Villavicencio-Sant'Anna); worked HonestDiD arithmetic.
- Binds when: setting up any DiD analysis; choosing the PT variant; covariates enter; the panel
  is unbalanced or a repeated cross-section.
- Implement: did::att_gt + aggte as the core stack; est_method="dr"; etwfe/jwdid for Wooldridge;
  the estimator-to-assumption crosswalk is the paper's core practical content.
- Quote: TWFE has "well-understood, potentially serious, and easily remedied problems, and we do
  not recommend using it"; researchers must "clearly state the specific parallel trends
  assumption they are actually imposing."

## Arkhangelsky and Imbens (2024)

The Econometrics Journal 27(3): C1-C61. Key: `arkhangelsky2024causal`.

- Role: the unifying survey and the boundary document with synthetic-control; the taxonomy the
  causal-design router uses.
- Settles: three-axis classification (data type, frame shape, assignment mechanism); DiD, SC,
  unconfoundedness, and matrix completion as one optimization problem under different
  restrictions; under selection on lagged outcomes with autocorrelated errors DiD is
  inconsistent while SC is consistent (the routing result, due to Arkhangelsky-Hirshberg and
  relayed by this survey); the TWFE-vs-lagged-outcome bracketing; negative-weight concerns
  "have perhaps been exaggerated" (the named dissent from the clean/forbidden framing);
  backdated placebo tests can backfire under selection on past shocks.
- Binds when: choosing between did and synthetic-control; block vs staggered assignment; deciding
  whether the additive model itself is the weak point.
- Implement: names no software; the standard mapping (did, fixest::sunab, DIDmultiplegt,
  didimputation, synthdid, gsynth, fect, MCPanel) is ours, from package docs.
- Quote: "we recommend against the current routine use of the standard TWFE estimator or related
  estimators," paired with the block-assignment exception.

## Abadie, Angrist, Frandsen, and Pischke (2025)

NBER WP 34550; chapter of Metrics Remastered, Princeton UP 2026. Key: `abadie2025harvesting`.

- Role: the counterweight; specification mechanics the guides skip; the pro-pretesting position.
- Settles: lead/lag arithmetic (q = T - min c(s), m = max c(s) - 1); the second-normalization
  requirement without never-treated units and the path-rotation demonstration; leverage failure
  of clustered SEs at long horizons, fixed by binning and sup-t bands; the pretesting
  cost-benefit rule (screening pays when |delta_s|/(2-theta) < delta at calibrated power);
  exposure-design estimands (average marginal effect, not E[tau_s]); "DD identification
  strategies are inherently transformation-dependent"; BJS-vs-TWFE agreement in the divorce data
  as the empirical bottom line.
- Binds when: writing any event-study specification; no never-treated units; long panels; deciding
  whether to pretest; exposure designs; the logs-vs-levels choice.
- Implement: Stata boottest (the only package it names); the sup-t four-step recipe is
  implementable from the covariance matrix directly (details.md).
- Quote: heterogeneity concerns "are unlikely to derail DD or event-study designs in practice";
  "Better to choose these reference points deliberately than to let regression software make
  hidden—and potentially misleading—choices for you." (the em dashes are the paper's own,
  verified against NBER WP 34550 p. 2; verbatim quotes keep source punctuation)

## MacKinnon, Nielsen, and Webb (2023)

Journal of Econometrics 232(2): 272-299. Key: `mackinnon2023cluster`.

- Role: execution companion to the Roth et al. few-clusters map; the routine cluster-inference
  battery, its diagnostics, and the failure signatures.
- Settles: there is no safe G ("In very favorable cases, inference based on CV1 and the t(G-1)
  distribution can be fairly reliable when G = 20, but in unfavorable ones it can be unreliable
  even when G = 200 or more"; score heterogeneity, cluster-size variation, and leverage decide);
  CV3, the cluster jackknife, is the most reliable CRVE and runs with t(G-1) as first line,
  cheap even for huge samples; cluster at the assignment level or coarser, largest-SE rule of
  thumb, and picking the level by test is pre-testing; cluster FEs do not remove intra-cluster
  dependence outside pure random effects; few treated clusters is a distinct failure ("the CV1
  standard error of this coefficient can easily be too small by a factor of five or more" at
  G1 = 1, and CV3 helps but still fails when G1 is very small) while WCR fails the other way
  (under-rejection, bimodal bootstrap distribution as the tell, ordinary WR bootstrap as the
  rescue); RI-t over RI-beta under cluster-size heterogeneity, with the Section 6.2 caveat that
  neither works well when treated clusters are systematically larger or smaller, and RI-t may
  need a much larger G than WCR; the five concern zones (G <= 12;
  G1 <= 6 or G - G1 <= 6; seriously unbalanced sizes; atypical treated clusters; leverage
  concentration); reporting G, cluster sizes, leverage, partial leverage, and effective
  clusters is part of the method.
- Binds when: any clustered inference on a CRVE; choosing the clustering level; any of the five
  concern zones fires; before reaching for the few-clusters map.
- Implement: Stata boottest, summclust, edfreg, randcmd (the paper's own stack); in R,
  fwildclusterboot 0.14.3 and summclust 0.7.0 (both archived from CRAN, r-universe builds),
  clubSandwich CR2/Satterthwaite, sandwich vcovBS jackknife (details.md package index and
  template.R section 10); no R package implements RI-t, hand-roll it.
- Scope limits: on IV, Section 5 says only that IV coefficients are biased in finite samples
  and recommends the equal-tail bootstrap P value; the guide does not develop clustered-IV
  inference further and does not declare it out of scope; two-way clustering theory still
  developing; model-based inference only, with the design-based AAIW branch set aside;
  Donald-Lang is the one map row the guide does not discuss.
- Quote: "it is therefore absolutely essential to report the number of clusters, G, whenever
  inference is based on a CRVE. This is even more important than reporting N."

## Winkler, Hotz-Behofsits, Wlömert, Papies, and Liaukonytė (2026)

Quantitative Marketing and Economics 24: article 10. Key: `winkler2026tiktok`.

- Role: the functional-form and estimand companion, marketing-native. An applied paper (UMG's
  TikTok withdrawal, 53,753 matched song pairs, Spotify streams) whose Section 6 practitioner's
  companion (pp. 25-27) is the guide. Fenced scope: two-group single-timing designs. It says
  nothing about staggered adoption, HonestDiD, few clusters, anticipation, or repeated cross
  sections, and must not be cited for them.
- Settles: three estimands (typical-unit % = ΔΔE[log Y], population-total % = ΔΔ log E[Y],
  level = ΔΔE[Y]) that differ in sign on the same clean design (log OLS +0.0063, PPML -0.0310,
  weighted log OLS -0.0286); estimand from the question, then estimator; PPML as the default
  for population-total % under heavy tails, consistent for any nonnegative Y with
  equidispersion an efficiency condition only; implicit weighting as a separate estimand
  choice (Solon-Haider-Wooldridge); the second log-OLS failure (treatment-induced Var(log Y)
  shift, the cumulant expansion in fn. 18, the Ciani-Fisher squared-residual diagnostic, a
  calibrated simulation with a spurious positive under a true null); levels TWFE sign-unstable
  under proportional growth with baseline gaps; matching on baseline as a special case, not a
  general fix; the SDID caveat; concentration diagnostics (Lorenz, Gini, top-decile share)
  before anything; PT stated on a named scale; interference can belong to the estimand under
  share-based payouts.
- Binds when: the outcome is revenue, streams, sales, views, engagement, or anything
  heavy-tailed; a log outcome is proposed; levels and logs disagree; a referee asks for
  "functional-form robustness".
- Implement: ppmlhdfe (the only package it names) and the authors' DiDestimands.app; in R
  fixest::fepois and etwfe(family = "poisson") are ours, from package docs.
- Quote: "these choices are not interchangeable robustness checks: they target different
  estimands and impose different counterfactual trend restrictions" (p. 11); "PT in levels and
  PT in logs are different assumptions — the data cannot tell you which holds" (p. 27; the em
  dash is the paper's own).

## Wooldridge (2026)

AEA Papers and Proceedings 116: 75-80. Key: `wooldridge2026nonlinear`.

- Role: the nonlinear recipe for repeated cross sections, extending Wooldridge (2023,
  `wooldridge2023simple`) from panels; the repeated-cross-section case of the estimator etwfe
  and jwdid implement (both predate the paper and coincide with it once unit FEs are dropped).
- Settles: PT on the index G^{-1}(E[Y_t(∞) | D, X_t]) (log odds under logit, log mean under
  the exponential mean) with the explicit statement that CS, BJS, and DNWZ state PT in levels,
  and that index PT holds in levels only under no selection (β_g = η_g = 0) or a stationarity
  restriction; one pooled QMLE in the LEF with the canonical link on all observations, cohort
  dummies in place of unit FEs, covariates centered within cohort-period cells and interacted
  with cohort, time, and treatment; robustness to distributional misspecification (only the
  conditional mean must be right); pooled QMLE equals imputation under canonical links and
  avoids the two-step SE problem; ATT(g,t) as APEs of the binary treatment dummy, aggregated
  by exposure time with N_gt weights; the PT-diagnostic event study on the index scale, not
  the mean; lags-only and leads-and-lags both reported, unrankable on bias or efficiency;
  cohort-specific trends as a contamination-free pretest when covariates enter flexibly, at a
  precision cost; collapse thin cohort cells to exposure-time or constant effects so the
  inference can be trusted; cluster at the assignment level (AAIW) even under independent
  sampling, and at the sampling cluster under cluster sampling; a never-treated group is
  assumed, relaxable per Wooldridge (2023).
- Binds when: the outcome is binary, fractional, or a count; units are seen once (surveys,
  trackers, transactions); staggered adoption in a repeated cross section; a linear
  probability DiD is on the table (he compares logit against a DNWZ-style LPM).
- Implement: Stata APE facilities (the only software named; the Secure Communities application
  with 682 PUMAs is available from the author with Stata code). etwfe 0.6.2 (ivar = NULL,
  family = "poisson"/"logit", emfx) and jwdid 2.0 (no ivar, method(poisson|logit)) are ours,
  from package docs and source, verified 2026-08-26.
- Quote: "Assumption CPT imposes the parallel trends assumption on G^{-1}(E[Y_t(∞) | D, X_t]).
  In general, CPT does not hold for E[Y_t(∞) | D, X_t]" (p. 76).

## Ghanem, Sant'Anna, and Wüthrich

"Selection and Parallel Trends". Key: `ghanem2022selection` (still a preprint, SSRN 4215029 and
arXiv 2203.09001; the Mixtape cites a 2024 version). Companion: "When Should Pre-trends Be
Parallel?", AEA Papers and Proceedings 116: 64-69 (2026), key `ghanem2026when`.

- Role: the assignment-mechanism half of parallel trends, and the source for SKILL.md's "Why
  these units were treated". Read alongside Marx, Tamer, and Tang (2024) on forward-looking
  choice.
- Settles: which selection mechanisms are compatible with PT (common constant trend, selection
  on baseline Y(0) under the martingale condition of Corollary 3.3, selection on fixed effects,
  selection on observables, imperfect foresight) and which is not (selection on realized gains,
  Heckman-Urzua-Vytlacil essential heterogeneity, after Roy 1951). Selection on baseline Y(0)
  breaks pre-trends mechanically, because the baseline is both the selection point and the
  omitted category. It leaves PT intact only under the martingale condition (a unit-root
  restriction on the shocks). When Y(0) mean-reverts, PT fails (the Ashenfelter dip).
- Binds when: reading a pre-trend picture; deciding whether a baseline dip is a problem; setting
  the HonestDiD relative-magnitudes anchor.
- Implement: names no software. The mechanism table and the HonestDiD interaction are in
  details.md, the latter labeled as the skill's own judgment.

## Roth (2026), event-study interpretation

The Japanese Economic Review 77(2): 275-288, "Interpreting event-studies from recent
difference-in-differences methods". Key: `roth2026interpreting`. The Mixtape cites the 2024
working paper; this is the published version.

- Role: what an event-study coefficient means once the estimator is not OLS.
- Settles: short gaps versus long differences (a rolling baseline estimates a different quantity
  from a universal one, and OLS can only produce the latter); the BJS kink at t = -1, which
  comes from fitting the counterfactual on the whole pre-period, so imputation pre-period
  coefficients are a valid pre-trend test only if PT holds in every period and are not
  comparable to CS or TWFE coefficients.
- Binds when: choosing `base_period`; reading someone else's CS or dCDH event study; deciding
  whether to overlay estimators on one plot.
- Implement: `base_period = "universal"` in R's did. Stata's csdid 2.0.0 defaults to the
  universal base period; on csdid 1.8x pass `long2`. The csdid2 default is unverified.

## Named disagreements the skill carries

- TWFE in practice: Baker et al. and Arkhangelsky-Imbens against routine use; AAFP find it
  adequate with a BJS check. Hull (2026) finds few reversals in economics; Proserpio (2026) finds
  more in business journals. Default: robust headline, TWFE alongside.
- Pretesting: Roth (2022) caution vs AAFP pro-pretest cost-benefit. Default: sup-t pretest plus
  power report, never a substitute for HonestDiD.
- What follows from robust-estimator agreement: AAFP keep TWFE as workhorse; A-I move to
  factor/SC/SDID because the additive model is the weak point. Presented as live.
- Which question the headline estimator answers: Baker et al. and Roth et al. fix the
  staggered-timing bias; Winkler et al. show four estimators disagree in sign in a single-date
  two-group design where staggered timing does not arise, because functional form and weights
  pick the estimand, and Callaway-Sant'Anna appears only as a matching-robustness row.
  Resolution here: orthogonal questions, both
  answered. Name the estimand and scale first (Winkler et al.), then the PT variant and the
  heterogeneity-robust estimator on that scale (Baker et al.); etwfe with a nonlinear family,
  or PPML with cohort-by-period treatment dummies, does both at once. Wooldridge (2026) adds
  that index PT in general fails in levels (two exceptions: no selection, or stationarity), so
  the linear-versus-nonlinear comparison he recommends running is a comparison of assumptions.

## Published errata checked 2026-12-23

Both are dated December 16, 2026, and were read on the author's site.

- `callaway2021multiple`: the second term of the influence function in equation (4.4), page 214,
  omits an expectation. Identification, aggregation, and point estimates are unchanged, and the
  default panel implementation in did already uses the correct form. Fix any hand-written copy of
  (4.4).
- `santanna2026compositional`: Assumption 6.1(iv) gains a uniform lower bound on the estimated
  propensity scores. Estimators and results are unchanged.

## Excluded

- de Chaisemartin and D'Haultfoeuille, "Credible Answers to Hard Questions" (SSRN 4487202,
  384pp): dropped from canon by user decision 2026-07-28. Their coverage here rests on their
  published papers as relayed by the surveys, plus the public companion ecosystem:
  github.com/Credible-Answers (did_multiplegt_dyn and relatives), SSC cc_xd_didtextbook,
  anzonyquispe.github.io/did_book solutions in Stata, R, and Python.

## Approved addenda (2026-11-20)

Approved for the canon on 2026-11-20. Each entry supports the rules in prompt.md or
details.md that cite it. The Read line states whether the full text was read in this kit.

### Bellégo, Benatia, and Dortet-Bernadet (2025)

Journal of Econometrics 248: 105783. Key: `bellego2025chained`.

- Role: attrition route for unbalanced panels.
- Settles: the chained DiD chains short-run effects across adjacent-period overlaps, so no
  observation is discarded to balance the panel.
- Binds when: attrition or entry leaves an unbalanced panel and the dropout mechanism has been
  reasoned through.
- Scope limits: does not repair dropout caused by the outcome; R package cdid (CRAN 1.4.0.0,
  checked 2026-12-23).
- Read: full text not read in this kit; the entry rests on the summary cited in details.md,
  section "Repeated cross-sections and unbalanced panels".

### Conley and Taber (2011)

Review of Economics and Statistics 93: 113-125. Key: `conley2011inference`.

- Role: few-treated inference for DiD.
- Settles: with many control clusters and few treated ones, inference can draw on the
  distribution of control-cluster residuals.
- Binds when: two or more treated aggregate units or clusters with passing pretrends stay in
  did.
- Scope limits: assumes treated clusters share the controls' error distribution, which fails
  under heterogeneous effects or unequal cluster sizes (details.md few-clusters map).
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md and
  the details.md few-clusters map.

### Daw and Hatfield (2018)

Health Services Research 53: 4138-4156. Key: `daw2018matching`.

- Role: caveat on matching on lagged outcomes.
- Settles: matching on pre-treatment outcomes can create mean-reversion bias when groups differ
  in levels but trend in parallel.
- Binds when: a DiD conditions or matches on lagged outcomes.
- Scope limits: a bias warning, not an estimator; the choice between parallel trends and
  unconfoundedness stays a design argument.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

### de Chaisemartin, D'Haultfoeuille, and Pasqui (2025)

SSRN Working Paper 4011782. Key: `dechaisemartin2022stayers`.

- Role: static dCDH estimators with stayers.
- Settles: the AOSS, WAOSS, and IV-WAOSS estimators for a binary, discrete, or continuous
  treatment when some units keep their treatment between consecutive periods.
- Binds when: a treatment changes for some units while others stay, and past treatments
  plausibly do not affect the current outcome.
- Scope limits: assumes no dynamic effects and has no lag argument; R DIDmultiplegtSTAT 1.0.0 is
  on GitHub only.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md and
  details.md, and on the DIDmultiplegtSTAT 1.0.0 help, read and run on simulated data on
  2026-11-20.

### de Chaisemartin and D'Haultfoeuille (2023)

Journal of Econometrics 236: 105480. Key: `dechaisemartin2023several`.

- Role: TWFE and DiD with several treatments.
- Settles: a TWFE coefficient on one treatment can be contaminated by the others;
  TwoWayFEWeights and did_multiplegt_stat take `other_treatments`.
- Binds when: two or more treatments vary in the same panel, simultaneously or in sequence.
- Scope limits: sequential treatments run did_multiplegt_dyn on units already given the first
  treatment, with its adoption date in `trends_nonparam`.
- Read: full text not read in this kit; the entry rests on the summary cited in details.md.

### de Chaisemartin, D'Haultfoeuille, and Vazquez-Bare (2024)

AEA Papers and Proceedings 114: 610-613. Key: `dechaisemartin2024nostayers`.

- Role: the did pack's route for a continuous treatment with no stayers.
- Settles: DiD estimators for a continuous treatment when no unit keeps its treatment between
  consecutive periods.
- Binds when: a continuous intensity changes for every unit; the fixed-effects pack and the
  decision tree route this case here.
- Scope limits: a heterogeneous adoption design (one start date for every treated unit) goes to
  `dechaisemartin2026nountreated` instead.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md and
  details.md.

### de Chaisemartin, Ciccia, D'Haultfoeuille, and Knau (2026)

arXiv 2405.04465. Key: `dechaisemartin2026nountreated`.

- Role: heterogeneous adoption designs without untreated units (did_had).
- Settles: with quasi-untreated units whose dose is close to zero, the estimator identifies the
  effect and tests for their presence; with untreated or quasi-untreated units and under
  parallel trends, OLS of the outcome change on the dose is unbiased for the WAS if and only if
  the conditional mean is linear (the `yatchew` test).
- Binds when: every unit is untreated in the first period, all treated units start on one date,
  doses differ, and no unit stays untreated.
- Scope limits: with never-treated units the did pack uses 2SLS on a positive-dose indicator
  instead; with no quasi-untreated units the design falls under refusal item 2; the
  least-treated comparison needs homogeneous effects across doses, which is not a default here.
  R DIDHAD 2.0.0.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md and
  details.md, and on the DIDHAD 2.0.0 help, read and run on simulated data on 2026-11-20.

### Ding and Li (2019)

Political Analysis 27: 605-615. Key: `ding2019bracketing`.

- Role: bracketing between DiD and lagged-outcome adjustment.
- Settles: a nonparametric proof that the two estimates bracket the truth, extended to inverse
  probability weighting.
- Binds when: parallel-trends and lagged-outcome estimates disagree.
- Scope limits: the bracket's direction depends on the pre-treatment level difference; it does
  not choose between the selection stories.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

### Dube, Girardi, Jordà, and Taylor (2025)

Journal of Applied Econometrics 40(7): 741-758. Key: `dube2025local`.

- Role: local projections DiD (lpdid).
- Settles: the reweighted LP-DiD equals the Callaway-Sant'Anna not-yet-treated estimator; the
  baseline variance-weighted LP-DiD equals the Cengiz et al. stacked regression.
- Binds when: an LP-DiD is run or reported.
- Scope limits: state which version was run.
- Read: full text not read in this kit; the entry rests on the summary cited in details.md.

### MacKinnon and Webb (2020)

Journal of Econometrics 218: 435-450. Key: `mackinnon2020randomization`.

- Role: randomization inference with few treated clusters.
- Settles: when treated clusters are systematically larger or smaller than controls, neither
  RI-beta nor RI-t performs well, and RI-t usually does better.
- Binds when: randomization inference with few treated clusters of unequal size.
- Scope limits: RI-t may need a much larger G than the WCR bootstrap (MNW 2023, Section 6.2).
- Read: full text not read in this kit; the entry rests on the summary cited in the details.md
  few-clusters map.

### Ortiz-Villavicencio and Sant'Anna (2025)

arXiv 2505.09942. Key: `ortizvillavicencio2025better`.

- Role: triple differences with covariates or staggered adoption.
- Settles: once covariates or staggered timing enter, DDD is not the difference of two DiDs and
  the saturated OLS is invalid; pooling not-yet-treated units adds bias.
- Binds when: a DDD has covariates or staggered adoption.
- Scope limits: a preprint; the doubly robust route is `triplediff::ddd()` and `agg_ddd()`
  (triplediff 0.2.4).
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md,
  relayed by Baker et al. 2026, and on the triplediff 0.2.4 help, run on simulated data on
  2026-11-20.

### Pustejovsky and Tipton (2018)

Journal of Business & Economic Statistics 36: 672-683. Key: `pustejovsky2018small`.

- Role: small-sample cluster-robust testing.
- Settles: a clustered joint F over many restrictions over-rejects, and the over-rejection grows
  with the number of restrictions.
- Binds when: pre-trend leads are tested jointly with a clustered variance.
- Scope limits: cited through AAFP 2025; the skill reports individual t tests with sup-t bands
  instead.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

### Wing, Freedman, and Hollingsworth (2024)

NBER Working Paper 32054. Key: `wing2024stacked`.

- Role: stacked-regression caveat.
- Settles: the basic stacked regression identifies no average causal effect because its implicit
  weights mix sub-experiments by sample size and treatment share; corrective sample weights
  restore an ATT.
- Binds when: a stacked (clean-controls) regression is proposed or reported.
- Scope limits: prefer Callaway-Sant'Anna or Sun-Abraham, or run the stack with the weights
  applied and reported.
- Read: full text not read in this kit; the entry rests on the summary cited in details.md.

### Ghanem, Sant'Anna, and Wüthrich (2026)

AEA Papers and Proceedings 116: 64-69. Key: `ghanem2026when`.

- Role: companion note to the canon's Ghanem, Sant'Anna, and Wüthrich entry.
- Settles: necessary and sufficient conditions for pre-treatment and post-treatment trends to be
  parallel, so reading a pretest needs an argument about selection into treatment.
- Binds when: a pre-trend test is interpreted.
- Scope limits: the martingale condition is Corollary 3.3 of `ghanem2022selection`, not of this
  note.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

### Gourieroux, Monfort, and Trognon (1984)

Econometrica 52: 681-700. Key: `gourieroux1984pseudo`.

- Role: consistency source for PPML.
- Settles: Poisson pseudo-maximum likelihood is consistent for any nonnegative outcome, count or
  continuous, under a correct conditional mean.
- Binds when: PPML is the estimator for a heavy-tailed nonnegative outcome.
- Scope limits: equidispersion matters only for efficiency (Santos Silva-Tenreyro 2006), so pair
  it with cluster-robust standard errors; cited in place of Wooldridge 1997, which did not
  resolve on Crossref.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

## Approved addenda (2026-12-23)

Approved for the canon on 2026-12-23. All five are preprints: check for a journal version before
citing. "Main text read" means every section before the references; proofs were not checked.

### Wang, Sant'Anna, Chernozhukov, and Cinelli (2026)

"Omitted Variable Bias in Difference-in-Differences Designs", arXiv 2609.19386v1 (2026-09-16).
Key: `wang2026omitted`.

- Role: sensitivity to an omitted confounder, including designs with no pre-period.
- Settles: the ATT bias is minus the product of alignment, trend strength, selection strength, and an
  estimable scale, all defined among untreated units (Theorem 1). Selection strength has no upper
  bound and must be restricted by argument; the other two are at most one.
- Reports: robustness value and extreme robustness value (Section 5.3), with bounds benchmarked
  against observed covariates or pre-trends (Section 4).
- Named disagreement: the authors see pre-trend extrapolation as one benchmark among several. This
  pack keeps HonestDiD as the default where pre-periods exist.
- Scope limits: two groups and two periods. Staggered timing and continuous treatments are left to
  future work (Section 7). Benchmarks assume that observed covariates are a fair yardstick.
- Read: main text and Appendix F.3 read 2026-12-23. The bias identity was reproduced numerically
  with a known confounder.

### Caetano, Callaway, Payne, and Sant'Anna (2026)

"Difference-in-Differences with 'Bad Controls'", arXiv 2608.03881v2 (2026-09-02). Key:
`caetano2026bad`.

- Role: conditional parallel trends when a covariate responds to treatment.
- Settles: including the observed covariate and dropping it are both biased when it is a true bad
  control (Section 3). Its pre-treatment value suffices under unconfoundedness of its untreated
  path given that value, or if later values are redundant for the trend (Theorem 1, Proposition 1).
  With a further observed confounder W, a nested estimand identifies the ATT (Theorem 2).
- Implement: `did::att_gt` with the pre-treatment value, or badcontrols 1.1.0.
- Scope limits: needs panel data; the staggered version assumes that the untreated covariate depends
  on its past only through the last period. If no assumption on the covariate is credible, the ATT
  is not identified. The application changes the estimate by up to about 40 percent, not its sign.
- Read: main text read 2026-12-23. Checked on 60 simulated samples with a true effect of 1 and a
  confounder W: `didbc` averaged 1.00, the pre-treatment value alone 1.22, dropping the covariate
  1.55 to 1.80, and TWFE with the observed covariate 2.76.

### Liu and Vazquez-Bare (2026)

"Post-Matching Two-Way Fixed Effects Estimation", arXiv 2602.13453v2 (2026-12-10). Key:
`liu2026postmatching`.

- Role: matching combined with DiD or TWFE.
- Settles: one TWFE regression on the matched sample has a bias that does not vanish under staggered
  timing, even with a constant effect (Theorem 1). Cohort-by-period matched contrasts are consistent
  (Theorem 2). Cluster-robust errors that ignore matching are generally inconsistent in either
  direction (Proposition 3), and inexact matches can add bias that matters for inference.
- Scope limits: time-invariant covariates measured before any treatment, nearest-neighbor matching
  with replacement, and never-treated comparisons; other matching types in Section 7. No software
  package was found.
- Read: main text read 2026-12-23. The design of Section 5.1 was reproduced: true effect 5, pooled
  mean 5.71 (the paper reports a bias of 0.70), cohort-by-cohort mean 5.07.

### Hull (2026)

"How Different are Different Differences-in-Differences? A Large-Scale Meta-Analysis", arXiv
2610.39995v2 (2026-11-03). Key: `hull2026different`.

- Role: evidence on how often TWFE and robust estimates differ in economics.
- Reports: 1,430 specifications from 116 papers in ten journals; correlations 0.89 and 0.93; sign
  changes in 14.9 percent (DiD averaging) and 12.0 percent (imputation); 3.9 and 2.8 percent with a
  significant difference. More always-treated units go with more reversals for DiD averaging, and
  more never-treated units with fewer for imputation (Section 4.2).
- Scope limits: simple specifications without time-varying controls, replicated with AI agents.
  Differences also reflect failures of parallel trends. The author takes no position on whether the
  rates are low enough to dismiss the concern (Section 5).
- Read: main text and exhibits read 2026-12-23.

### Proserpio (2026)

"Do Modern Difference-in-Differences Estimators Change Published Findings in Business Research?",
arXiv 2611.11003v2 (2026-11-10). Key: `proserpio2026modern`.

- Role: the same evidence for Management Science and Marketing Science.
- Reports: 355 specifications from 40 papers; correlations 0.61 and 0.70; sign changes in 25.1 and
  18.0 percent, and 10.2 and 7.2 percent with a significant difference. In balanced panels and
  repeated cross-sections the correlations are 0.92 and 0.99. Software defaults for unbalanced
  panels give different answers on the same data (Section 3).
- Scope limits: the main comparisons rest on 28 and 29 papers, and dropping one moves the
  correlations (Appendix C). Information Systems Research and other journals without public archives
  contribute no estimates. Its economics benchmarks come from the first version of Hull (2026).
- Read: main text read 2026-12-23.

## Primary papers cited through the surveys

Cite the survey for the synthesis; cite the primary paper for a specific theorem. All entries
below are resolver-verified in causal.bib (2026-07-28); the ones marked preprint there get
re-checked with bibliography-audit at manuscript time. Keys: `goodmanbacon2021timing` (decomposition);
`callaway2021multiple` (ATT(g,t)); `sun2021dynamic` (contamination, interaction-weighted);
`dechaisemartin2020twoway` (negative weights); `dechaisemartin2026intertemporal` (intertemporal;
published ReStat 108(4) on 2026-07-17, superseding NBER w29873); `borusyak2024revisiting`
(imputation, efficiency); `wooldridge2025mundlak` (ETWFE, supersedes the 2021 SSRN WP);
`santanna2020doubly` (doubly robust); `rambachan2023credible` (honest inference);
`roth2022pretest` (pretest power); `ghanem2022selection` (selection mechanisms; preprint;
promoted to its own entry above 2026-08-26);
`caetano2024covariates` (covariate TWFE; preprint; the four-author time-varying-covariates paper
is separate); `harmon2022efficient` (pre-period averaging precision; unpublished WP, R&R
ReStat); `chen2025efficient` (efficient combination; preprint); `roth2023functional`
(functional form); `chen2024logs` (zeros and logs); `abadie2023clustering` (clustering);
`gardner2022twostage` (two-stage; preprint, revised co-authored version circulates).

Added 2026-08-26 from the Mixtape gap analysis (chapters 8, 9, 10), each Crossref-verified on
that date: `marx2024parallel` (forward-looking choice and PT, JPE: Micro 2(1)); `olden2022triple`
(the triple-difference parallel-bias assumption, Econometrics Journal 25(3));
`santanna2026compositional` (compositional changes; published Journal of Econometrics 253,
article 106147, superseding the 2023 working paper the Mixtape cites); `kahnlang2019promise`
(explain the level difference before differencing it away; JBES 38(3), online 2019, print issue
2020); `callaway2026continuous` (continuous treatment, American Economic Review 116(12): 4437-4483;
supersedes NBER WP 32117 and the key `callaway2024continuous`; R package contdid; main text
read in part on 2026-12-23, Sections II to V, proofs and supplement not read); `hong2013napster` (compositional change in repeated cross-sections, the Napster
exemplar; JAE 28(2)). All six are cited in prose in SKILL.md or details.md and previously had
no key.

Added 2026-08-26 through the two new canon entries, resolver-verified against Crossref on that
date: `wooldridge2023simple` (nonlinear DiD with panel data, Econometrics Journal 26(3));
`deb2024flexible` (DNWZ, the FLEX linear estimator for repeated cross sections; NBER WP 33026,
revised April 2026, preprint, cited by Wooldridge as Deb et al. 2025); `santossilva2006log`
(PPML consistency, the log of gravity); `solon2015weighting` (what are we weighting for);
`correia2020ppmlhdfe` (ppmlhdfe); `ciani2019multiplicative` (multiplicative DiD and the
variance-shift diagnostic, J. Econometric Methods 8(1)). Wooldridge 1997, the QMLE consistency
source the companion cites, did not resolve on Crossref (checked 2026-10-09); prompt.md
cites the primary result instead, Gourieroux, Monfort, and Trognon 1984
(`gourieroux1984pseudo`).

## Exemplar rows

The recognition table's canonical cases. New keys were Crossref-verified and merged into causal.bib 2026-08-26. One
line each, with the design shape the case is the precedent for.

- Miller, Johnson, and Wherry 2021 (`miller2021medicaid`), the never-treated comparison with the
  full evidence battery, and the model of a complete DiD paper: bite three ways, event studies, a
  same-outcome-alternative-group falsification, and a mechanism.
- Braghieri, Levy, and Makarin 2022 (`braghieri2022social`), the staggered rollout across
  institutions with adoption dates rebuilt from an archive, TheFacebook by way of the Wayback
  Machine.
- Baker, Callaway, Cunningham, Goodman-Bacon, and Sant'Anna 2026 (`baker2026did`), forward
  engineering from estimand to estimator, with the Medicaid application as the working template.
  Key already resolves in causal.bib, and the paper has its own canon section above.
- Winkler, Hotz-Behofsits, Wlomert, Papies, and Liaukonyte 2026 (`winkler2026tiktok`), estimand
  first on a heavy-tailed outcome, the UMG-TikTok withdrawal. Key already resolves in causal.bib,
  and the paper has its own canon section above.
- Hong 2013 (`hong2013napster`), compositional change in repeated cross-sections, Napster and
  music spending in the Consumer Expenditure Survey. Key merged into causal.bib with the Mixtape
  gap-analysis batch.
- Gruber 1994 (`gruber1994incidence`), triple differences, and the origin of the design, with the
  ineligible group sitting inside the same treated states.
- Card and Krueger 1994 (`card1994minimum`), the idea rather than the inference: the DiD
  exemplar and the bite figure, but G = 2 with one treated cluster, so not an inference template.
