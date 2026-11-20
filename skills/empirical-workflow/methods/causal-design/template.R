# Purpose: selection-on-observables analysis of binary d on y: overlap, doubly robust
#   average effects, heterogeneity and targeting, overlap weights, and sensitivity.
# Inputs: `df`, one row per unit, columns y, d (numeric 0/1), x1, x2, x3 (pretreatment),
#   cl (cluster id at the level treatment was assigned).
# Outputs: overlap histogram and share outside [0.10, 0.90]; ATE/ATT/ATO; best linear
#   projection; RATE; policy-tree assignments; bal.tab(w); avg_comparisons(fit);
#   summary(sens) and ovb_minimal_reporting(sens).
# Constructed variables:
#   X             covariate matrix of x1, x2, x3
#   cf$W.hat      out-of-bag propensity score P(d = 1 | X)
#   tau           out-of-bag CATE predictions and their variances
#   cl_ids, tr    cluster ids, and row indices of the training half (split by cluster)
#   cf_tr, cf_ev  forests fit on the training and evaluation halves
#   Gamma         N x 2 doubly robust scores (col 1 control, col 2 treated)
#   pt            depth-2 policy tree; predict() returns 1 = control, 2 = treated
#   w             ATO weights from the logit propensity model
#   fit           weighted outcome model; ols the linear proxy; sens its sensemakr object
#
# Selection-on-observables template (the branch causal-design owns). Every call verified
# against package documentation and source on 2026-07-28 (package index in details.md).
# Verified end to end on simulated data on 2026-11-20 (R 4.6.1; grf 2.6.1, policytree 1.2.5, sensemakr 0.1.6, WeightIt 2.1.0, cobalt 5.0.0, marginaleffects 1.0.0).
# Adapt and run section by section.
#
# API traps verified against docs/source:
#   - sensemakr looks the treatment up by COEFFICIENT NAME: a factor treatment fails with
#     "Variables not found in model" (undocumented; source check_covariates). Code the
#     treatment as numeric 0/1. kd defaults to 1; pass kd = 1:3 explicitly for the
#     standard 1x/2x/3x benchmark table.
#   - WeightIt: estimand = "ATO" is valid for method = "glm" (binary and multi-category)
#     but NOT for every method; re-check ?method_<name> if you swap methods. The
#     recommended downstream is now lm_weightit()/glm_weightit() (M-estimation SEs that
#     account for the weights being ESTIMATED) + marginaleffects::avg_comparisons();
#     plain lm + vcovCL treats weights as fixed.
#   - policytree double_robust_scores returns N x d with columns = actions IN ORDER:
#     column 1 = control, column 2 = treated; predict() returns that column index
#     (1 = assign control, 2 = assign treated), not a 0/1 treatment.
#   - grf: cluster-robust ATE standard errors come from passing clusters= AT FIT TIME
#     (DR scores are aggregated by cluster downstream); there is no cluster argument in
#     average_treatment_effect(). rank_average_treatment_effect() priorities must come
#     from a forest trained on a held-out split, or the RATE is spuriously inflated.

library(grf)
library(policytree)
library(sensemakr)
library(WeightIt)
library(marginaleffects)
library(cobalt)          # balance tables after weighting (section 4)
# Versions, links, and traps: package index in details.md.

## df: one row per unit. y outcome; d treatment CODED NUMERIC 0/1; x1..xK PRETREATMENT
## covariates; cl cluster id at the level treatment was ASSIGNED (drop clusters= below if
## assignment was at the unit level; clustering is a design property, abadie2023clustering).
## The conditioning set contains only non-descendants of treatment and outcome, justified
## by temporal precedence. "Using variables causally affected by the treatment or outcome
## is the most common mistake" (Imbens 2024), so audit the covariate list before running.

X <- as.matrix(df[, c("x1", "x2", "x3")])
set.seed(94305)

## ---- 1. Overlap FIRST (violations move the estimand, not just the estimator) ----------
# Causal forest: tau(x) = E[y(1) - y(0) | X = x], x = x1..x3 as modifiers and confounders;
# nuisances E[y|X], P(d=1|X) by forest; no FE; cluster: cl.
cf <- causal_forest(X, df$y, df$d,
                    num.trees = 2000,          # grf default, pinned for reproducibility
                    clusters  = df$cl,         # cluster-robust SEs propagate from here
                    seed      = 42)
hist(cf$W.hat, xlim = c(0, 1))                 # grf's documented overlap check: nothing
                                               # near 0 or 1
mean(cf$W.hat < 0.10 | cf$W.hat > 0.90)        # share outside the Crump rule of thumb
# Poor overlap, two exits, both re-declare WHO the estimate is about:
#  (a) trim to W.hat in [0.10, 0.90] (crump2009dealing approximation of the
#      variance-minimizing rule), refit, and report the retained population.
#      Trimming breaks double robustness: the trimmed estimator is consistent only if
#      the outcome model is correct (Ma, Sant'Anna, Sasaki, and Ura, arXiv 2304.08974).
#      Prefer (b) when you do not trust the outcome model;
#  (b) target.sample = "overlap" below (Li-Morgan-Zaslavsky ATO): no division by
#      estimated propensities, weights concentrate on units that could get either arm.

## ---- 2. Doubly robust average effects (AIPW is the default method) --------------------
average_treatment_effect(cf, target.sample = "all")      # ATE;  returns c(estimate, std.err)
average_treatment_effect(cf, target.sample = "treated")  # ATT (marketing default framing)
average_treatment_effect(cf, target.sample = "overlap")  # ATO under poor overlap
# Nuisances are orthogonalized automatically (Y.hat, W.hat by internal regression
# forests); this is the doubly robust default of the skill (bang2005doubly; Imbens 2024).
# Wanting explicit nuisance-learner control instead: DoubleML (R, 1.0.2) on mlr3.

## ---- 3. Heterogeneity: describe CATEs vs decide who to treat (different goals) --------
tau <- predict(cf, estimate.variance = TRUE)   # $predictions = OOB CATEs;
                                               # sqrt($variance.estimates) = SEs
# Projection: Gamma_i = b0 + b1*x1_i + b2*x2_i + e_i, Gamma = DR CATE scores; HC3 SEs.
best_linear_projection(cf, A = X[, c("x1", "x2")])   # doubly robust CATE projection,
                                                     # HC3 SEs; the reportable summary
# Targeting evidence needs the split discipline (priorities independent of evaluation).
# Equal halves keep both forests adequately powered. Split by CLUSTER: under clustered
# assignment a unit-level split puts one cluster in both halves, so the halves are not
# independent and the RATE standard errors are not cluster-robust. Both forests get
# clusters= for the same reason. Unit-level assignment: split units at random
# (tr <- sample(nrow(X), nrow(X) / 2)) and drop clusters= from both fits.
# Two causal forests, one per half: tau(x) = E[y(1) - y(0) | X = x], x = x1..x3; cluster: cl.
cl_ids <- unique(df$cl)
tr <- which(df$cl %in% sample(cl_ids, length(cl_ids) / 2))
cf_tr <- causal_forest(X[tr, ],  df$y[tr],  df$d[tr],  clusters = df$cl[tr],  seed = 42)
cf_ev <- causal_forest(X[-tr, ], df$y[-tr], df$d[-tr], clusters = df$cl[-tr], seed = 42)
# RATE: area under the TOC curve, E[y(1) - y(0) | top q by priority] - ATE, over q in (0, 1].
rank_average_treatment_effect(cf_ev,
                              priorities = predict(cf_tr, X[-tr, ])$predictions)
# Deciding WHO to treat is policy learning (athey2021policy), not a CATE map:
Gamma <- double_robust_scores(cf)              # N x 2: col 1 = control, col 2 = treated
# Policy tree: pi = argmax over depth-2 trees of sum_i Gamma[i, pi(X_i)].
pt <- policy_tree(X, Gamma, depth = 2)         # depth 2 default: trades interpretability
predict(pt, X)                                 # against fit; deepen only if the evaluated
                                               # policy value clearly improves (search is
                                               # exponential in depth). 1=control, 2=treat

## ---- 4. Overlap weights with weight-aware inference (the ATO route) -------------------
# Propensity: logit P(d_i = 1) = a + x_i'c, x = x1..x3; ATO weights 1 - e(x) if treated,
# e(x) if control.
w <- weightit(d ~ x1 + x2 + x3, data = df, method = "glm", estimand = "ATO")
bal.tab(w, stats = c("m", "ks"), thresholds = c(m = .1))  # report SMDs after weighting
# y_i = a + b*d_i + x_i'c + d_i*x_i'g + e_i, x = x1..x3, ATO weights; no FE;
# M-estimation SEs, cluster: cl (drop cluster= if assigned by unit).
fit <- lm_weightit(y ~ d * (x1 + x2 + x3), data = df, weightit = w, cluster = ~ cl)
avg_comparisons(fit, variables = "d", wts = w$weights)
# The M-estimation SEs account for the weights being estimated (the docs' recommended
# pipeline) and, with cluster=, are cluster-robust. Fixed-weight fallback, clustered:
#   y_i = a + b*d_i + e_i, ATO weights treated as fixed; cluster: cl.
#   f2 <- lm(y ~ d, data = df, weights = w$weights)
#   lmtest::coeftest(f2, vcov = sandwich::vcovCL(f2, cluster = ~ cl))

## ---- 5. Sensitivity analysis (MANDATORY: unconfoundedness is untestable) ---------------
# The robustness value below belongs to a linear OLS proxy with no clustering, not to the
# forest AIPW estimate in section 2; say so in the methods paragraph. Bounds for the DR
# estimate itself: chernozhukov2026long ("Long Story Short"), implemented as
# sensitivity_analysis() in Python DoubleML; R DoubleML 1.0.2 has no equivalent.
# Linear proxy: y_i = a + b*d_i + x_i'c + e_i, x = x1..x3; OLS, no FE, no clustering.
ols <- lm(y ~ d + x1 + x2 + x3, data = df)     # d numeric 0/1 (the sensemakr trap)
# Bias bound on b in ols from a confounder kd = 1..3 times as strong as x1 (partial R2).
sens <- sensemakr(model = ols, treatment = "d",
                  benchmark_covariates = "x1",  # the strongest observed confounder,
                  kd = 1:3)                     # calibration in the Imbens (2003) spirit
summary(sens); plot(sens)
ovb_minimal_reporting(sens, format = "latex")  # the Cinelli-Hazlett reporting table
# Read the verdict on the DESIGN: an estimate that flips under a confounder 1-3x as
# strong as the best observed covariate indicts the identification, not the estimator.
# Ladder alternatives in details.md: Manski bounds (assumption-free) and Rosenbaum
# sensitivity bounds (rosenbaum2002observational, ch. 4) for matched designs. Oster's
# delta is not a reporting standard here (details.md says why and what to report if asked).

## ---- Session ---------------------------------------------------------------------------
# Versions and traps: package index in details.md. Record them here.
sessionInfo()
