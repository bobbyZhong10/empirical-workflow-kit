---
name: causal-design
description: Triage a causal question to the identification strategy the data can support, then hand off to the owning method skill. Owns the selection-on-observables branch (overlap, doubly robust estimation, double ML, causal forests, policy learning, sensitivity analysis), plain panel fixed effects, and the inference rules shared across designs (clustering, multiplicity, interference routing). TRIGGER on "identification strategy", "which causal method", "research design", "endogeneity", "quasi-experiment", "natural experiment", "selection on observables", "unconfoundedness", "propensity score", "doubly robust", "double machine learning", "causal forest", "policy learning", "sensitivity analysis", "Oster bounds", "overlap", "panel fixed effects", "strict exogeneity", "surrogate index", "mediation", or "how do I estimate the effect of X on Y" with no design chosen yet. Once a design is named, its method skill owns it.
---

# Causal design triage

Adapted from `ericluo04/claude-academic-workflow` at commit `8958cc246e65cdf7c36604f397a1c1719b7e2c14`, with corrections synced at commit `7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c`; see `THIRD_PARTY_NOTICES.md`.

The router of the family, grounded in a read canon of four sources
(canon.md, current as of 2026-11-20): Imbens (2024) supplies the assumption axis
(what licenses identification), Li, Luo, and Pattabhiramaiah (2024, hereafter AMA) the
marketing data-shape axis (how many treated units, how many pre-periods, how rich the
covariates), Feder et al. (2022) the text-role axis (which role unstructured data plays
in the graph), and Abadie, Athey, Imbens, and Wooldridge (2023) the clustering rules the
family shares. The deliverable is a design
recommendation carrying four things: the assumption that licenses it, the estimand it
actually identifies WITH its subpopulation named, the handoff to the owning skill, and, for
the one branch no method skill owns (selection on observables), estimation code and a methods
paragraph. Marketing's framing throughout: randomization is the gold standard, and
quasi-experimental work substitutes statistical rigor for design rigor (AMA); a design that
fails its gate is a verdict, not an obstacle.

Refresh path: run literature-review on quasi-experimental methods in marketing since the canon date,
then propose additions to canon.md as flagged addenda.

Before interpreting results or drafting the methods paragraph, read
`../../references/research-writing.md`. Its organization, economic-meaning,
behavioral-inference, and contribution rules govern this pack's output; use the
relevant evidence-strategy row. Paragraph templates below are adaptable technical
scaffolds, not a required paper outline or a list to copy into the manuscript.

## The triage: four questions in order

1. Was assignment randomized, or as good as (lottery, randomized rollout)? Yes:
   field-experiment. Two cautions at this gate: naive sample means from adaptive/bandit
   experiments are biased (the arm that looked worse early is truncated; Imbens), and
   suspected interference changes the DESIGN, not just the analysis (routing below). One
   sub-route: profile experiments randomizing multiple attributes within alternatives
   (conjoint, fully randomized factorial vignettes) go to conjoint, which owns the
   per-component estimand family and its correction layers.
2. If observational: is unconfoundedness defensible with PRETREATMENT covariates only? The
   conditioning set may contain only non-descendants of treatment and outcome, normally
   justified by temporal precedence. Verbatim, because it is the highest-frequency error
   (Imbens 2024): "In practice, using variables causally affected by the treatment or
   outcome is the most common mistake in choosing variables to condition on in estimating
   average treatment effects using unconfoundedness approaches." The marketing case where
   yes is credible: the targeting rule is known and observable (a campaign targeted on
   demographics or behavior selects on observables by construction; AMA). Tiebreak: a
   known DETERMINISTIC rule (treatment jumps at a cutoff on an observed score) is the rdd
   case, question 3, not this branch; the observables branch needs probabilistic
   assignment, since a deterministic rule makes every propensity 0 or 1 and leaves no
   overlap to estimate on. Yes: the selection-on-observables branch below, owned by this
   skill. A panel with pre-periods and an adoption date goes to did first, and the
   selection-on-observables estimate is the second column of the bracketing pair (did's
   Covariates section, the bracketing result).
3. If unconfoundedness is not plausible, look for structure in assignment:
   - An incentive or cost shifter moves treatment with no direct path to the outcome: iv.
     It identifies the LATE for compliers only; the ATE needs substantially stronger
     assumptions, and the complier population is the focus because it is the only one
     identifiable (Imbens).
   - Cases are routed to decision-makers who differ in strictness (judges, patent examiners,
     assessors, loan officers, reviewers) and the routing is as good as random within a
     stratum: iv, which owns the leniency design. The decision-maker identity is the
     instrument, and the estimator is UJIVE. 2SLS on the judge dummies is biased toward OLS
     when the dummies are many relative to the sample (Kolesar 2013; iv owns the detail).
   - Treatment switches at a threshold on a running variable: rdd (fuzzy RD is IV at the
     cutoff).
   - Treatment switches on over time for some units with untreated comparisons: the panel
     branch below, routed by data shape between did and synthetic-control.
   - A binary treatment switches on and off within unit (promotions, a price cut on or off).
     Two-way fixed effects need cross-sectional variation in timing. If every unit switches
     on the same dates, `d_it = d_t`, the period effects absorb the treatment, and dropping
     them leaves a before-after comparison with no time control; treat that case as having no
     comparison group (the no-structure leaf below) and say so. With switch dates that differ
     across units, plain FE (the section below) applies only under a defended constant effect
     with no carryover. Staggered or on/off switching with heterogeneous effects: did, which
     owns the intertemporal dCDH estimator for non-absorbing treatments (section "Beyond the
     absorbing binary treatment"; de Chaisemartin and D'Haultfoeuille 2026,
     `dechaisemartin2026intertemporal`).
   - A continuous treatment intensity with no clean off state, no untreated comparisons, and
     no adoption date: plain panel fixed effects, the section below, when some units keep
     their dose between consecutive periods (stayers). With no stayers: did, which owns that
     case (same section; `dechaisemartin2024nostayers`).
   - No structure at all: bounds and sensitivity analysis (the ladder below), or advise
     against the causal claim. Estimate under the best defensible conditioning anyway and
     report how much calibrated confounding overturns it, or report Manski bounds alone;
     the sensitivity report, not the point estimate, is the deliverable.
   - Marketing's regression-based endogeneity corrections (control functions, Gaussian
     copulas; the third leaf of the AMA figure) sit outside this family's coverage: the iv
     skill's exclusion and relevance discipline is the nearest relative, and copula
     identification rests on distributional assumptions that need their own defense.
4. Does unstructured data (text, image, audio, video) appear anywhere in the graph, and in
   which role: confounder, outcome, treatment, or machine-coded measurement?
   The role warnings below apply, and the measurement it rests on is settled before the
   estimate, not after. Discovering an unknown concept, or measuring one from a model's
   internals, is a measurement problem with its own validity argument. Intervening on a
   model's internals to build stimuli or model-respondents is instrument practice, and the
   design around it still routes through the questions above.

## The panel branch: routing by data shape

The AMA heuristic: DiD/SC-family methods match on outcomes (pretreatment paths),
propensity-family methods match on covariates; pick the branch by which matching the data
supports. Within outcomes-matching, crossed with the Arkhangelsky-Imbens (2024) three-axis
taxonomy (data type, frame shape, assignment mechanism; did skill):

- Many treated units, parallel trends plausible (only its pretreatment shadow is testable;
  did owns the statement of which variant is imposed): did. Same-time adoption: TWFE is
  fine for the static ATT without covariates; dynamic effects take the event-study form and
  covariates take did's adjusted estimators. Staggered: Callaway-Sant'Anna, Sun-Abraham, or
  stacked regression (whose implicit weights carry a caveat in did; Wing, Freedman, and
  Hollingsworth 2024, `wing2024stacked`), and justify the clean controls (AMA).
- One or few treated aggregate units, long pre-period: synthetic-control (few treated
  CLUSTERS of micro units with plausible parallel trends stay in did on its few-clusters
  map). The AMA gate, both parts: plot treated vs fitted counterfactual and verify
  pretreatment fit, AND run a backdating exercise; "only using the methods that satisfy
  both best practices." Both parts are necessary, never sufficient: backdating assumes
  strict exogeneity and backfires under selection on recent shocks, and
  synthetic-control's fuller feasibility gate (pre-fit quality, T0 length, overfitting
  screens) controls the final verdict.
- The routing result between them: in a two-way model where assignment depends on both the
  permanent and the time-varying parts of past outcomes, DiD is inconsistent while SC is
  consistent and asymptotically normal once the pre-period is long (Arkhangelsky and
  Hirshberg 2023, `arkhangelsky2023large`, Section 1). The DiD-to-SC-to-SDID decision path lives
  in did and synthetic-control.
- Data-shape fan-out when neither default fits (estimator details in synthetic-control's
  extensions map): treated outcome outside the donor convex hull: augmented DiD (Li and
  Van den Bulte 2023); outcome in range but too few pre-periods for SC: forward DiD (Li
  2024); control units far fewer than pre-periods: HCW OLS (Hsiao, Ching, and Wan 2012);
  many treated units or short panels: generalized synthetic control / factor models (Xu
  2017) or matrix completion (Athey et al. 2021). The gsynth parametric bootstrap gives
  biased coverage when treated and control error variances differ (Li and Sonnier 2023).
  Use fect's nonparametric bootstrap or jackknife `vartype`, or hand-code the Li-Sonnier
  correction (synthetic-control's details.md); unit AND time reweighting wanted: synthetic DiD;
  the inference-procedure-by-data-shape rules live in synthetic-control.

## Plain panel fixed effects: no comparison group, no adoption date

The within estimator on Y_it = delta D_it + u_i + eps_it is licensed by strict exogeneity
conditional on the unit effect, E[eps_it | D_i1, ..., D_iT, u_i] = 0 for every t (Wooldridge
2010 for the unobserved-effects model and the assumption). It buys every time-invariant
confounder, observed or not, and lets D_it be arbitrarily correlated with u_i. It buys
nothing against a time-varying unobservable, feedback from past outcomes to current
treatment, or simultaneity. Feedback is what fires in marketing panels: last period's sales
set this period's promotion, last quarter's churn sets this quarter's retention spend. The
Mixtape's own 5% price premium on unprotected sex holds "under the assumption of strict
exogeneity", and the condom decision is settled inside the session alongside the price, so a
session-level shock moving both is the violation it rests on being absent. Reverse causality
and simultaneity defeat the estimator outright: Cornwell and Trumbull (1994) put crime on
police in North Carolina counties and the within estimate is 0.413 (0.027), the wrong sign
against Becker's (1968) prediction, because Y -> D was there all along. Exits: iv under
feedback or simultaneity, did when an adoption date and clean untreated or not-yet-treated
comparisons exist. The design needs within-unit variation in D, and, once period effects
enter, variation in timing across units; a unit-effects-only fit when every unit switches on
the same dates is a before-after comparison with no time control. It identifies no
time-invariant covariate's effect (the Mixtape's Table 8.3 shows the column of exact zeros
with (.) standard errors).

Do not add controls that are consequences of the treatment, which is what makes columns 3 and 4
of the Mixtape's Table 8.2 inadmissible here (details.md for the argument, the
constant-effects scope it assumes, and the estimators that stay out).

```r
library(fixest)                     # panel: one row per unit-period, unit = the panel id
## Within-variation check first: units with no variation in d contribute nothing to the
## within estimate of delta. fixest keeps them in the sample, the FE count, and the R2
## without a message, so count them here (singletons return NA).
nv <- tapply(panel$d, panel$unit, var, na.rm = TRUE)
c(no_within_variation = sum(is.na(nv) | nv == 0), units = length(nv))
## cluster = ~unit only when the design justifies it: panel units are the sampled clusters
## or treatment was assigned by unit (abadie2023clustering). Within-unit correlation of the
## errors alone is not a reason; drop the argument otherwise.
## Pooled OLS: y_it on d_it, u_i left in the composite error; clustered by unit.
pols   <- feols(y ~ d, data = panel, cluster = ~unit)
## Within: y_it on d_it with unit fixed effects; clustered by unit.
within <- feols(y ~ d | unit, data = panel, cluster = ~unit)
etable(pols, within)                # side by side: the gap is the unit effects at work, and
                                    # no time-invariant covariate enters the within column.
## Stata FE standard errors instead (argument-name and default traps in details.md):
# estimatr::lm_robust(y ~ d, data = panel, fixed_effects = ~unit, clusters = unit,
#                     se_type = "stata")
```

## Selection on observables (the branch this skill owns)

- Overlap before estimation, always: estimate the propensity score and look at its
  distribution by arm. Violations move the ESTIMAND, not just the estimator: trim with the
  variance-minimizing rule of Crump et al. (2009) (the 0.1/0.9 rule of thumb is its common
  approximation) and report the retained population. Trimming breaks double robustness: the
  trimmed estimator is consistent only if the outcome model is correct (Ma, Sant'Anna, Sasaki,
  and Ura, arXiv 2304.08974). When you do not trust the outcome model, switch to overlap weights
  e(x)(1-e(x)) (Li, Morgan, and Zaslavsky 2018), which target the population that could
  plausibly receive either treatment.
- Estimator default: doubly robust (AIPW, from Robins, Rotnitzky, and Zhao 1994,
  `robins1994estimation`; Bang and Robins 2005 named the double-robustness property). Imbens
  (2024, sec. 4.1.4) calls the estimators that combine a propensity-score estimate with an
  outcome-model estimate "the most attractive". AIPW is consistent if either the outcome
  model or the propensity model is consistent. ML nuisance estimates are allowed with
  cross-fitting when the product of the two nuisance error rates is o(n^-1/2); rates of
  n^-1/4 each suffice (Chernozhukov et al. 2018). grf's AIPW cross-fits internally through
  out-of-bag predictions; a hand-rolled AIPW needs explicit sample splitting. In practice:
  grf's causal forest with its built-in AIPW average effect, or double ML when you want
  explicit nuisance control. Plain regression or matching are acceptable in low dimensions,
  with two caveats. Fixed-number-of-matches matching is never fully efficient. With two or
  more continuous covariates, its bias does not vanish at the root-N rate, so it is not
  negligible against the standard error (Abadie and Imbens 2006, `abadie2006large`).
  Marketing has moved off propensity score matching for its sensitivity to parametric
  assumptions (AMA).
- Weight by the ESTIMATED propensity score even when the true one is known; the true score
  is inefficient (Hirano, Imbens, and Ridder 2003).
- Heterogeneity has two different goals: describing CATEs (causal forest, Wager and Athey
  2018, honest inference without prespecified subgroups) and deciding WHO to treat, which
  is policy learning (Athey and Wager 2021; policytree), where the complexity of the
  policy class is the key choice. Do not answer a targeting question with a CATE
  map.
- Sensitivity analysis is mandatory, because unconfoundedness is untestable. The graded
  ladder (details in details.md): Manski bounds (assumption-free, honest,
  usually uninformative); calibrated confounder models (Rosenbaum and Rubin 1983, Imbens
  2003, with Cinelli-Hazlett 2020 as the modern reporting standard; sensemakr implements it
  on a linear model); Rosenbaum sensitivity bounds (Rosenbaum 2002, ch. 4). The doubly
  robust estimate itself takes the omitted-variable bounds of Chernozhukov et al. (2026,
  "Long Story Short", `chernozhukov2026long`). Oster's (2019) delta is not a reporting
  standard here. Masten and Poirier (2026, `masten2026effect`) show that omitted variables
  can flip a coefficient's sign far more easily than drive it to zero, so a large delta can
  coexist with a much smaller sign-reversing value. The delta also assumes the omitted
  variables are uncorrelated with the included controls, which Diegert, Masten, and Poirier
  (2022, `diegert2022assessing`) drop. When a coauthor or referee asks for the delta, report
  it beside the Cinelli-Hazlett values and state these limits. An estimate that flips under
  mild confounding indicts the design, not the estimator.

## Rules shared across every design

- Estimand first, with the subpopulation named: complier, ATT, or overlap population.
- Cluster where treatment was assigned or the sample was drawn, and say which of the two.
- Multiplicity staged by cost: FDR to screen, resampling FWER to confirm, gatekeeping by stage.
- Interference in prospective designs routes to field-experiment by structure: clustered,
  network, or marketplace. Observational fixes live in did and synthetic-control.
  Observational interference outside a panel design (network spillovers in platform data,
  where nobody assigned treatment) has no route in this family.
- Surrogate index for long-run outcomes, valid only under three assumptions: unconfoundedness
  in the experiment, surrogacy (every causal path runs through the surrogates), and
  comparability of the experimental and observational samples.
- Text-role warnings at handoff (Feder). A machine-coded variable gets its correction first:
  PPI for a predicted outcome, DSL or Battaglia et al. 2025 for a predicted treatment or
  covariate.
- Mediation has no route here. Sequential ignorability is a regime no skill carries.

Full argument: shared-rules.md.

## Implementation

template.R is the runnable path for the branch this skill owns
(overlap diagnostics and trimming, grf AIPW, CATE and policy learning, sensemakr
sensitivity reporting), verified against package documentation. Package index with
versions, links, and traps in details.md. Every other branch's code lives in
the owning skill's template.

## Methods paragraph template

> Following the taxonomy in Imbens (2024), our setting is [randomized / observational with
> a defensible unconfoundedness argument / observational with assignment structure X /
> combined]. The assignment structure that identifies the effect is [structure], which
> points to [estimator], identifying [estimand] for [subpopulation]. [Observables branch:]
> We condition on [pretreatment covariates], none causally affected by treatment or
> outcome; overlap is [assessed how, trimmed how, moving the estimand to whom]; estimation
> is doubly robust [implementation]; and we report [Cinelli-Hazlett robustness values,
> computed on a linear proxy of the doubly robust specification / omitted-variable bounds on
> the doubly robust estimate (Chernozhukov et al. 2026)] against a confounder as strong as
> [benchmark covariate]. [Panel branch:]
> Given [T treated units, K pre-periods], we use [method] per the data-shape criteria in
> Li, Luo, and Pattabhiramaiah (2024). A limitation we accept: [the identifying assumption
> this design rests on], stated where the choice is made, with its price named.

Every claim traces to canon.md; keys live in references.bib.

## Handoffs

- field-experiment: anything randomized, prospective experimental design, interference
  analysis, power.
- conjoint: profile experiments with multiple randomized attributes (AMCEs, marginal
  means, measurement-error and multiple-testing corrections, HB partworths and WTP).
- did: many treated units with timing variation; parallel-trends machinery; it sends
  plain-FE cases with no comparison group back to the plain panel fixed effects section.
- synthetic-control: few treated units, long pre-periods; SDID; factor models and matrix
  completion; the augmented/forward DiD and HCW conditions stated above.
- rdd: thresholds on running variables; the design gate and falsification battery.
- iv: instruments, shift-share, formula instruments, leniency and examiner designs;
  weak-instrument inference.
- Any text, image, audio, or video role in the graph carries a measurement design of its own:
  a prediction-powered correction for a machine-coded outcome, DSL or Battaglia et al. 2025 for
  a machine-coded treatment or covariate, an internal-state adjustment where the confounder is
  latent, and the split-sample rule throughout.
- Unknown-concept discovery and model-internals measurement are instruments, and their
  validity is argued before they enter a design.
- Activation steering for stimuli and model-respondents (instrument choice, strength
  calibration, damage audits) is instrument practice; the surrounding design stays with the
  owning method skill.
- preregister: pre-analysis plans once the design is chosen (experiment-first skill;
  quasi-experimental and measurement PAPs adapt its structure).
