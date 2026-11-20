# Selection-on-observables analysis

Adapted from the `causal-design` unconfoundedness branch in
`ericluo04/claude-academic-workflow` at commit
`8958cc246e65cdf7c36604f397a1c1719b7e2c14`, with corrections synced at commit
`7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c`; see `THIRD_PARTY_NOTICES.md`.

Use this pack only after the treatment, outcome, estimand, population, and pre-treatment covariate
set are locked and conditional exchangeability is substantively defensible. A sophisticated
estimator does not repair an implausible unconfoundedness claim.

Before interpreting results or drafting the methods paragraph, read
`../../references/research-writing.md`. Its organization, economic-meaning,
behavioral-inference, and contribution rules govern this pack's output; use the
relevant evidence-strategy row. Paragraph templates below are adaptable technical
scaffolds, not a required paper outline or a list to copy into the manuscript.

## Identification and overlap gates

1. Draw or state the causal adjustment argument. Every adjustment variable must be measured before
   treatment and must not be a descendant of treatment or outcome.
2. State conditional exchangeability, consistency, and positivity for the target population.
3. Inspect propensity overlap before estimating effects. Poor overlap changes who can be learned
   about: trim with a declared rule or switch to the overlap population, then rename the estimand.
   Trimming breaks double robustness, so prefer overlap weights when the outcome model is not
   trusted.
4. Default to doubly robust estimation. Cross-fit flexible nuisance functions when model complexity
   warrants it; preserve held-out discipline for heterogeneity and policy learning.
5. Run calibrated unobserved-confounding sensitivity analysis: Cinelli-Hazlett robustness values,
   stated as belonging to a linear proxy when the focal estimate is a forest AIPW, and not
   Oster's delta as the standard (`details.md` gives the reason). If a plausible
   benchmark changes the conclusion, reassess the affected claim under the
   recorded rule. This shows sensitivity, not that the confounder exists or the
   effect is absent. Do not respond by switching estimators to recover significance.

## Heterogeneity boundary

Distinguish describing conditional effects from learning a treatment policy. Honest CATE evidence
uses held-out or honest estimation. Policy value must be evaluated out of sample against a declared
policy class and cost rule. Post-result subgroup search remains exploratory.

## Required output

Report the target estimand and population, covariate timing audit, overlap plot and retained share,
balance, nuisance and cross-fitting choices, doubly robust estimate, assignment-consistent
uncertainty, sensitivity benchmark, limitations, and all gate dispositions. Use `template.R` as a
reference implementation, then register code, outputs, Evidence card, and governance records.
