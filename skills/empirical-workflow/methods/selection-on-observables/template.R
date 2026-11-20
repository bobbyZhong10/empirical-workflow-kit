# Purpose: doubly robust (AIPW) effect of binary d on y under unconfoundedness given x1..x3,
#   with an overlap check and an omitted-variable sensitivity analysis.
# Inputs: `df`, one row per unit, columns y, d (numeric 0/1), x1, x2, x3, assignment_cluster.
# Outputs: overlap histogram and share outside [0.10, 0.90]; ATE (all) and ATO (overlap)
#   estimates with SEs; summary(sensitivity).
# Constructed variables:
#   X            covariate matrix of x1, x2, x3
#   fit$W.hat    out-of-bag propensity score P(d = 1 | X)
#   ols          linear proxy of the outcome model, input to sensemakr
#   sensitivity  robustness values and 1x-3x x1 benchmark bounds
#
# Selection-on-observables reference implementation.
# Adapted from ericluo04/claude-academic-workflow commit
# 8958cc246e65cdf7c36604f397a1c1719b7e2c14, with corrections synced at commit
# 7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c.
# Verified end to end on simulated data on 2026-11-20 (R 4.6.1; grf 2.6.1, sensemakr 0.1.6).

library(grf)
library(sensemakr)

required <- c("y", "d", "x1", "x2", "x3", "assignment_cluster")
stopifnot(all(required %in% names(df)))
stopifnot(all(df$d %in% c(0, 1)))

X <- as.matrix(df[c("x1", "x2", "x3")])
set.seed(42)
# Causal forest: tau(x) = E[y(1) - y(0) | X = x], nuisances E[y|X], P(d=1|X) by forest;
# confounders x1..x3; no FE; cluster: assignment_cluster (drop clusters= if assigned by unit).
fit <- causal_forest(
  X, df$y, df$d,
  num.trees = 2000,
  clusters = df$assignment_cluster,
  seed = 42
)

# Overlap first. Trimming breaks double robustness, so the overlap-population estimate
# (target.sample = "overlap") is the exit when the outcome model is not trusted.
hist(fit$W.hat, xlim = c(0, 1))
print(mean(fit$W.hat < 0.10 | fit$W.hat > 0.90))
print(average_treatment_effect(fit, target.sample = "all"))
print(average_treatment_effect(fit, target.sample = "overlap"))

# Sensitivity on a linear proxy of the AIPW specification, not on the forest estimate:
# y_i = a + b*d_i + x_i'c + e_i, x = x1..x3; OLS, no FE, no clustering. Report it as a proxy.
ols <- lm(y ~ d + x1 + x2 + x3, data = df)
# Bias bound on b in ols from a confounder kd = 1..3 times as strong as x1 (partial R2).
sensitivity <- sensemakr(
  model = ols,
  treatment = "d",
  benchmark_covariates = "x1",
  kd = 1:3
)
print(summary(sensitivity))
sessionInfo()
