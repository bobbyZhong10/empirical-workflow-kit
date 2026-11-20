# Purpose: design-based analysis of a randomized field experiment: power, Neyman and
#   randomization inference, Lin adjustment, binary and count outcomes, clustered
#   estimands, noncompliance, Lee bounds, heterogeneity, and quantile effects.
# Inputs: `your_data`, one row per unit: y, z (0/1 assignment), stratum, cluster, x1, x2,
#   pre_y, s (1 if y observed), y01 (binary outcome), d (0/1 treatment received).
# Outputs: difference_in_means and RI p-values; lm_lin; avg_comparisons; tau_gob and
#   tau_pois with intervals; cluster- and unit-average effects; ITT and LATE; lb with the
#   Imbens-Manski interval; Holm p-values; forest ATE, BLP, calibration, RATE; summary(q).
# Constructed variables:
#   decl                   assignment declaration used for RI (blocked, p = 0.5)
#   y_rank                 rank of y, the heavy-tail RI statistic
#   tau_gob, tau_pois      per-arm imputation ATEs (logit for y01, quasi-Poisson for y)
#   y1_hat, y0_hat         per-arm imputed E[y | X] for every unit
#   cl_means               cluster means of y and z
#   s1, s0                 observation rate by arm; p is the trim share
#   y1, y0                 observed outcomes by arm
#   lb                     Lee lower and upper bounds, trim share, 1 if treated arm trimmed
#   boots, flipped         bootstrap draws of lb; draws that trimmed the other arm
#   se_l, se_u, cn         bound SEs and the Imbens-Manski critical value
#   pvec                   family p-values for Holm; X forest covariates; half train rows
#
# Field-experiment analysis template. Adapt the CONFIG block and run section by section.
# Run top to bottom on 2026-11-20 on simulated stratified data (R 4.6.1; randomizr 2.0.1,
# estimatr 2.0.1, DeclareDesign 1.1.1, grf 2.6.1, marginaleffects 1.0.0, qte 2.0.0, all
# CRAN). Not run: the ri2 calls (ri2 0.5.0, CRAN 2026-07-29, was checked against its NEWS
# only) and the commented RobinCar, wildrwolf, and PowerUpR calls (RobinCar 1.2.0 as of
# 2026-07-28).
#
# API traps older tutorials get wrong:
#   - estimatr::difference_in_means auto-detects the design (blocked, clustered,
#     matched-pair); its se_type is only "default"/"none". HC/CR strings belong to
#     lm_robust/lm_lin (HC2 default without clusters, CR2 with).
#   - lm_lin: formula is Y ~ Z with ONLY treatment on the RHS; covariates go in a separate
#     one-sided formula.
#   - marginaleffects: comparison = "oravg" DOES NOT EXIST; use "lnoravg" (+ transform =
#     exp for the odds-ratio scale).
#   - qte 2.0.0 (2026-07) deprecated ci.qte; the current call is unc_qte(yname, dname, ...).
#   - ri2 before 0.5.0 gave anti-conservative null distributions when the assignment
#     enters more than one formula term (y ~ z * x); require ri2 >= 0.5.0.
#   - randomizr 2.0 added declare_ra arguments before permutation_matrix; name every
#     argument past the first few.
#   - wildrwolf and PowerUpR are ARCHIVED from CRAN (2024-05 and 2026-03); install routes
#     and fallbacks below.
#   - Lee (2009) bounds have NO reliable R package (the Semenova GitHub repo is a
#     replication archive whose README example does not run); hand-rolled below.

## ---- CONFIG ----------------------------------------------------------------
df <- your_data       # unit-level frame: y, z (0/1), stratum, cluster, x1, x2, pre_y,
                      # s (observation gate, for the Lee block), y01 (binary 0/1 outcome,
                      # for the binary-outcome block), d (0/1 treatment actually received,
                      # for the noncompliance block)
set.seed(94305)
library(randomizr); library(estimatr); library(ri2)

## ---- 1. Design: assignment and power ----------------------------------------
# Stratified assignment (strata as fine as possible, >= 2 treated + 2 control each):
# Z <- block_ra(blocks = df$stratum, prob = 0.5)      # N inferred from blocks
# Clustered: cluster_ra(clusters = df$cluster, prob = 0.5)
# Both: block_and_cluster_ra(blocks = ..., clusters = ...)
# Power, individual randomization (matches the canon's closed form up to t-vs-normal):
power.t.test(delta = 1, sd = 6, sig.level = 0.05,  # .05/.80: the field-standard planning
             power = 0.80)                         # conventions. Returns n per arm
# Cluster designs: hand-code the design effect DEFF = 1 + (m - 1) * ICC and inflate N
# (PowerUpR::mdes.cra2 exists but the package was ARCHIVED from CRAN 2026-03; do not
# build a pipeline on it). Stratified/complex designs: simulate with DeclareDesign:
# library(DeclareDesign)
# design <- declare_model(N = 500, U = rnorm(N), potential_outcomes(Y ~ 0.2*Z + U)) +
#   declare_inquiry(ATE = mean(Y_Z_1 - Y_Z_0)) +
#   declare_assignment(Z = complete_ra(N, prob = 0.5)) +
#   declare_measurement(Y = reveal_outcomes(Y ~ Z)) +
#   declare_estimator(Y ~ Z, .method = estimatr::lm_robust, inquiry = "ATE")  # .method!
# diagnose_design(design, sims = 2000)  # power is a default diagnosand; its Monte Carlo
#   SE is sqrt(power * (1 - power) / sims): 0.018 at power 0.8 and 500 sims (0.022 at
#   power 0.5), 0.009 at power 0.8 and 2000 sims

## ---- 2. Primary analysis: Neyman + randomization inference ------------------
# Analyze as randomized: difference_in_means auto-detects blocked / clustered /
# matched-pair designs from the arguments and picks the design-appropriate variance.
# tau = mean(y | z = 1) - mean(y | z = 0); Neyman variance. Blocked: stratum-size-weighted
# average of within-stratum differences.
difference_in_means(y ~ z, data = df)                       # complete randomization
difference_in_means(y ~ z, blocks = stratum, data = df)     # stratified
# Fisher exact p, same declaration that did the assignment:
decl <- declare_ra(N = nrow(df), blocks = df$stratum, prob = 0.5)
# Sharp null y_i(1) = y_i(0) for all i; statistic = coefficient on z in y ~ z; draws from decl.
conduct_ri(y ~ z, declaration = decl, assignment = "z",
           sharp_hypothesis = 0, data = df,
           sims = 2000)   # Monte Carlo SE of a p-value near 0.05 is about 0.005 here
# Rank statistic under heavy tails / many zeros. Under the sharp null the ranks are fixed,
# so the difference in mean ranks is the difference in means of the rank column:
df$y_rank <- rank(df$y)
# Same sharp null; statistic = difference in mean ranks.
conduct_ri(y_rank ~ z, declaration = decl, assignment = "z",
           sharp_hypothesis = 0, data = df, sims = 2000)
# Caveat: exact tests of SHARP nulls only; interval-estimate the ATE with Neyman/HC2,
# not by inverting permutation tests (undercoverage under heterogeneity).

## ---- 3. Covariate adjustment (Lin) -------------------------------------------
# Unadjusted first, always. Then the demeaned fully-interacted regression. Lin's
# never-hurts guarantee is for complete randomization. Under stratified assignment the
# stratum indicators enter the covariates; this gives the stratum-centered interacted
# estimator, which keeps the guarantee under equal treatment fractions within strata (Liu
# and Yang 2020). Without them the variance can exceed the unadjusted one (Cytrynbaum
# 2024). Under complete randomization, drop factor(stratum).
# y = a + tau z + (X - Xbar) b + z (X - Xbar) g, X = pre_y, x1, stratum dummies; HC2
lm_lin(y ~ z, covariates = ~ pre_y + x1 + factor(stratum), data = df)
# se_type = "HC3" with small arms or leverage points.
# Pre-reporting checks (minutes of compute):
# (a) zero-effect coverage simulation: re-randomize under no effect, check empirical
#     coverage of every planned estimator-variance pair (loop over declare_ra draws);
# (b) leading-term bias estimate: cov of outcomes with squared demeaned covariates / n,
#     worry only if a nontrivial fraction of the SE.

## ---- 4. Binary and nonlinear outcomes (Freedman / Guo-Basse) -----------------
# Primary: difference in proportions = difference_in_means on the binary y. For
# precision, standardize an interacted logistic working model to the MARGINAL effect;
# never report the logit coefficient (noncollapsible conditional estimand):
# logit(P(y01 = 1)) = a + tau z + X b + z X g, X = pre_y, x1; HC2 for avg_comparisons
fit <- glm(y01 ~ z * (pre_y + x1), family = binomial, data = df)
marginaleffects::avg_comparisons(fit, variables = "z", vcov = "HC2")  # risk difference
# Marginal odds ratio, if a referee wants that scale ("oravg" does not exist):
marginaleffects::avg_comparisons(fit, variables = "z",
                                 comparison = "lnoravg", transform = exp)
# Guo-Basse per-arm imputation with the design-based MSE interval (their own snippet;
# swap family = poisson for counts -- 45% shorter intervals than linear on their data):
# Per-arm logit(P(y01 = 1)) = a + X b, X = pre_y, x1, fit separately in each arm
mu1 <- glm(y01 ~ pre_y + x1, family = binomial, data = subset(df, z == 1))
mu0 <- glm(y01 ~ pre_y + x1, family = binomial, data = subset(df, z == 0))
tau_gob <- mean(predict(mu1, df, "response") - predict(mu0, df, "response"))
tau_gob + t.test(residuals(mu1, "response"), residuals(mu0, "response"))$conf.int
# Pre-trust checks: no fitted values hugging 0/1 (separation); per-arm R2 not both
# near 1; model flexibility small vs arm sizes. No universal never-worse guarantee:
# platforms wanting one use linear imputation or no-harm calibration.
# Revenue per user and other nonnegative outcomes with zeros: log(y) is undefined at 0,
# and log-like transforms do not identify a percentage effect there (Chen and Roth 2024).
# Impute per arm with Poisson quasi-likelihood (canonical link, so it calibrates). The
# guard skips the block for an outcome with negative values.
if (min(df$y) >= 0) {
  # Per-arm log E[y] = a + X b, X = pre_y, x1, Poisson QMLE fit separately in each arm
  m1 <- glm(y ~ pre_y + x1, family = quasipoisson, data = subset(df, z == 1))
  m0 <- glm(y ~ pre_y + x1, family = quasipoisson, data = subset(df, z == 0))
  y1_hat <- predict(m1, df, type = "response"); y0_hat <- predict(m0, df, type = "response")
  tau_pois <- mean(y1_hat - y0_hat)                          # ATE in levels
  print(tau_pois + t.test(residuals(m1, "response"), residuals(m0, "response"))$conf.int)
  print(tau_pois / mean(y0_hat))                             # share of the control mean
}
# Strictly positive skewed outcomes only (min(y) > 0): OLS on log(y), impute exp(Xb), then
# SECOND-STAGE OLS of y on the fitted values per arm (recalibration); never the log
# coefficient.
# Covariate-adaptive randomization (Pocock-Simon etc.): RobinCar:
# ANHECOVA: y = a + tau z + X b + z X g, X = pre_y, x1, car strata; CAR-valid variance.
# RobinCar::robincar_linear(df, treat_col = "z", response_col = "y",
#   car_strata_cols = "stratum", covariate_cols = c("pre_y", "x1"),
#   car_scheme = "permuted-block", adj_method = "ANHECOVA")  # arg is car_strata_cols

## ---- 5. Clustered designs: estimand first ------------------------------------
# Applies only under cluster assignment (z constant within cluster, e.g. from cluster_ra
# or block_and_cluster_ra; declare that same design for ri2 in section 2).
# Cluster-average effect (primary): difference in means on cluster means.
cl_means <- aggregate(cbind(y, z) ~ cluster, data = df, mean)
# tau_cluster = mean of treated cluster means - mean of control cluster means; Neyman.
difference_in_means(y ~ z, data = cl_means)
# Unit-average effect: unit-level regression, CR2 + Satterthwaite dof:
# y = a + tau z, no fixed effects, clustered by cluster (CR2)
lm_robust(y ~ z, data = df, clusters = cluster, se_type = "CR2")
# Report BOTH when cluster sizes vary; the gap is evidence effects covary with size.

## ---- 6. Noncompliance: ITT + LATE, never as-treated --------------------------
# First stage d_i on z_i and ITT y_i on z_i: differences in means; Neyman variance.
difference_in_means(d ~ z, data = df)     # first stage = compliance-share table
difference_in_means(y ~ z, data = df)     # ITT, the randomization-justified number
# y = a + tau d, d instrumented by z, no fixed effects, HC2
iv_robust(y ~ d | z, data = df, se_type = "HC2")   # LATE; exclusion/monotonicity
# argued with the iv skill's discipline; weak first stage -> iv skill's AR machinery.
# Balke-Pearl bounds when exclusion is doubtful: bpbounds (see iv template, section 4).

## ---- 7. Attrition / gated outcomes: Lee bounds (hand-rolled; no R package) ----
s1 <- mean(df$s[df$z == 1]); s0 <- mean(df$s[df$z == 0])
c(s1 = s1, s0 = s0, diff = s1 - s0)       # differential observation rate FIRST
# If |s1 - s0| ~ 0: monotonicity balance test within the selected sample, then report
# the selected-sample estimate labeled "always-observed stratum". The joint p needs a
# likelihood-ratio test against the null model (summary() gives per-coefficient Wald
# p-values only, never a joint one):
# Among observed units: logit(P(z = 1)) = a + X b, X = pre_y, x1, against the intercept-only model
fit1 <- glm(z ~ pre_y + x1, family = binomial, data = subset(df, s == 1))
fit0 <- glm(z ~ 1, family = binomial, data = subset(df, s == 1))
anova(fit0, fit1, test = "LRT")           # monotonicity balance test, joint p
# Otherwise Lee bounds. Trim the arm with the higher observation rate, so the trim share
# |s1 - s0| / max(s1, s0) lies in [0, 1). Both branches give the untrimmed contrast at
# s1 = s0, so the bounds are continuous in s1 - s0.
y1 <- df$y[df$z == 1 & df$s == 1]; y0 <- df$y[df$z == 0 & df$s == 1]
# Lee: tau for always-observed units lies in [lower, upper], the observed-arm contrast after
# trimming share p from the top or bottom of the arm with the higher observation rate.
if (s1 >= s0) {          # treatment raises observation: trim the treated arm
  p <- (s1 - s0) / s1
  lb <- c(lower = mean(y1[y1 <= quantile(y1, 1 - p)]) - mean(y0),
          upper = mean(y1[y1 >= quantile(y1, p)]) - mean(y0), trim = p, treated_trimmed = 1)
} else {                 # treatment lowers observation: trim the control arm
  p <- (s0 - s1) / s0
  lb <- c(lower = mean(y1) - mean(y0[y0 >= quantile(y0, p)]),
          upper = mean(y1) - mean(y0[y0 <= quantile(y0, 1 - p)]), trim = p, treated_trimmed = 0)
}
lb
# Bootstrap the WHOLE pipeline (trimming share included; its estimation error was the
# largest variance component in Lee's application). Each draw repeats both branches, so a
# draw whose direction differs from the full sample's trims the other arm and is kept.
# Under cluster assignment, resample whole clusters within each arm instead of units.
B <- 2000   # 2000 draws give stable trim-share quantiles
boots <- matrix(NA_real_, B, 4, dimnames = list(NULL, names(lb)))
for (b in seq_len(B)) {
  db  <- df[sample(nrow(df), replace = TRUE), ]
  s1b <- mean(db$s[db$z == 1]); s0b <- mean(db$s[db$z == 0])
  y1b <- db$y[db$z == 1 & db$s == 1]; y0b <- db$y[db$z == 0 & db$s == 1]
  if (s1b >= s0b) {
    pb <- (s1b - s0b) / s1b
    boots[b, ] <- c(mean(y1b[y1b <= quantile(y1b, 1 - pb)]) - mean(y0b),
                    mean(y1b[y1b >= quantile(y1b, pb)]) - mean(y0b), pb, 1)
  } else {
    pb <- (s0b - s1b) / s0b
    boots[b, ] <- c(mean(y1b) - mean(y0b[y0b >= quantile(y0b, pb)]),
                    mean(y1b) - mean(y0b[y0b <= quantile(y0b, 1 - pb)]), pb, 0)
  }
}
flipped <- sum(boots[, "treated_trimmed"] != lb["treated_trimmed"])
c(B = B, flipped = flipped, share = flipped / B)   # report draws that trimmed the other arm
# A large flipped share means s1 - s0 sits near the kink of |s1 - s0|, where this bootstrap
# is unreliable; then use the always-observed route above.
se_l <- sd(boots[, "lower"]); se_u <- sd(boots[, "upper"])
# Imbens-Manski interval (covers the EFFECT, the right default). Its critical value solves
# pnorm(cn + width / max(se_l, se_u)) - pnorm(-cn) = 0.95 and lies in [1.645, 1.96]; the
# left side increases in cn, so take the smallest grid point that reaches 0.95.
width_se <- unname((lb["upper"] - lb["lower"]) / max(se_l, se_u))
c_grid   <- seq(1.6, 2, by = 1e-5)
cn <- min(c_grid[pnorm(c_grid + width_se) - pnorm(-c_grid) >= 0.95])  # 0.95: conventional level
c(lower = unname(lb["lower"] - cn * se_l), upper = unname(lb["upper"] + cn * se_u))
# The interval assumes the bound width is estimated superefficiently (Stoye 2009); when the
# width is near zero relative to its SE, say so.
# Tighten: cells from quintiles of OLS-predicted outcomes on baseline X, the two branches
# above within each cell, average over the control-selected X distribution. Generalized
# Lee bounds (Semenova 2025) let the selection direction differ across cells; not coded.
# REQUIRED sentence in the writeup: who the marginal observed units are, hence which
# end of the interval is credible.

## ---- 8. Heterogeneity ---------------------------------------------------------
# Pre-specified subgroups + Romano-Wolf. wildrwolf was ARCHIVED from CRAN 2024-05
# (needs archived fwildclusterboot; r-universe serves 0.7.0 and it accepts ONLY
# fixest models). Install if wanted:
# install.packages("wildrwolf", repos = c("https://s3alfisc.r-universe.dev",
#                                         "https://cloud.r-project.org"))
# y_k = a_k + tau_k z + e_k for each outcome k; no FE; iid; Romano-Wolf over k.
# ms <- list(fixest::feols(y1 ~ z, df), fixest::feols(y2 ~ z, df))
# wildrwolf::rwolf(ms, param = "z", B = 9999)   # B chosen so alpha*(B+1) is an integer
# Holm fallback (conservative, always available): collect the p-values of the outcome
# family into pvec; here the two outcomes the CONFIG frame carries, swap in yours:
# tau_y and tau_y01 by difference in means on z; Holm adjustment across the family.
pvec <- c(y   = difference_in_means(y ~ z, data = df)$p.value,
          y01 = difference_in_means(y01 ~ z, data = df)$p.value)
p.adjust(pvec, method = "holm")
# Data-driven: honest causal forest (grf; dot-separated arg names). Randomized
# experiment: pass the KNOWN W.hat instead of estimating propensities.
library(grf)
X <- as.matrix(df[, c("pre_y", "x1", "x2")])
# Under cluster assignment add clusters = df$cluster; never cluster a unit-level design.
# tau(x) = E[y(1) - y(0) | X = x], x = pre_y, x1, x2; known W.hat = 0.5; no clustering.
cf <- causal_forest(X, df$y, df$z, W.hat = 0.5,
                    num.trees = 2000)          # grf default, pinned for reproducibility
average_treatment_effect(cf, target.sample = "all")
best_linear_projection(cf, A = X[, c("pre_y", "x1")])
test_calibration(cf)
# Detectable heterogeneity (RATE): priorities MUST come from a forest fit on held-out
# data (train/evaluate split; the signature does not enforce it, the man page does):
half <- sample(nrow(df), nrow(df) / 2)
# Same forest on each half; RATE = area under the TOC of cf_tr's priorities on cf_ev.
cf_tr <- causal_forest(X[half, ], df$y[half], df$z[half], W.hat = 0.5)
cf_ev <- causal_forest(X[-half, ], df$y[-half], df$z[-half], W.hat = 0.5)
rank_average_treatment_effect(cf_ev, priorities = predict(cf_tr, X[-half, ])$predictions)

## ---- 9. Quantile treatment effects --------------------------------------------
# qte 2.0.0 renamed the interface; ci.qte is deprecated. Randomized experiment:
library(qte)
# QTE(q) = F^-1_{y | z = 1}(q) - F^-1_{y | z = 0}(q), q = 0.1..0.9; bootstrap SEs.
q <- unc_qte(yname = "y", dname = "z", data = df, xformla = ~1,
             probs = seq(0.1, 0.9, 0.1),  # interior quantiles, where estimation is stable
             biters = 1000)               # Monte Carlo error small at 1000 draws
summary(q)
# OUR caveat, not the package's: bootstrap CIs are unreliable at quantiles sitting on
# mass points (many zeros); flag those quantiles and pair with an exact test using the
# QTE as the ri2 test statistic.

## ---- Session -------------------------------------------------------------------
# Pin: estimatr >= 1.0.6, ri2 >= 0.5.0 (multi-term formula fix), randomizr >= 2.0.1
# (name declare_ra arguments), marginaleffects >= 0.32 (lnoravg spelling),
# grf >= 2.6 (rank_average_treatment_effect), qte >= 2.0 (unc_qte API),
# RobinCar >= 1.2 (car_strata_cols). Archived: wildrwolf (r-universe), PowerUpR
# (CRAN Archive; prefer the hand-coded design effect).
sessionInfo()
