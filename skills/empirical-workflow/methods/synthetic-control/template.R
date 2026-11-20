# Purpose: effect of an intervention at T0 on one treated unit's y by canonical SC with
#   placebo inference, then SDID, augmented SC, factor-model, and prediction-interval checks.
# Inputs: `your_panel`, long and balanced: unit, year, y, treated (1 for TREATED after T0),
#   income, price; TREATED, T0 (last pre-period), PRE (pre-period years).
# Outputs: balance table, plot_trends, unit and predictor weights; placebo plots and
#   grab_significance(); back trends; LOO counterfactuals; tau_sdid with placebo SE,
#   tau_sc, tau_did; summary(asyn); fout gap plot; scplot(pin).
# Constructed variables:
#   out                      tidysynth fit with in-space placebos
#   back                     backdated fit (i_time = 1980, data through T0)
#   w, loo                   donor weights; refit leaving out one positive-weight donor
#   panel, setup             synthdid input frame and its Y matrix, N0, T0
#   tau_sdid, tau_sc, tau_did  SDID, SC, and DiD estimates on the same matrices
#   df_as, asyn              df with unit renamed to state; augmented SC fit
#   fout                     interactive fixed-effects (fect) fit
#   sd_, est, pin            scpi data object, SC weights fit, prediction intervals
#
# Synthetic-control analysis template. Every call signature verified against package
# documentation on 2026-07-28 (tidysynth 0.2.1, Synth 1.1-10, SCtools 0.3.3.1, scpi 4.0.1,
# pensynth 0.8.2, gsynth 1.4.0, fect 2.4.5, CausalImpact 1.4.1, all CRAN; synthdid 0.0.9,
# augsynth 0.2.0, scinference 0.0.0.9000 from GitHub, not on CRAN). Sections 2-5 and 7-10
# were run on a simulated panel on 2026-11-20 under R 4.6.1 (augsynth @ 7e70072); the
# commented SCtools, scinference, and CausalImpact calls were checked against their source
# on that date but not run. Adapt the CONFIG block and run section by section.
#
# API traps older tutorials get wrong:
#   - tidysynth ipop tuning args are snake_case (margin_ipop/sigf_ipop/bound_ipop); the
#     package's OWN examples use Margin.ipop etc., which fall into ... and are SILENTLY
#     IGNORED (defaults run instead). Synth uses the dot-case names; opposite conventions.
#   - augsynth's current signature is augsynth(form, unit, time, data, t_int = NULL); the
#     repo README still shows the old positional order. Pass data= and t_int= by name.
#   - synthdid: with a single treated unit, vcov method = "placebo" is the only valid one.
#   - gsynth's estimator default is now "gsynth"; estimator = "ife" means IFE-with-EM.
#   - fect flags are camelCase (placeboTest) but their periods dot-case (placebo.period).
#   - scpi's w.constr is a list (list(name = "simplex")), solver default is CLARABEL.

## ---- CONFIG ----------------------------------------------------------------
df <- your_panel             # long panel: unit, year, y, covariates; balanced
TREATED <- "California"      # treated unit
T0      <- 1988              # i_time is the last pre-period; tidysynth puts it in the pre-fit window
PRE     <- 1970:1988         # pre-period window
set.seed(94305)

## ---- 1. Feasibility gate, before any estimation ------------------------------
# Plot the treated unit against the raw donor mean over the full pre-period. If the
# donor mean tracks the treated unit, did may suffice; if it diverges pre-treatment,
# SC territory. Also check: co-movement, effect size vs outcome volatility, donor
# count (p floor is 1/(J+1)), anticipation (shift T0 to announcement if needed).
# Donor discipline: drop donors with their own interventions, big idiosyncratic
# shocks, or spillover exposure BEFORE fitting, and record why.

## ---- 2. Canonical SC (tidysynth) --------------------------------------------
library(tidysynth)
# tau_t = Y_1t - sum_j w_j Y_jt, t > T0; w >= 0, sum w = 1, w minimizes the V-weighted
# predictor distance over PRE; every donor refit as a placebo.
out <- df |>
  synthetic_control(outcome = y, unit = unit, time = year,
                    i_unit = TREATED, i_time = T0,
                    generate_placebos = TRUE) |>
  generate_predictor(time_window = PRE,
                     income  = mean(income,  na.rm = TRUE),
                     price   = mean(price,   na.rm = TRUE)) |>
  generate_predictor(time_window = 1975, y_1975 = y) |>   # lagged-outcome predictors
  # ipop values copied from the tidysynth worked example, not a recommendation;
  # the optimizer defaults are usually fine.
  generate_weights(optimization_window = PRE,
                   margin_ipop = .02, sigf_ipop = 7, bound_ipop = 6) |>  # snake_case!
  generate_control()
# The entry gate: pre-period fit table and trajectory plot. Visible gaps = stop
# (tighten pool, change predictors/transformation, bias-correct, or move to SDID).
out |> grab_balance_table()
out |> plot_trends(time_window = 1970:2000)
out |> grab_unit_weights()          # name the donors; sparsity is a feature
out |> grab_predictor_weights()     # V; show robustness to reasonable alternatives

## ---- 3. Permutation inference (in-space placebos) ----------------------------
# Namespace the call: SCtools (section 6) masks plot_placebos with a version that has no prune.
out |> tidysynth::plot_placebos()              # prune = TRUE drops placebos with pre-RMSPE > 2x treated
out |> tidysynth::plot_placebos(prune = FALSE) # report the unpruned spaghetti too
out |> plot_mspe_ratio()
out |> grab_significance()          # post/pre MSPE ratio, rank, fishers_exact_pvalue
# The p floor is 1/(J+1): with fewer than 20 donors, p < .05 is unreachable; say so
# and lean on magnitude plus the placebo distribution. One-sided variants (positive
# or negative parts of the gaps) add power in small pools; compute from
# grab_synthetic_control(placebo = TRUE) if needed.

## ---- 4. In-time placebo (backdating) -----------------------------------------
# Re-run with the intervention moved back and post-T0 data EXCLUDED. Pass = no gap
# opens in the fake post-period AND the real gap still opens at T0. A pre-gap
# estimates the bias's size and direction. Caveat: assumes strict exogeneity;
# misleading under selection on recent shocks (Arkhangelsky-Hirshberg).
# Same SC estimand with a fake intervention at 1980, fit on 1970:1980, data through T0.
back <- df |> dplyr::filter(year <= T0) |>
  synthetic_control(outcome = y, unit = unit, time = year,
                    i_unit = TREATED, i_time = 1980, generate_placebos = FALSE) |>
  generate_predictor(time_window = 1970:1980,
                     income = mean(income, na.rm = TRUE)) |>
  generate_weights(optimization_window = 1970:1980) |>
  generate_control()
back |> plot_trends()

## ---- 5. Leave-one-out on positive-weight donors ------------------------------
w <- out |> grab_unit_weights()
# > 0.01 is a materiality floor, not a numerical-zero guard: it drops donors whose weight is
# genuinely positive but under 1%. Use > 0 when the donor pool is small or the weights are
# spread thin, since a 0.5% donor is then still worth leaving out.
for (dnr in w$unit[w$weight > 0.01]) {
  # Same SC estimand over PRE without donor dnr.
  loo <- df |> dplyr::filter(unit != dnr) |>
    synthetic_control(outcome = y, unit = unit, time = year,
                      i_unit = TREATED, i_time = T0, generate_placebos = FALSE) |>
    generate_predictor(time_window = PRE, income = mean(income, na.rm = TRUE)) |>
    generate_weights(optimization_window = PRE) |>
    generate_control()
  # collect and overlay the counterfactuals; the conclusion must not hinge on one donor
}
# Same refit pattern for predictor-set, V, and tightened-donor-pool robustness.

## ---- 6. Classic route (Synth + SCtools), if a coauthor wants it --------------
# library(Synth); library(SCtools)
# dp  <- dataprep(foo = as.data.frame(df), predictors = c("income", "price"),
#                 special.predictors = list(list("y", 1975, "mean")),
#                 dependent = "y", unit.variable = "unit_num",       # must be numeric
#                 unit.names.variable = "unit", time.variable = "year",
#                 treatment.identifier = 3, controls.identifier = c(1:2, 4:39),
#                 time.predictors.prior = PRE, time.optimize.ssr = PRE,
#                 time.plot = 1970:2000)                             # extend past T0!
# Same SC estimand: w and V chosen by synth() on the dataprep predictors over PRE.
# fit <- synth(data.prep.obj = dp)          # dot-case Margin.ipop HERE (not tidysynth)
# synth.tab(synth.res = fit, dataprep.res = dp)
# tdf <- generate.placebos(dp, fit, strategy = "multisession")       # not "multiprocess"
# SCtools::plot_placebos(tdf); mspe.test(tdf)$p.val

## ---- 7. Synthetic DiD (level gaps, stable-bias assumption) -------------------
# devtools::install_github("synth-inference/synthdid")   # not on CRAN
library(synthdid)
panel <- as.data.frame(df[, c("unit", "year", "y", "treated")])
setup <- panel.matrices(panel, unit = "unit", time = "year",
                        outcome = "y", treatment = "treated")   # names, not positions
# SDID: tau from y_it = a_i + b_t + tau*treated_it + e_it, weighted by donor weights omega
# and pre-period weights lambda; FE: unit, year; SE: placebo (one treated unit).
tau_sdid <- synthdid_estimate(setup$Y, setup$N0, setup$T0)
sqrt(vcov(tau_sdid, method = "placebo"))    # single treated unit: placebo is the ONLY option
# Reporting discipline: two weight figures, not one. synthdid_plot() draws the time
# weights lambda as a ribbon under the trajectories (lambda.plot.scale sets their
# height, default 3), so readers see which pre-years carry the counterfactual;
# synthdid_units_plot() shows which donors do. plot(tau_sdid) dispatches to
# synthdid_plot(). Both default to se.method = "jackknife", invalid with one treated
# unit, so pass "placebo". Signatures read off the synthdid GitHub source (master),
# NOT the pinned 0.0.9 build: not API-verified.
synthdid_plot(tau_sdid, lambda.plot.scale = 3, se.method = "placebo")
synthdid_units_plot(tau_sdid, se.method = "placebo")
# The SDID intercept means the treated and synthetic series will NOT overlay, so the
# visual pre-fit check canonical SC leans on is weaker here, with no accepted
# substitute yet. overlay = 1 subtracts the DiD-style level adjustment so parallelness
# is readable; it is a plotting aid, not the missing test.
synthdid_plot(tau_sdid, overlay = 1)
# The SC-DID-SDID trio on one panel is itself a diagnostic (divergence = the
# additive or convex restriction is doing work):
# SC: omega only, no unit intercept; DiD: uniform weights, unit and year FE.
tau_sc  <- sc_estimate(setup$Y, setup$N0, setup$T0)
tau_did <- did_estimate(setup$Y, setup$N0, setup$T0)
# Requires block adoption on a balanced panel; staggered adoption -> multisynth/fect,
# or staggered SDID (Arkhangelsky et al. 2021 appendix; Clarke, Pailanir, Athey, and
# Imbens 2024 sec 2.3; Porreca 2022), which has no CRAN package: Porreca's code is at
# github.com/zachporreca/staggered_adoption_synthdid.

## ---- 8. Augmented SC (imperfect fit that must stay in) -----------------------
# devtools::install_github("ebenmichael/augsynth")       # not on CRAN
library(augsynth)
# augsynth's single-treated path fails ("Column `1` doesn't exist") when the unit column
# is literally named `unit`, so rename it first.
df_as <- dplyr::rename(df, state = unit)
# tau_t = Y_1t - [sum_j w_j Y_jt + (m_1t - sum_j w_j m_jt)], m = ridge outcome model fit on
# pre-period y, w >= 0, sum w = 1; treatment `treated`; no FE (fixedeff = FALSE).
asyn <- augsynth(y ~ treated, unit = state, time = year, data = df_as,
                 progfunc = "ridge", scm = TRUE)   # t_int inferred; pass by name if set
summary(asyn)                                      # conformal inference by default
plot(asyn)
# plot() takes inf_type to switch inference: "conformal" (default), "jackknife+",
# "jackknife", "permutation", "permutation_rstat", "None". plot_type = "cv" draws the
# cross-validation MSE over the ridge lambda; the older cv = TRUE spelling just forces
# plot_type = "cv" and is kept for backwards compatibility.
plot(asyn, inf_type = "jackknife+")
plot(asyn, plot_type = "cv")
# Report raw SC and augmented side by side; a large augmentation term means the
# convex weights alone could not match, which is information, not decoration.
# Staggered many-treated (plot() needs ggrepel, which augsynth only suggests):
# Staggered: average of per-unit SC gaps, partially pooled weights; n_leads post-periods.
# msyn <- multisynth(y ~ treated, unit = state, time = year, data = df_as, n_leads = 10)
# plot(msyn, levels = "Average")
# Disaggregated units / penalized SC: pensynth::cv_pensynth(X1, X0, Z1, Z0)
# (units in COLUMNS, Synth orientation; Z1/Z0 hold-out outcomes required).

## ---- 9. Factor-model / matrix-completion robustness (fect) -------------------
library(fect)
# nboots = 200 in both calls is a quick-run value; raise to 2000 or more for publication.
# r = c(0, 5) is the CV search range for the number of latent factors, min then max. 5 is
# fect's own default ceiling, so this is not a reduced quick-run setting. Read fout$r.cv
# afterwards: if the selected count comes back at 5 the ceiling bound the search, so raise
# the max and refit. The default cv.rule = "1se" can pick fewer factors than the
# minimum-MSPE count, so report cv.rule and check r.cv under cv.rule = "min" too.
# vartype = "bootstrap" is fect's nonparametric bootstrap over units, not the parametric
# bootstrap whose coverage Li and Sonnier (2023) find biased.
# y_it = tau * treated_it + beta * income_it + alpha_i + xi_t + lambda_i' f_t + e_it
# (unit and time FE, r latent factors by CV); SEs from a bootstrap over units.
fout <- fect(y ~ treated + income, data = df, index = c("unit", "year"),
             method = "ife", CV = TRUE, r = c(0, 5),
             se = TRUE, vartype = "bootstrap", nboots = 200)
plot(fout, type = "gap")
# Same equation, alpha_i + xi_t + L_it with L low rank by nuclear-norm penalty (CV);
# bootstrap SEs over units.
fect(y ~ treated + income, data = df, index = c("unit", "year"),
     method = "mc", CV = TRUE, se = TRUE, nboots = 200)   # nuclear-norm route
# Built-in falsification: placeboTest = TRUE, placebo.period = c(-2, 0);
# carryoverTest = TRUE, carryover.period = c(1, 2). (camelCase flag, dot-case period)
# fect method = "gsynth" reproduces gsynth (Xu 2017) inside fect; standalone gsynth
# 1.4.0 remains fine, but note its force default is "unit" vs fect's "two-way".

## ---- 10. Prediction intervals (scpi) -----------------------------------------
library(scpi)
sd_ <- scdata(df = as.data.frame(df), id.var = "unit", time.var = "year",
              outcome.var = "y", period.pre = PRE, period.post = 1989:2000,
              unit.tr = TREATED, unit.co = setdiff(unique(df$unit), TREATED))
# tau_t = Y_1t - sum_j w_j Y_jt, t in 1989:2000; w on the simplex, fit on PRE outcomes.
est <- scest(sd_, w.constr = list(name = "simplex"))     # list, not a string
# sims = 200 is a quick-run value; raise to 2000 or more for publication.
# Same weights; prediction intervals for tau_t from in-sample (w) and out-of-sample (u)
# uncertainty, Gaussian u, misspecification allowed.
pin <- scpi(sd_, w.constr = list(name = "simplex"), sims = 200,
            e.method = "gaussian", u.missp = TRUE)
scplot(pin)
# Conformal alternative (Chernozhukov-Wuthrich-Zhu):
# devtools::install_github("kwuthrich/scinference")  # research code, pin the commit
# library(scinference)   # Y1: treated series; Y0: T x J donor matrix
# Conformal: H0 tau_t = theta for t > T0 tested by permuting SC residuals over time.
# scinference(Y1, Y0, T1 = 12, T0 = length(PRE),
#             inference_method = "conformal", estimation_method = "sc",  # underscores
#             ci = TRUE, ci_grid = seq(-50, 50, 0.5))
# Default alpha is 0.10. CIs need ci = TRUE (default FALSE, which returns lb and ub as NA)
# and a ci_grid in outcome units.

## ---- 11. CausalImpact, as comparison point only ------------------------------
# BSTS counterfactual from the treated unit's own series plus covariates; no donor
# weights, so this skill's donor discipline does not apply, and covariates must be
# unaffected by the intervention. Response must be the FIRST column.
# library(CausalImpact); library(zoo)
# tau_t = y_t - y_t(0), y_t(0) from a BSTS model of y on x1, x2 fit on the pre-period.
# ci <- CausalImpact(zoo(cbind(y_treated, x1, x2), years),
#                    pre.period = c(1970, 1988), post.period = c(1989, 2000))
# plot(ci); summary(ci, "report")

## ---- Session ----------------------------------------------------------------
# Pin: tidysynth 0.2.1 (snake_case ipop args), synthdid 0.0.9 @ 70c1ce3, augsynth
# 0.2.0 @ 7e70072 (t_int after data), scinference @ 567c688, fect >= 2.4.5 (no
# bspline; camelCase test flags), gsynth >= 1.4.0 (estimator default "gsynth"),
# scpi >= 4.0.1 (CLARABEL, list-valued w.constr).
sessionInfo()
