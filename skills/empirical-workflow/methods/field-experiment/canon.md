# Field-experiment canon

## Canon governance

- Verified through: 2026-11-20, using the source and version notes recorded below.
- Role: authority for randomized field designs, covariate adjustment, attrition, and interference.
- Settles: design-based estimands, valid adjustment, assignment-consistent inference, and spillover routing.
- Binds when: treatment is randomized in a field, cluster, network, or marketplace setting.
- Implement: encode the randomization and estimand in `template.R` before outcome analysis.
- Scope limits: noncompliance, attrition, interference, and adaptive assignment require their own estimands.
- Named disagreements: model-assisted precision choices cannot override the randomization design.
- Excluded: post-randomization controls, outcome-driven subgrouping, and naive analysis of adaptive samples.

Current as of 2026-11-20. Athey-Imbens and Freedman are hand-picked; Lin, Guo-Basse, and Lee are
human-approved addenda (2026-07-28) filling the covariate-adjustment and attrition gaps. Entries
under "Approved addenda (2026-11-20)" were approved for the canon on 2026-11-20. BibTeX keys
point into ../causal-design/references.bib. Refresh: literature-review on the method since the
date above, results proposed as flagged addenda.

## Athey and Imbens (2017)

Handbook of Economic Field Experiments. Key: `athey2017econometrics`. Read: arXiv 1607.00698
(the published chapter is paywalled; contents match).

- Role: the spine; randomization-based inference put ahead of the regression paradigm, and
  the design and analysis rules that follow.
- Settles: Fisher exact tests and Neyman conservative variance as the default pair; the
  Neyman variance drops an unidentifiable term, so CIs are conservative; HC2 equals the
  Neyman estimator for binary treatment, EHW is anti-conservative with rare arms
  (Behrens-Fisher dof fix); stratify ex ante (weakly dominates complete randomization even
  small-sample), strata to 2+2, do not pair (their position, contested by the later
  matched-pair theory in dispute 1 below, so do not carry it as settled),
  re-randomization needs a pre-specified
  acceptance rule; clustered designs have two estimands and cluster-level analysis is
  primary; ITT plus LATE and never as-treated or per-protocol; honest sample splitting for
  data-driven heterogeneity (coverage survives, MSE pays); QTEs are marginal-quantile
  differences and the bootstrap fails at mass points; interference handled by cluster
  randomization, saturation designs, or network-exact tests with focal/buffer units.
- Binds when: designing any experiment; every analysis choice; the noncompliance and
  interference blocks.
- Implement: names no software; the randomizr/estimatr/ri2/grf mapping is ours, in
  details.md.
- Quote: Freedman's "Experiments should be analyzed as experiments, not as observational
  studies," quoted in the chapter's introduction (attribute to Freedman 2006, not the
  chapter).

## Freedman (2008)

Statistical Science 23(2): 237-249. Key: `freedman2008logistic`.

- Role: the estimand discipline for binary outcomes; why covariate-adjusted logit
  coefficients are not treatment effects.
- Settles: under the randomization model the logit treatment coefficient is inconsistent for
  the marginal differential log odds, and the failure is noncollapsibility, not confounding
  (conditional odds multiplier strictly exceeds the pooled one whenever a prognostic
  covariate varies); robust SEs fix nothing about the estimand; the plug-in (standardization)
  estimator is consistent thanks to the canonical-link calibration property, and the
  ITT rate comparison is always available; probit plug-ins are not calibrated;
  "cross-tabulation before regression."
- Binds when: any binary-outcome experiment (the modal marketing experiment); comparing
  odds ratios across specifications, segments, or platforms (banned).
- Implement: glm + marginaleffects::avg_comparisons (this skill's mapping); the four-line per-arm
  imputation pattern in template.R.
- Quote: "randomization does not justify the model, so the usual estimators can be
  inconsistent" (abstract). The "almost anything can happen" line belongs to the OLS
  companion paper (`freedman2008regression`), not this one; cite each Freedman to its own
  paper.

## Lin (2013)

Annals of Applied Statistics 7(1). Key: `lin2013agnostic`. Approved addendum.

- Role: closes Freedman's OLS critique; the covariate-adjustment default.
- Settles: under complete randomization, OLS with demeaned covariates and full treatment
  interactions cannot hurt asymptotic precision and is weakly more efficient than uninteracted adjustment; the
  sandwich variance is consistent or asymptotically conservative under the Neyman model;
  equal arms make the legacy specification benign, imbalanced arms are where interactions
  protect; adjustment bias is order 1/n with an estimable leading term; covariates chosen
  for prediction, the lagged outcome being the one that reliably matters; the zero-effect
  coverage simulation and leading-term bias estimate as pre-reporting checks; Fisher-Pitman
  CI inversion can undercover the ATE under heterogeneity (temper the RI-first stance to
  sharp nulls).
- Binds when: any OLS adjustment; every holdout design with unbalanced arms.
- Implement: estimatr::lm_lin (named for the paper), HC2 default, HC3/Welch small-sample.
- Quote: "In large samples, the essential problem is omission of treatment x covariate
  interactions, not the linear model."

## Guo and Basse (2023)

JASA 118(541): 524-536. Key: `guo2023generalized`. Approved addendum. Read: arXiv v1
(JASA text unverified in detail).

- Role: design-based covariate adjustment beyond OLS; the imputation reading that unifies
  Lin and Freedman's plug-in.
- Settles: Lin's estimator is the linear Oaxaca-Blinder imputation estimator, and centering
  is what makes one interacted regression equal two per-arm fits; prediction unbiasedness
  (canonical-link calibration) plus stability gives consistency with no correct-model
  assumption; the CI replaces Neyman arm variances with per-arm MSEs and shortens exactly
  in proportion to fit gains (Poisson imputation 45 percent shorter than Lin on counts);
  recalibration (second-stage OLS) makes any fit usable; NO universal noninferiority
  theorem (linear and isotonic have it, logistic unresolved; no-harm calibration restores
  it); estimand is the sample ATE, and they decline the g-formula superpopulation reading.
- Binds when: nonlinear outcomes (binary, counts, skewed revenue); platform default
  pipelines that must never lose to the difference in means.
- Implement: the paper's own four-line R snippet (in the template verbatim); RobinCar for
  covariate-adaptive designs.
- Quote: the noninferiority disclaimer, "the price of generality."

## Lee (2009)

Review of Economic Studies 76(3): 1071-1102. Key: `lee2009training`. Approved addendum.
Read: NBER WP 11721 (numbers quoted are the WP's).

- Role: attrition and gated outcomes; sharp bounds without exclusion restrictions.
- Settles: conditioning on a post-treatment gate breaks randomization for the gated outcome;
  under monotone selection the excess observation share p0 is point-identified and trimming
  the excess arm gives sharp bounds for the always-observed stratum; no exclusion
  restriction or bounded support needed (vs Heckman and Horowitz-Manski respectively);
  covariate cells tighten (predicted-outcome quintiles, 13 percent in Job Corps);
  Imbens-Manski interval as the default; p0 near zero plus selected-sample balance makes
  the untrimmed estimate valid and efficient; monotonicity is testable at p0 near zero and
  its failure compromises the bounds themselves; selection monotonicity mirrors compliance
  monotonicity (always-observed mirrors always-takers).
- Binds when: any gated outcome (spend given retention, NPS given response, order value
  given purchase); differential attrition of any kind.
- Implement: Stata leebounds (Tauchmann) is the standard; R is hand-rolled or the Semenova
  GitHub package (state verified in details.md); the template hand-rolls with a
  bootstrap.
- Quote: "Even a randomized experiment cannot guarantee that treatment and control
  individuals will be comparable conditional on being employed."

## Named disputes and caveats the skill carries

1. Pairing: the canon says never pair (prefer strata of four); later matched-pair theory
   (Bai 2022) disagrees. Default: strata of at least 2+2 when designing; analyze existing
   paired designs as paired; cite both when it matters.
2. RI confidence intervals: exact tests of sharp nulls are exact, but Fisher-Pitman
   inversion can undercover the ATE under heterogeneity with unbalanced arms (Lin, citing
   Gail). The skill tests by permutation and interval-estimates by Neyman/HC2.
3. Nonlinear imputation has no universal never-worse guarantee; the earlier reading that
   Guo-Basse prove one is wrong (their explicit disclaimer). Linear or no-harm-calibrated
   imputation when a guarantee is required.

## Approved addenda (2026-11-20)

Approved for the canon on 2026-11-20. Each entry supports the rules in prompt.md or
details.md that cite it. The Read line states whether the full text was read in this kit.

### Cytrynbaum (2024)

Quantitative Economics 15(4): 971-998. Key: `cytrynbaum2024covariate`.

- Role: covariate adjustment under stratified assignment.
- Settles: without stratum terms, the interacted regression can have a larger variance than the
  unadjusted estimator.
- Binds when: assignment is stratified and covariates are adjusted for.
- Scope limits: the remedy is the stratum indicators among the covariates (Liu and Yang 2020).
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md and
  details.md.

### Liu and Yang (2020)

Biometrika 107(4): 935-948. Key: `liu2020regression`.

- Role: Lin adjustment under stratified assignment.
- Settles: with centered covariates and stratum indicators interacted with treatment, the
  adjusted estimator keeps Lin's guarantee.
- Binds when: assignment is stratified.
- Scope limits: requires equal treatment fractions within strata.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md and
  details.md.

### Bai, Jiang, Romano, Shaikh, and Zhang (2024)

Journal of Econometrics 241: 105740. Key: `bai2024covariate`.

- Role: covariate adjustment with matched pairs.
- Settles: matched-pair designs adjust with pair fixed effects.
- Binds when: the experiment assigns treatment within matched pairs.
- Scope limits: pairs only; strata of two or more per arm follow the stratified rule.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

### Freedman (2008), several treatments

Annals of Applied Statistics 2(1): 176-196. Key: `freedman2008several`.

- Role: adjustment with more than two arms.
- Settles: with more than two arms, pooled adjustment can hurt precision even in a balanced
  design when effects are heterogeneous (Section 4).
- Binds when: an experiment has three or more arms.
- Scope limits: distinct from the canon's two-arm Freedman 2008 entry.
- Read: full text not read in this kit; the entry rests on the summary cited in details.md.

### Negi and Wooldridge (2021)

Econometric Reviews 40(5): 504-534. Key: `negi2021revisiting`.

- Role: separate per-arm adjustment, two arms.
- Settles: separate per-arm regressions keep the no-harm guarantee under heterogeneous effects.
- Binds when: a two-arm experiment adjusts for covariates.
- Scope limits: the several-arm case is `negi2025robust`.
- Read: full text not read in this kit; the entry rests on the summary cited in details.md.

### Negi and Wooldridge (2025)

Journal of Business & Economic Statistics 43(2): 454-467. Key: `negi2025robust`.

- Role: separate per-arm adjustment, several arms.
- Settles: per-arm adjustment keeps the guarantee with more than two arms.
- Binds when: an experiment with three or more arms adjusts for covariates.
- Scope limits: potential-outcome means under random assignment; not a clustered-assignment
  result.
- Read: full text not read in this kit; the entry rests on the summary cited in details.md.

### Chen and Roth (2024)

Quarterly Journal of Economics 139(2): 891-936. Key: `chen2024logs`.

- Role: outcomes with zeros.
- Settles: log-like transforms of outcomes with zeros do not identify a percentage effect.
- Binds when: a nonnegative outcome has zeros (revenue per user).
- Scope limits: the route is Poisson quasi-likelihood imputation reported in levels or as a
  share of the control mean; log-OLS only for strictly positive outcomes.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md and
  details.md.

### Johari, Koomen, Pekelis, and Walsh (2022)

Operations Research 70(3): 1806-1821. Key: `johari2022always`.

- Role: always-valid inference under continuous monitoring.
- Settles: always-valid p-values from the mixture sequential probability ratio test.
- Binds when: a platform peeks at interim results.
- Scope limits: named, not implemented in the template.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

### Waudby-Smith, Arbour, Sinha, Kennedy, and Ramdas (2024)

Annals of Statistics 52(6): 2613-2640. Key: `waudbysmith2024time`.

- Role: asymptotic confidence sequences.
- Settles: time-uniform asymptotic confidence sequences for the ATE.
- Binds when: an experiment is monitored continuously.
- Scope limits: named, not implemented in the template.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

### Ham, Lindon, Tingley, and Bojinov (2026)

Management Science. Key: `ham2026design`.

- Role: design-based confidence sequences.
- Settles: confidence sequences for finite-population estimands, A/B tests included.
- Binds when: a design-based experiment is monitored continuously.
- Scope limits: named, not implemented in the template.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

### Stoye (2009)

Econometrica 77(4): 1299-1315. Key: `stoye2009more`.

- Role: caveat on the Imbens-Manski interval.
- Settles: the Imbens-Manski interval assumes superefficient estimation of the bound width.
- Binds when: Lee bounds are reported with an Imbens-Manski interval.
- Scope limits: say so when the width is near zero relative to its standard error.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

### Bertanha and Imbens (2020)

Journal of Business & Economic Statistics 38(3): 593-612. Key: `bertanha2020external`.

- Role: complier comparability tests.
- Settles: tests comparing always-takers with treated compliers and never-takers with untreated
  compliers.
- Binds when: a LATE is generalized beyond compliers.
- Scope limits: built for fuzzy RD; Athey and Imbens (2017) apply them to experiments.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md and
  details.md.

### Leung (2022)

Econometrica 90(1): 267-293. Key: `leung2022causal`.

- Role: network asymptotics under decaying interference.
- Settles: a conservative network HAC variance when interference decays with network distance.
- Binds when: an experiment on one general network relies on asymptotics.
- Scope limits: exact randomization tests stay the default.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md and
  details.md.

### Sävje, Aronow, and Hudgens (2021)

Annals of Statistics 49(2): 673-701. Key: `savje2021average`.

- Role: inference under bounded unknown interference.
- Settles: average treatment effects remain estimable when the amount of unknown interference is
  bounded.
- Binds when: an experiment on one general network relies on asymptotics.
- Scope limits: exact randomization tests stay the default.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md and
  details.md.

## Primary papers cited through the canon

Resolver-verified entries in causal.bib (field-experiment block): Neyman 1923/1990 and
Fisher 1935 (foundations); Imbens-Rubin 2015 (the long-form source); Freedman 2008
Adv. Appl. Math. (OLS critique, two arms); Imbens-Kolesar 2016 (small-sample robust SEs); Young 2019
(Channeling Fisher); Athey-Imbens 2016 and Wager-Athey 2018 (honest trees, causal forests);
List-Shaikh-Xu 2019 (multiple testing); Hudgens-Halloran 2008, Athey-Eckles-Imbens 2018,
Crepon et al. 2013 (interference); Imbens-Manski 2004 and Horowitz-Manski 2000 (bounds and
intervals); Rosenblum-van der Laan 2010 and Ye et al. 2023 (standardization robustness);
Cohen-Fogarty 2024 (no-harm calibration); Bai 2022 (matched pairs); Tauchmann 2014
(leebounds); Semenova 2025 ("Generalized Lee bounds", J. Econometrics 251); plus reused iv-block entries imbens1994identification,
angrist1996identification, balke1997bounds and the shared abadie2023clustering.
