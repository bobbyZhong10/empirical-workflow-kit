# causal-design canon

## Canon governance

- Verified through: 2026-11-20, using the source and version notes recorded below.
- Role: assumptions-first router and shared inference authority for the method family.
- Settles: the assignment taxonomy, method-family boundaries, and common clustering rule.
- Binds when: selecting or rejecting a causal design before a focused pack is loaded.
- Implement: route to one selected pack; use this pack's template only for its stated branch.
- Scope limits: routing cannot establish a design whose substantive assumptions are unsupported.
- Named disagreements: retain the source-specific disagreements and revisions documented below.
- Excluded: no estimator shopping, retrospective relabeling, or silent change to a locked design.

Current as of 2026-11-20. Four sources: three hand-picked and a fourth, `abadie2023clustering`,
approved on 2026-08-05, which was promoted from a cross-reference to a full entry because five
skills lean on it. Nothing enters this file without explicit human approval. Entries under
"Approved addenda (2026-11-20)" were approved for the canon on 2026-11-20. BibTeX keys point
into `references.bib`, which is the one shared bib for the whole skill family. causal-design
also leans on `arkhangelsky2024causal` (the three-axis panel taxonomy), a cross-reference owned
by the did canon. The family-wide clustering statement is owned by this skill's own SKILL.md,
whose frontmatter claims the shared inference rules, while method skills carry design-specific
instances. Refresh: run literature-review on the moving corners (panel estimators, text-causal)
since the canon date; any addendum needs explicit human approval.

## Imbens (2024)

Annual Review of Statistics and Its Application 11:123-152. Key: `imbens2024causal`.

- Role: the assumptions-first spine of the triage. Each design is introduced by the
  assumption that licenses it and the estimand it identifies; the review's structure is
  itself the decision tree, and this skill adopts it nearly verbatim.
- Settles: the assignment-based taxonomy (randomized / unconfounded-observational /
  confounded-observational / combined data); doubly robust estimators, which combine a
  propensity-score estimate with an outcome-model estimate, as "the most attractive" (sec.
  4.1.4; consistent if either nuisance is; the cross-fitting condition for ML nuisances,
  a product of error rates of o(n^-1/2), is from Chernozhukov et al. 2018,
  `chernozhukov2018double`, not this review); weighting by the ESTIMATED propensity
  score beats the true one (Hirano-Imbens-Ridder); fixed-match matching never fully
  efficient, and with two or more continuous covariates its bias does not vanish at the
  root-N rate; IV identifies the LATE for compliers only, the ATE
  needs substantially stronger assumptions; TWFE negative weights under staggered adoption
  (points to the did canon); local linear over global polynomials in RDD; ex post
  regression adjustment unbiased and precision-improving, design-stage covariate use
  preferred; naive sample means from adaptive/bandit experiments are biased; overlap
  violations move the estimand (Crump trimming, overlap weights); the graded sensitivity
  ladder (Manski bounds, calibrated Rosenbaum-Rubin, Rosenbaum sensitivity bounds);
  interference designs chosen by interference structure (clustered / network /
  marketplace); the surrogate index for long-run outcomes.
- Binds when: every triage; the selection-on-observables branch end to end; any
  sensitivity-analysis request.
- Scope limits: names no software at all; explicitly excludes dynamic treatment regimes
  (Robins tradition); no treatment of text or unstructured data.
- Quote (verbatim in SKILL.md): "In practice, using variables causally affected by the
  treatment or outcome is the most common mistake in choosing variables to condition on in
  estimating average treatment effects using unconfoundedness approaches."

## Li, Luo, and Pattabhiramaiah (2024)

AMA Marketing News, 2024-11-20; no journal companion, the web page is the citable object.
Key: `li2024quasiexperimental`.

- Role: the marketing-native data-shape axis, complementary to Imbens' assumption axis.
  Routes by number of treated units, pre-period length, covariate richness, treatment
  timing; anchors every method to named JM/JMR/Marketing Science applications (exemplar
  table in details.md).
- Settles: the summary heuristic that DiD/SC-family methods match on outcomes while
  propensity-family methods match on covariates, so the branch choice is which matching
  your data supports; the staggered rule (same-time: TWFE; staggered: Callaway-Sant'Anna,
  Sun-Abraham, or stacked regression, and justify the clean controls); the two MANDATORY
  SC-family best practices, stated as a gate ("only using the methods that satisfy both
  best practices"): pretreatment-fit plot and backdating (the family's adjudication adds a
  strict-exogeneity caveat to backdating and hands the final verdict to synthetic-control's
  fuller feasibility gate; SKILL.md carries it); the data-shape fan-out within
  the panel branch: convex-hull failure -> augmented DiD (Li-Van den Bulte), outcome in
  range but too few pre-periods -> forward DiD (Li), controls far fewer than pre-periods
  -> HCW OLS (Hsiao-Ching-Wan), many treated units or short panels -> generalized
  synthetic control / matrix completion, unit and time reweighting both wanted -> SDID
  with inference procedure chosen by data shape; PSM "called into question," replaced by
  AIPW, double ML, causal forests; unconfoundedness often defensible in marketing because
  targeting rules are known and observable; the Li-Sonnier result that the gsynth
  parametric bootstrap gives biased coverage when treated and control error variances
  differ ("false precision or false imprecision... lead to
  incorrect business decisions"); the field vocabulary (design rigor vs statistical rigor,
  ATT-first, clean controls).
- Binds when: routing within the panel branch; arguing a method is accepted marketing
  practice; writing for marketing reviewers.
- Caveats: read via WebFetch extraction, so re-verify any quotation against the live page
  before it enters a paper; two of the three authors developed the augmented/forward DiD
  estimators, so the piece leans toward that family and the synthetic-control and did skills
  weigh those methods independently; silent on RDD and nearly silent on IV, so it never covers the
  confounded-observational branch beyond panel methods. Figure 1 ("Overview of Design
  Choices in Quasi-Experimental Settings") was read against the article text on
  2026-07-28. The figure is coarser than the article text (it lumps augmented DiD
  under too-few-pre-periods where the text gives it the convex-hull condition; HCW and
  matrix completion appear only in the text); where they differ, this skill follows the
  text.

## Feder et al. (2022)

Transactions of the Association for Computational Linguistics 10:1138-1158. Key:
`feder2022causal`.

- Role: the text-role triage question. Any causal analysis where unstructured data appears
  gets asked: which role does it play (confounder, outcome, treatment)? Each role has its
  own assumption failures; causal-design states the question and the warnings, then hands
  the measurement problem to whoever owns it.
- Settles: ignorability over text aspects is untestable and must be argued from domain
  knowledge; positivity is generically fragile in high dimensions (a representation that
  nearly encodes the treatment leaves no conceivable counterfactual); consistency fails
  through the measurement model when it was trained on the estimation data, and the fix is
  split-sample measurement (via Egami et al.); invariance and sensitivity test batteries
  for any NLP measure feeding a causal pipeline; there are no real-world ground-truth
  causal text benchmarks, so semi-synthetic wins are never validation of a real estimate.
- Binds when: any unstructured data in the causal graph; causal-design's role question.
- REVISED WITHIN THE FAMILY: Feder's supervised text-as-confounder route (fine-tuned
  causally sufficient embeddings, Veitch et al. 2020) is superseded by the GPI results, on
  GPI's own simulation evidence, and the dispute and its replacement route belong to the
  text-causal literature. causal-design cites Feder for the role triage and the assumption
  failures, never for the Veitch route.
- Version note: read as the arXiv accepted version; cite with TACL pagination (1138-1158).

## Abadie, Athey, Imbens, and Wooldridge (2023)

QJE 138(1): 1-35. Key: `abadie2023clustering`. Provenance, as corrected by the upstream
2026-10-08 audit: the quotations below come from the accepted version dated 2022-09-19 (MIT
copy, economics.mit.edu/sites/default/files/2022-09/cluster-6.pdf). arXiv v3 (May 2022)
contains none of them and does not cite Rambachan-Roth. The QJE PDF is Cloudflare-blocked, so
the version of record is unverified in detail. The judge-leniency sentence cites Chyn,
Frandsen, and Leslie (2022). Appendix regularity conditions and proofs not read. Promoted from a
header cross-reference on 2026-08-05 because five skills lean on it.

- Role: the family-wide clustering rule, and the reason it is a design question. Replaces "are
  my errors correlated within clusters" with "how were the data sampled and how was treatment
  assigned."
- Settles: the decision "depends on the nature of the sampling and the assignment processes
  only, and not on the presence of within-cluster error components in the outcome variable";
  two knobs run the whole taxonomy (sampling, clusters drawn with probability q then units with
  probability p; assignment, cluster-specific treatment probabilities with variance sigma^2,
  where sigma^2 = 0 is random assignment and sigma^2 = mu(1-mu) is perfectly clustered
  assignment); random sampling plus unit-level random assignment means do NOT cluster, and
  "clustering is not appropriate even if there is within-cluster correlation in outcomes
  (however those clusters are defined), and thus even if clustering makes a substantial
  difference in the magnitude of the standard errors"; robust standard errors can be
  ANTI-conservative, since the gap can take either sign and "the robust variance formula can
  severely underestimate the variance" when clusters explain much of the heterogeneity;
  clustered standard errors are conservative and never anti-conservative asymptotically in
  the number of clusters, with the conservativeness equal to (p n / m) q times the
  cluster-size-weighted variance of cluster ATEs, so it scales with average sampled cluster
  size and can be extreme (with few clusters the asymptotics fail and the small-G rule in
  shared-rules.md governs); when p is small all
  three coincide; under random sampling and random assignment the correction to the robust term
  is the familiar Neyman finite-sample correction, which vanishes with homogeneous effects or a
  small sampling fraction, so robust standard errors are conservative rather than exact when
  the sample is a large share of the population; the judge-leniency case by name, "standard
  errors should not be clustered at the level of the judge"; and for common-timing DiD, "adding
  group-level fixed effects ... does not change the answer to the question whether one needs to
  adjust for clustering."
- The untestability result, which is the most useful thing in the paper and the easiest to
  miss: the sample "is not informative about the value of q," so "information about the need to
  adjust for clustered sampling must come from outside the sample," while "the sample is
  potentially informative about the need to account for clustered assignment." One half of the
  clustering decision is an assertion about data collection, the other half is estimable.
- Binds when: any standard-error decision in any design in this family.
- Implement: names no software. It proposes CCV and TSCB for partially clustered assignment
  with large clusters, which can be considerably smaller than conventional cluster standard
  errors and are inapplicable (TSCB) or useless (CCV) under perfectly clustered assignment. No
  implementation anywhere in this family, and no package check has been done.
- Scope limits, from their own conclusion: LINEAR estimators only, least squares and fixed
  effects, with Xu (2019) named for the nonlinear extension (Ruonan Xu, working paper on
  M-estimators under cluster sampling and cluster assignment); and the particular sampling and
  assignment processes modelled here, with `rambachan2025design` named as the extension to
  other designs. The framework is asymptotic in the number of clusters and treats growing
  cluster sizes explicitly, so it is a many-clusters result.
- Pairs with `mackinnon2023cluster` (read in full, noted under did/), which answers HOW to do
  cluster-robust inference once you have decided to cluster. Cite the two together: this paper
  settles whether and at what level, MacKinnon-Nielsen-Webb settles few-cluster inference.

## Approved addenda (2026-11-20)

Approved for the canon on 2026-11-20. Each entry supports the rules in prompt.md or
details.md that cite it. The Read line states whether the full text was read in this kit.

### Robins, Rotnitzky, and Zhao (1994)

Journal of the American Statistical Association 89: 846-866. Key: `robins1994estimation`.

- Role: origin of the AIPW estimator.
- Settles: the augmented inverse probability weighting estimator; `bang2005doubly` named the
  double-robustness property.
- Binds when: an AIPW or doubly robust estimate is attributed.
- Scope limits: attribution only; the estimator rules live in the selection-on-observables
  branch.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md and
  details.md.

### Abadie and Imbens (2006)

Econometrica 74: 235-267. Key: `abadie2006large`.

- Role: matching bias rate.
- Settles: matching with k continuous covariates has bias of order N^(-1/k), so with two or more
  it is not root-N consistent in general.
- Binds when: nearest-neighbor matching on continuous covariates is proposed.
- Scope limits: bias correction or a doubly robust estimator is the remedy, not more matches.
- Read: full text not read in this kit; the entry rests on the summary cited in details.md.

### Rosenbaum (2004)

Biometrika 91: 153-164. Key: `rosenbaum2004design`.

- Role: design sensitivity.
- Settles: the limiting Gamma as the sample grows, distinct from the sensitivity bounds of
  `rosenbaum2002observational`, ch. 4.
- Binds when: a sensitivity analysis is reported for a matched design.
- Scope limits: a design-stage quantity; it does not replace the reported sensitivity bounds.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md and
  details.md.

### Masten and Poirier (2026)

American Economic Review 116(7): 2685-2710. Key: `masten2026effect`.

- Role: sensitivity analysis beyond Oster's delta.
- Settles: omitted variables can flip a coefficient's sign far more easily than drive it to
  zero.
- Binds when: a coauthor or referee asks for an Oster-style delta.
- Scope limits: reported beside the Cinelli-Hazlett values, not as a reporting standard; Stata
  module regsensitivity.
- Read: full text not read in this kit; the entry rests on the summary cited in details.md.

### Diegert, Masten, and Poirier (2022)

arXiv 2206.02303. Key: `diegert2022assessing`.

- Role: sensitivity with endogenous controls.
- Settles: omitted-variable sensitivity that allows the omitted variables to correlate with the
  included controls.
- Binds when: the included controls are plausibly correlated with the omitted confounder.
- Scope limits: a preprint; Stata module regsensitivity.
- Read: full text not read in this kit; the entry rests on the summary cited in details.md.

### Chernozhukov, Cinelli, Newey, Sharma, and Syrgkanis (2026)

Review of Economics and Statistics, 1-45. Key: `chernozhukov2026long`.

- Role: omitted-variable bias bounds for machine-learned models.
- Settles: bounds on omitted-variable bias for ATEs and other linear functionals in double ML.
- Binds when: a double ML estimate needs a sensitivity analysis.
- Scope limits: Python DoubleML implements it as sensitivity_analysis(); R DoubleML 1.0.2 has no
  equivalent (checked 2026-11-20).
- Read: full text not read in this kit; the entry rests on the summary cited in details.md.

### Wing, Freedman, and Hollingsworth (2024)

NBER Working Paper 32054. Key: `wing2024stacked`.

- Role: stacked-regression weighting caveat in the panel branch.
- Settles: the basic stacked regression identifies no average causal effect without corrective
  weights.
- Binds when: the panel branch routes a stacked regression.
- Scope limits: the did canon's approved addenda carry the full entry.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

### Arkhangelsky and Hirshberg (2023)

arXiv 2311.13575. Key: `arkhangelsky2023large`.

- Role: DiD-versus-SC routing result in the panel branch.
- Settles: under selection on lagged outcomes with autocorrelated errors, DiD is inconsistent
  even as pre-periods grow while synthetic control is consistent (Section 1).
- Binds when: the panel branch chooses between did and synthetic-control.
- Scope limits: a preprint; Section 7.3.4 of the Arkhangelsky and Imbens 2024 survey relays it.
- Read: full text not read in this kit; the entry rests on the summary cited in prompt.md.

## Primary papers cited through the canon

New to the bib with this skill: `hirano2003efficient` (estimated propensity score),
`li2018balancing` (overlap weights), `bang2005doubly` (doubly robust), `athey2021policy`
(policy learning), `aronow2017estimating` (exposure mappings), `bajari2023experimental` and
`johari2022experimental` (marketplace designs), `athey2026surrogate` (the surrogate index,
REStud 93(4):2284-2312, online 2025-09-30, no longer the NBER WP), the sensitivity ladder
(`manski1990nonparametric`, `rosenbaum1983assessing`, `imbens2003sensitivity`,
`cinelli2020making`, `rosenbaum2002observational`; `oster2019unobservable` stays in the bib, but
Oster's delta is no longer a reporting standard here, see details.md), and the AMA
panel family (`hsiao2012panel`, `li2020inference`, `li2023augmented`, `li2024forward`,
`li2023statistical` for Li-Sonnier). Already in the bib from
method skills and reused here: `crump2009dealing`, `wager2018estimation`,
`chernozhukov2018double`, `xu2017generalized`, `athey2021matrix`, `crepon2013labor`,
`hudgens2008toward`, `athey2018exact`, `egami2022make`, the did/rdd/synthetic-control canons.
New with the mediation decline: `imai2010general` and `pieters2017meaningful`, decline pointers
only, NOT canon (causal-design declines mediation and points to them; no skill carries the
route).

Reference shelf, not canon: `wooldridge2010econometric` (Econometric Analysis of Cross
Section and Panel Data, 2nd ed., MIT Press), the citation for the unobserved-effects model
and strict exogeneity in SKILL.md's plain-panel-fixed-effects section, and the pointer for
the panel methods that section leaves out, random effects among them. Added 2026-08-26 from
the reference list of Cunningham's "Causal Inference: The Remix" panel-data chapter, whose
footnote 1 names it for the same purpose. A textbook, so it carries no reading notes and
does not sit alongside the four read sources above.
