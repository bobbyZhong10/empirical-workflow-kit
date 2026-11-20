# Selection-on-observables implementation details

Current as of 2026-11-20. Package behavior and the longer sensitivity ladder remain traceable to
`../causal-design/details.md`.

## Mandatory sensitivity ladder

- Manski-style bounds remove exchangeability but are often wide; they state what the data alone say.
- Calibrated confounder models compare an omitted confounder with the strongest observed benchmark.
  Cinelli-Hazlett reporting (`cinelli2020making`) states robustness values and benchmark bounds.
  `sensemakr` works on a linear model, so for a forest AIPW estimate the robustness value belongs
  to a linear proxy, and the write-up says so. Omitted-variable bounds for the doubly robust
  estimate itself are `chernozhukov2026long` (Python DoubleML `sensitivity_analysis()`; R
  DoubleML 1.0.2 has no equivalent).
- Oster's delta (`oster2019unobservable`) is not a reporting standard here. A large delta can
  coexist with a much smaller value that reverses the sign (`masten2026effect`), and the delta
  assumes omitted variables uncorrelated with the included controls (`diegert2022assessing`
  drops that assumption). If a coauthor or referee asks for it, report it beside the
  Cinelli-Hazlett values and state its proportional-selection, target-R-squared, and
  uncorrelated-controls assumptions.
- Rosenbaum sensitivity bounds (`rosenbaum2002observational`, ch. 4) bound assignment odds in
  matched designs and report the Gamma at which significance is lost. Design sensitivity is a
  different object, the limiting Gamma as the sample grows (`rosenbaum2004design`).

Failure under mild, substantively plausible confounding qualifies or blocks the causal claim.

## Estimator facts

- Trimming on the propensity score breaks double robustness: the trimmed estimator is consistent
  only if the outcome model is correct (Ma, Sant'Anna, Sasaki, and Ura, arXiv 2304.08974). When
  the outcome model is not trusted, prefer overlap weights.
- AIPW (`robins1994estimation`) is consistent if either nuisance model is. Flexible nuisances
  need cross-fitting with a product of error rates of o(n^-1/2) (`chernozhukov2018double`);
  grf's out-of-bag predictions meet this.
- Fixed-number-of-matches matching is never fully efficient. With two or more continuous
  covariates its bias does not vanish at the root-N rate (`abadie2006large`).

## Interface traps

- `sensemakr` identifies treatment by coefficient name; encode a binary treatment numerically and
  pass the actual coefficient name.
- `WeightIt` supports `estimand = "ATO"` only for compatible methods. Use weight-aware inference
  such as `lm_weightit()` rather than treating estimated weights as fixed.
- In `grf`, pass clusters when fitting the forest; `average_treatment_effect()` has no cluster argument.
- Evaluate RATE priorities or learned policies on observations not used to learn the ranking or policy.
  Under clustered assignment, split by cluster and pass clusters to both forests.
- `lm_weightit()` takes `cluster = ~cluster_id` for cluster-robust M-estimation standard errors.
  Check balance after weighting with `cobalt::bal.tab()`.
- `policytree` actions are column indices of the score matrix, not necessarily the original 0/1 codes.
