# Synthetic-control canon

## Canon governance

- Verified through: 2026-11-20, using the source and version notes recorded below.
- Role: authority for donor-based counterfactuals with one or a few treated aggregate units.
- Settles: feasibility, pre-treatment fit, donor construction, placebo inference, and walk-away rules.
- Binds when: aggregate treatment and a credible donor pool identify a counterfactual path.
- Implement: use `template.R` only after the donor and pre-period gates pass.
- Scope limits: poor fit, interpolation failure, spillovers, or short pre-periods can make the design infeasible.
- Named disagreements: method and inference choices are resolved by the data-shape conditions below.
- Excluded: choosing donors, predictors, or fit windows after inspecting focal post-treatment gaps.

Current as of 2026-11-20. These sources are hand-picked; nothing enters this file without
explicit human approval. Entries under "Approved addenda (2026-11-20)" were approved for the
canon on 2026-11-20. BibTeX keys point into ../causal-design/references.bib. Refresh:
literature-review on the method since the date above, results proposed as flagged addenda.

## Abadie (2021)

Journal of Economic Literature 59(2): 391-425. Key: `abadie2021using`.

- Role: the practice manual by the method's originator; feasibility conditions, diagnostics,
  and the when-to-walk-away rules.
- Settles: the counterfactual is a convex donor combination (no extrapolation, sparse,
  nameable weights) while panel regression is implicitly SC with silently negative weights;
  DiD is the constant-loadings special case of the SC factor model; the bias bound holds
  under near-perfect predictor fit, so poor pre-fit means do not use SC and a long T0 does
  not rescue it; short-T0 or noisy-outcome fit can be overfitting, and a larger donor pool
  makes that easier; donor discipline (exclude own-intervention, shocked, and dissimilar
  units); predictors are pre-outcomes plus covariates, never pre-outcomes alone; V by
  cross-validation with non-uniqueness disclosed; weights are computable pre-post and can be
  locked like a pre-analysis plan; inference is design-based permutation on the post/pre
  RMSPE ratio with p floor 1/(J+1) and the spaghetti plot mandatory; backdating and
  leave-one-out are the standing placebos; spillover-exposed donors are dropped or the bias
  is signed and the estimate read as a bound; extensions map (penalized, bias-corrected,
  SDID, matrix completion, conformal/prediction intervals).
- Binds when: any SC analysis; the feasibility verdict; every diagnostics choice.
- Implement: names methods, not software; the package mapping (Synth/tidysynth/SCtools,
  augsynth, pensynth, synthdid, scpi, gsynth/fect, CausalImpact, scinference) is ours, in
  details.md.
- Quote: including units the analyst regards as unsuitable controls "is a recipe for bias";
  SC weights "can play a role similar to pre-analysis plans in randomized control trials";
  the recommendation against SC when the predictor-fit discrepancy is large.

## Arkhangelsky and Imbens (2024), boundary sections

Shared canon with did (key: `arkhangelsky2024causal`; full entry in the did skill's canon).
What this skill takes from it:

- The unified view: unconfoundedness regression, SC, DiD, and nuclear-norm matrix completion
  solve one imputation objective under different restrictions, so divergence across them is a
  diagnostic, not a nuisance.
- SDID = TWFE plus SC unit weights plus analogous time weights; in simulations calibrated to
  real panels it typically outperforms DiD, SC, and MC-NNM.
- The routing result: under selection on lagged outcomes with autocorrelated errors, DiD is
  inconsistent even with a long pre-period while SC is consistent (Arkhangelsky-Hirshberg).
  This is the citable rule for choosing SC over DiD when units select on recent outcomes.
- The backdating caveat: placebo-in-time assumes strict exogeneity and backfires under
  selection on past shocks.
- Frame guidance: single treated unit in a square/fat panel is SC territory; block assignment
  with both dimensions modestly large favors SDID/MC/IFE over TWFE; staggered adoption
  forecloses standard SC.

## Named positions the skill carries

1. Ferman-Pinto (imperfect pretreatment fit; demeaned SC) are the loyal opposition inside the
   canon: SC's properties degrade under imperfect fit, and demeaning moves the estimator
   toward DiD logic. The skill's response is the Abadie line (walk away or bias-correct) plus
   the SDID bridge, with the Ferman-Pinto caveat cited when fit is marginal.
2. A&I vs AAFP on whether to move past TWFE at all is carried in the did skill; here it only
   surfaces as the reason SDID and factor methods get a seat at the table.

## Approved addenda (2026-11-20)

Approved for the canon on 2026-11-20. Each entry supports the rules in prompt.md or
details.md that cite it. The Read line states whether the full text was read in this kit.

### Kaul, Klößner, Pfeifer, and Schieler (2022)

Journal of Business & Economic Statistics 40: 1362-1376. Key: `kaul2022standard`.

- Role: predictor-choice caveat.
- Settles: entering every pre-period outcome as a separate predictor makes all covariates
  irrelevant to the weights.
- Binds when: synthetic-control predictors are chosen.
- Scope limits: the main specification uses a few pre-period outcome summaries; the all-lags fit
  is reported as the benchmark.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

### Kim, Lee, and Gupta (2020)

Journal of Marketing Research 57: 831-852. Key: `kim2020bayesian`.

- Role: Bayesian synthetic control with shrinkage priors on donor weights.
- Settles: a route to posterior uncertainty for donor weights.
- Binds when: donor weights with shrinkage priors and posterior uncertainty are wanted.
- Scope limits: no CRAN package was checked.
- Read: full text not read in this kit; the entry rests on the summary cited in details.md.

### Pang, Liu, and Xu (2022)

Political Analysis 30: 269-288. Key: `pang2022bayesian`.

- Role: Bayesian multilevel factor-model alternative to synthetic control.
- Settles: a factor-model implementation of Bayesian synthetic control with posterior
  uncertainty.
- Binds when: a Bayesian comparison to synthetic control is wanted.
- Scope limits: no CRAN package was checked.
- Read: full text not read in this kit; the entry rests on the summary cited in details.md.

### Ferman (2021)

Journal of the American Statistical Association 116: 1764-1772. Key: `ferman2021properties`.

- Role: large-J qualification of Abadie's bias bound.
- Settles: with many pre-periods and many controls, diluted weights can recover the treated
  unit's factor loadings.
- Binds when: a large donor pool is defended or attacked.
- Scope limits: needs a long pre-period as well; it does not license a large pool with a short
  T0.
- Read: full text not read in this kit; the entry rests on Abadie (2021), footnote 9, checked
  against the open text on 2026-11-20.

## Primary papers cited through the canon

Resolver-verified entries in causal.bib (see the synthetic-control block there for keys and
PREPRINT flags): Abadie-Gardeazabal 2003 (origin); Abadie-Diamond-Hainmueller 2010 (the
estimator, bias bound, permutation inference) and 2015 (cross-validated V, in-time placebo,
reunification); Abadie-L'Hour 2021 (penalized SC); Ben-Michael-Feller-Rothstein 2021
(augmented SC); Arkhangelsky et al. 2021 (synthetic DiD); Athey et al. 2021 (matrix
completion); Xu 2017 (generalized SC / IFE); Doudchenko-Imbens 2016 (the synthesis, elastic
net); Ferman-Pinto 2021 (imperfect fit); Chernozhukov-Wuthrich-Zhu 2021 (conformal);
Cattaneo-Feng-Titiunik 2021 (prediction intervals); Brodersen et al. 2015 (BSTS /
CausalImpact); Firpo-Possebom 2018 (sensitivity, confidence sets); Heckman-Hotz 1989
(preprogram test); Amjad-Shah-Shen 2018 (robust SC denoising); Athey-Imbens 2017 (the
"most important innovation" framing); Klossner et al. 2018 (V non-uniqueness); Liu-Wang-Xu
2024 (counterfactual estimators guide, fect).

Added 2026-08-26 from the Mixtape's synthetic-control chapter (Cunningham, Causal Inference:
The Remix), Crossref-verified, keys merged into causal.bib: Ferman-Pinto-Possebom
2020 (`ferman2020cherry`, JPAM 39(2): 510-532; specification search over pre-treatment lag
choices raises the false-positive rate, and the recommendation is to present results across
multiple specifications); Porreca 2022 (`porreca2022synthetic`, Economics Letters 220: 110874;
SDID with staggered treatment timing, code at
github.com/zachporreca/staggered_adoption_synthdid); Clarke-Pailanir-Athey-Imbens 2024
(`clarke2024synthetic`, Stata Journal 24(4): 557-598; the Stata `sdid` implementation, with
the staggered-timing discussion in section 2.3). Author order on the last one: Crossref and
the published article put Clarke first, while the Mixtape's reference list gives it as "Athey,
Clarke, Imbens, and Pailanir"; cite the published order.

## Exemplar rows

The recognition table's worked precedents. The three Abadie rows (Basque terrorism, California
Prop 99, German reunification) are already in the primary-papers paragraph above as
`abadie2003economic`, `abadie2010synthetic`, and `abadie2015comparative`, and the Texas prison row
is the Mixtape's own data exercise with no paper behind it. The two remaining rows were Crossref-verified and merged into causal.bib 2026-08-26.

- Card 1990 (`card1990impact`), comparison units picked by hand and defended in a footnote, the
  Mariel Boatlift design that motivated the method because no test exists on the hand-picked four.
- Peri and Yasenov 2019 (`peri2019labor`), the synthetic-control redo of that same design, which is
  the precedent for replacing a hand-picked holdout with a weighted donor pool.
