# Purpose: sharp and fuzzy RD effects at the cutoff CUT, with manipulation, local-
#   randomization, falsification, and power checks.
# Inputs: `your_data` with columns y (outcome), score (running variable), takeup (treatment
#   received, fuzzy only), cov1, cov2 (predetermined covariates); CUT, the cutoff.
# Outputs: summary(fit) and its variants; summary(fzy) and summary(fs); fs_F;
#   summary(mtest); ri; covariate, placebo-cutoff, donut, and bandwidth summaries; pow.
# Constructed variables:
#   y, x, d, Z  outcome, running variable, take-up, and covariate matrix pulled from df
#   h, b        main (h) and bias (b) bandwidths of the fuzzy fit, c(left, right)
#   hl, hr      left and right main bandwidths
#   inb         1 if the observation lies inside the fuzzy bandwidth
#   wgt         triangular kernel weight, 1 at CUT falling to 0 at the bandwidth edge
#   fs_F        in-bandwidth first-stage F (t^2 on 1[x >= CUT], HC1)
#   w           local-randomization window chosen by covariate balance
#   donut       1 if |x - CUT| > 1 (kept in the donut fit)
#
# RDD analysis template. Sections 1-7 ran end to end on simulated data on 2026-11-20 under
# R 4.6.1, rdrobust 4.1.1, rddensity 3.0, rdlocrand 3.0, and rdpower 3.0. Section 8 (rdmulti)
# is commented out and was not run. Suite home: rdpackages.github.io. Adapt the CONFIG block
# and run section by section. Do NOT trust rdrr.io for these packages (stale 2023 builds).
#
# rdrobust API facts older tutorials get wrong:
#   - `all=` was REMOVED from rdrobust() in 4.0.0; it now lives in summary(fit, all = TRUE)
#   - `data=` is new in 4.0.0 (bare column names allowed); covs= accepts a one-sided formula
#   - cluster= requires vce = "cr1"/"cr2"/"cr3" (other vce values auto-map with a warning)
#   - fit$bws is a 2 x 2 matrix (rows "h" and "b", columns "left" and "right"); index it by
#     name, because fit$bws[1] and fit$bws[2] are the left-side h and b only
#   - passing h without b sets b = h (rho = 1)
#   - stdvars defaults to TRUE in 4.1.1; state the version when comparing with a 4.0.0 run

## ---- CONFIG ----------------------------------------------------------------
df <- your_data              # replace
y  <- df$y                   # outcome
x  <- df$score               # running variable
d  <- df$takeup              # observed treatment (fuzzy designs only)
Z  <- as.matrix(df[, c("cov1", "cov2")])   # predetermined covariates
CUT <- 350                   # the cutoff
set.seed(94305)
# Which side of the cutoff does the institutional rule treat? rdrobust treats x >= c, so every
# hand-written comparison below is `x >= CUT` and never `x > CUT`. Check yours matches before
# running anything. The Mixtape (Cunningham, Causal Inference: The Remix, ch. 6) writes
# `df$dui = (df$bac1 > 0.08)` in its R code where its Stata code uses `bac1>=0.08`; this skill
# fixes the convention here because the strict inequality moves every observation sitting
# exactly on the cutoff to the control side, and a heaped score puts many of them there.

library(rdrobust); library(rddensity); library(rdlocrand); library(rdpower)

## ---- 1. Anatomy first ------------------------------------------------------
# Global p=4 fit is for VISUALIZATION ONLY, never estimation.
rdplot(y, x, c = CUT)
# Fuzzy pre-check: take-up against the score. Jumps AWAY from the official cutoff
# are the first disqualifying red flag (soft rule).
rdplot(d, x, c = CUT)
# Discrete scores (roughly <= 30 distinct values): no binning, plot mass-point means,
# and lead with the local-randomization branch (section 5).
length(unique(x))

## ---- 2. Sharp estimation (continuity framework) ----------------------------
# Consensus recipe: local linear (p=1 default), triangular kernel (default),
# MSE-optimal bandwidth (bwselect="mserd" default), robust bias-corrected CIs.
# y_i = a + tau*1[x_i >= CUT] + local linear in (x_i - CUT) by side + e_i; triangular
# kernel, MSE-optimal h; no FE; no clustering.
fit <- rdrobust(y, x, c = CUT)
summary(fit, all = TRUE)          # Conventional + Bias-Corrected + Robust rows
# The Robust row is NOT the HC-robust standard error from lm() or feols(vcov = "hc1"). It
# recenters the estimate on the bias-corrected value and widens the interval by the variance of
# the bias estimate itself. Never describe the two as the same thing in a table note.

# With covariates (precision only; the point estimate should barely move):
# Same equation plus Z_i'g (cov1, cov2) common to both sides; no clustering.
fit_cov <- rdrobust(y, x, c = CUT, covs = Z)
# With clustering (note the vce requirement in 4.0.0). NEVER put the running variable, or any
# bin or rounding of it, in cluster=: Kolesar and Rothe (2018) show that the confidence interval
# clustered on a discrete score can undercover. Cluster only on a real sampling or assignment
# unit (customer, store, market). The Mixtape (ch. 6) records the Lee (2008) and Lee and Card
# (2008) practice as historical; this skill bans it outright, and when you replicate or referee
# an older RD, expect to find it and take it out.
# Main local linear equation; cluster: df$cluster (CR2).
# fit_cl <- rdrobust(y, x, c = CUT, cluster = df$cluster, vce = "cr2")
# Robustness variants: p = 2, uniform kernel, CE-optimal bandwidth:
# y_i = a + tau*1[x_i >= CUT] + local quadratic in (x_i - CUT) by side + e_i; MSE-optimal h.
fit_p2 <- rdrobust(y, x, c = CUT, p = 2)
# Main local linear equation at the CER-optimal h; no clustering.
fit_ce <- rdrobust(y, x, c = CUT, bwselect = "cerrd")

## ---- 3. Fuzzy estimation and diagnostics -----------------------------------
# tau = jump in E[y | x] / jump in E[d | x] at CUT, each local linear by side; triangular
# kernel, MSE-optimal h; no FE; no clustering.
fzy <- rdrobust(y, x, c = CUT, fuzzy = d)
summary(fzy, all = TRUE)          # prints a first-stage block before the ratio
# First stage as its own sharp RD at the SAME bandwidths (CKT 2023 pattern). Rows "h" and "b"
# give c(left, right), so the indexing also holds under bwselect = "msetwo".
# d_i = a + tau_d * 1[x_i >= CUT] + b1 * (x_i - CUT) + b2 * 1[x_i >= CUT] * (x_i - CUT) + e_i,
# triangular kernel weights inside h, bias bandwidth b, no clustering.
h <- fzy$bws["h", ]; b <- fzy$bws["b", ]
fs <- rdrobust(d, x, c = CUT, h = h, b = b)
summary(fs)
# Weak-instrument check INSIDE the bandwidth, never full-sample. The package
# reports no F; the native strength measure is the first-stage z (fs output),
# z^2 ~ F for one instrument. The manual kernel-weighted F below is OUR addition,
# not from the guides. It uses an HC1 variance, since a weighted lm() t is homoskedastic.
hl <- h[["left"]]; hr <- h[["right"]]
inb <- (x < CUT & x >= CUT - hl) | (x >= CUT & x <= CUT + hr)
wgt <- ifelse(x >= CUT, pmax(0, 1 - (x - CUT) / hr), pmax(0, 1 - (CUT - x) / hl))  # triangular
# d_i = a + pi * 1[x_i >= CUT] + g1 * (x_i - CUT) + g2 * 1[x_i >= CUT] * (x_i - CUT) + e_i,
# weighted by wgt inside the bandwidth, HC1 variance, no clustering.
fs_lm <- lm(d ~ I(x >= CUT) * I(x - CUT), weights = wgt, subset = inb)
fs_t  <- lmtest::coeftest(fs_lm, vcov = sandwich::vcovHC(fs_lm, type = "HC1"))
fs_F  <- fs_t["I(x >= CUT)TRUE", "t value"]^2      # one instrument: F = t^2
fs_F
# A weak in-bandwidth first stage: report weak-identification-robust intervals from RD-native
# tools, not the fuzzy t. In the window, rdrandinf(fuzzy = list(d, "ar")) in section 5; in the
# continuity framework, the bias-aware sets of Noack and Rothe (2024).
# ITT effects on take-up and outcome are reported ALONGSIDE the fuzzy ratio, always.

## ---- 4. Manipulation testing -----------------------------------------------
# Density test (jackknife vce per the applied guide) + built-in binomial table
# (bino = TRUE default in rddensity 3.0; binoP = 0.5 null, 10 nested windows).
# H0: f(CUT-) = f(CUT+), density of x continuous at CUT; local-polynomial density by side.
mtest <- rddensity(X = x, c = CUT, vce = "jackknife")
summary(mtest)
rdplotdensity(mtest, X = x)
# Manual binomial route on the chosen local-randomization window (guide's pattern):
# binom.test(sum(x >= CUT & inwin), sum(inwin), 1/2)
# Keep windows narrow: a trending density fails the constant-probability null
# mechanically, which is not evidence of sorting.

## ---- 5. Local randomization branch -----------------------------------------
# Window by nested covariate balance: loose threshold level = 0.15 (default),
# minimum ~10 obs per side, no multiplicity correction (over-rejection only
# shrinks the window). R = running variable, X = covariate matrix.
# Window [CUT - w_left, CUT + w_right]: largest nested window in which every column of Z
# balances (p > 0.15).
w <- rdwinselect(R = x, X = Z, cutoff = CUT, reps = 1000, seed = 50)
# Fisherian inference in the selected window (exact under the sharp null):
# Inside the window: sharp null y_i(1) = y_i(0) for all i; difference-in-means statistic,
# randomization p-value.
ri <- rdrandinf(Y = y, R = x, cutoff = CUT, wl = w$w_left, wr = w$w_right,
                reps = 1000, seed = 50)
# Fuzzy local randomization. The documented form is fuzzy = list(treatment, statistic). The
# default statistic "ar" (Anderson-Rubin) is robust to a weak first stage; "tsls" relies on a
# large-sample approximation, so the exact-under-the-sharp-null framing does not carry over.
# Inside the window: H0 y_i(d) = y_i(0) + tau0*d, d instrumented by 1[x >= CUT]; AR statistic.
# rdrandinf(Y = y, R = x, cutoff = CUT, wl = w$w_left, wr = w$w_right,
#           fuzzy = list(d, "ar"))
# Window sensitivity: rdsensitivity(Y = y, R = x, cutoff = CUT, wlist = ..., tlist = ...)

## ---- 6. Falsification battery ----------------------------------------------
# 6a. Covariate / placebo-outcome balance: full RD machinery per covariate,
#     FRESH MSE-optimal bandwidth each time (do not reuse the outcome bandwidth).
for (j in seq_len(ncol(Z))) {
  cat("--", colnames(Z)[j], "--\n")
  # Z_ij = a + tau*1[x_i >= CUT] + local linear in (x_i - CUT) by side + e_i; fresh h.
  print(summary(rdrobust(Z[, j], x, c = CUT)))
}
# 6b. Placebo cutoffs: one side of the true cutoff at a time, so real treatment
#     effects cannot contaminate the placebo. The +/-50 offset is scaled to the
#     CUT = 350 example; adapt it to your score's scale.
# y_i = a + tau*1[x_i >= C'] + local linear in (x_i - C') by side + e_i, C' = CUT +/- 50,
# one side of CUT only; fresh MSE-optimal h; no clustering.
summary(rdrobust(y[x >= CUT], x[x >= CUT], c = CUT + 50))
summary(rdrobust(y[x < CUT],  x[x < CUT],  c = CUT - 50))
# 6c. Donut hole: drop cutoff-adjacent observations, KEEP the original bandwidths.
donut <- abs(x - CUT) > 1     # tune the radius to the score's granularity
# y_i = a + tau * 1[x_i >= CUT] + local linear in (x_i - CUT) by side + e_i, donut sample,
# main fit's h and b by side, triangular kernel, no clustering.
summary(rdrobust(y[donut], x[donut], c = CUT, h = fit$bws["h", ], b = fit$bws["b", ]))
# 6d. Bandwidth sensitivity: instability at or below the MSE-optimal h is the
#     warning sign; degradation far above it is expected by construction.
#     Scale b with h so rho = b/h stays at the main fit's value; passing h alone
#     sets b = h (rho = 1) and mixes a bandwidth change with a rho change.
# y_i = a + tau * 1[x_i >= CUT] + local linear in (x_i - CUT) by side + e_i, h and b scaled
# by k from the main fit, triangular kernel, no clustering.
for (k in c(0.75, 1, 1.25, 1.5)) {
  print(summary(rdrobust(y, x, c = CUT, h = k * fit$bws["h", ], b = k * fit$bws["b", ])))
}

## ---- 7. Power and MDE (report with any null result) ------------------------
# R functions are rdpower()/rdsampsi()/rdmde(); rdpow is the Stata name.
# data = two columns, outcome then running variable.
# Power of the robust bias-corrected test of H0: tau = 0 when tau = 5, at the MSE-optimal h.
pow <- rdpower(data = cbind(y, x), cutoff = CUT, tau = 5)   # tau in outcome units
# Ex-ante design: rdsampsi(data = cbind(y, x), cutoff = CUT, tau = 5)

## ---- 8. Multiple cutoffs (tiered programs) ----------------------------------
# library(rdmulti)
# cvec <- df$tier_cutoff                       # observation-level cutoff values
# Per cutoff c: the main local linear RD at c; pooled = weighted average across cutoffs.
# rdmc(Y = y, X = x, C = cvec)                 # per-cutoff + pooled estimands

## ---- Session ----------------------------------------------------------------
# Pin: rdrobust >= 4.1.1 (named bws rows; stdvars = TRUE default), rddensity >= 3.0
# (built-in binomial table), rdlocrand >= 3.0 (vce = "HC3" default for p > 0), rdpower 3.0.
sessionInfo()
