# Purpose: reference DiD pipeline for a staggered-adoption panel: Callaway-Sant'Anna
#   group-time ATTs and aggregations, HonestDiD sensitivity, pretest power, TWFE and
#   Sun-Abraham cross-checks, divergence diagnostics, imputation, the efficient
#   random-timing estimator, dCDH on-off treatments, doubly robust triple differences,
#   covariate balance, few-cluster inference, and functional-form and nonlinear checks.
# Inputs: data frame `df` (CONFIG), one row per unit-period, with the columns named in
#   CONFIG and described under "Data expectations" below.
# Outputs (R objects, printed or plotted; nothing is written to disk):
#   atts, es, att, cal, es_bal  ATT(g,t) and their dynamic, group, calendar, and
#                               balanced-event-time aggregations
#   orig_ci, hd_rm, hd_sm       HonestDiD original CI and relative-magnitude and smoothness
#                               sensitivity tables for the e = 0 effect
#   pt                          pretest power against the slope with 50% power
#   twfe, sa                    TWFE and Sun-Abraham fits
#   bd, tw                      Goodman-Bacon 2x2 weights and dCDH TWFE weights
#   imp, st, dcdh, ddd_es       imputation, staggered, did_multiplegt_dyn, and DDD event study
#   att1, S0, f2        two-period contrast, bias scale, and squared ratio behind section 3c
#   bc, bx              ATT with a bad control, and the effect of treatment on that covariate
#   dose_lev, dose_slp, dose_crv  continuous dose: level and response event studies, curves
#   nd_lev, nd_chg              normalized differences by covariate (levels, pre-period changes)
#   sc, G_sc, wcr, wcr33, vc2   CV3 jackknife, cluster count, WCR bootstraps, CR2 vcov
#   top10_share, ppml, logols, vshift, nl, es_nl, ll, es_idx
#                               concentration, PPML, log OLS, variance-shift, and etwfe fits
# Constructed variables:
#   treat               1 from first_treated on for treated units, 0 otherwise
#   first_treated_sunab cohort with never-treated recoded to 10000 for fixest::sunab
#   g_inf               cohort with never-treated recoded to Inf for staggered
#   e2                  squared log-OLS residual (11c, Y > 0 rows)
#
# DiD analysis template.
# Verified end to end on simulated data on 2026-11-20 (R 4.6.1; did 2.5.1, HonestDiD 0.2.8, didimputation 0.5.1, DIDmultiplegtDYN 2.4.0, polars 2.0.0, triplediff 0.2.4, summclust 0.7.0, fwildclusterboot 0.14.3).
# Sections 3c, 8d, and 8e were added and run on simulated data on 2026-12-23 (contdid 0.1.3,
# ptetools 1.1.0, badcontrols 1.1.0).
# Other call signatures were verified on 2026-07-28 (versions noted
# per section). Adapt the column names in the CONFIG block and run section by section.
#
# Data expectations: long panel with one row per unit-period.
#   unit          unit id
#   period        integer time (consecutive)
#   first_treated integer cohort = first treated period, coded 0 for never-treated
#                 (the did/didimputation convention; sections recode where a package
#                 differs: staggered wants Inf, fixest::sunab wants any out-of-range value.
#                 Recycling one coding across packages silently misclassifies units.)
#   y             outcome
#   cluster       level at which treatment is independently assigned
#   eligible      section 8c only: 1 for the subgroup eligible for treatment, 0 otherwise
#   dose          section 8d only: the unit's dose, constant across all its periods
#   treat         derived below (section 5): post-adoption indicator, 1 from first_treated
#                 on for treated units, 0 always for never-treated (first_treated == 0)

## ---- CONFIG ----------------------------------------------------------------
YNAME <- "y"; TNAME <- "period"; IDNAME <- "unit"; GNAME <- "first_treated"
CLUSTER <- "cluster"
PNAME <- "eligible"          # triple differences only (section 8c): 1 = eligible subgroup
DNAME <- "dose"              # continuous dose only (section 8d): constant within unit
BADX <- "x_post"; WNAME <- "w"  # section 8e only: covariate affected by treatment, its confounder
XFORMLA <- NULL              # e.g. ~ x1 + x2 for conditional PT; NULL = unconditional
BALVARS <- all.vars(XFORMLA) # covariates for the balance table (section 9)
df <- your_data              # replace
set.seed(94305)
stopifnot(all(c(YNAME, TNAME, IDNAME, GNAME, CLUSTER, BALVARS) %in% names(df)),
          !anyDuplicated(df[c(IDNAME, TNAME)]), !anyNA(df[[GNAME]]))

## ---- 0. Packages -----------------------------------------------------------
# CRAN: did (2.5.x), HonestDiD (0.2.8), didimputation (0.5.x), TwoWayFEWeights (2.1.x),
#       bacondecomp (0.1.1), fixest, staggered (1.2.x), DIDmultiplegtDYN (2.4.x),
#       triplediff (0.2.x), DRDID (>= 1.4.0, called by did), contdid (>= 0.1.3) with
#       ptetools (>= 1.1.0), badcontrols (>= 1.1.0)
# GitHub only (not on CRAN): pretrends -> devtools::install_github("jonathandroth/pretrends")
library(did); library(HonestDiD); library(fixest)

## ---- 1. Group-time ATTs (Callaway-Sant'Anna) -------------------------------
# base_period = "universal" gives long differences: every event-study coefficient is measured
# against a fixed t = -1, which is what OLS event studies do and what readers expect. The
# alternative, a rolling baseline, produces short gaps, a different quantity (Roth 2026).
# Stata equivalent: csdid 2.0.0 defaults to the universal base period; on csdid 1.8x pass
# long2. The csdid2 default is unverified.
# The HonestDiD block in section 3 also requires it and stops otherwise.
# control_group states the PT variant you impose:
# "notyettreated" = PT-NYT (default here), "nevertreated" = PT-Nev.
# ATT(g,t) = E[y_t - y_{g-1} | G = g] - E[y_t - y_{g-1} | not yet treated at t], doubly
# robust on XFORMLA; outcome YNAME, treatment cohort GNAME, unit IDNAME; clustered by CLUSTER.
atts <- att_gt(
  yname = YNAME, tname = TNAME, idname = IDNAME, gname = GNAME,
  xformla = XFORMLA, data = df,
  control_group = "notyettreated",
  est_method = "dr",                 # "dr" | "ipw" | "reg"
  clustervars = CLUSTER,
  base_period = "universal",
  anticipation = 0,                  # k > 0 moves the baseline to g - 1 - k
  allow_unbalanced_panel = FALSE,    # drops units with any missing period; TRUE keeps them
  panel = TRUE,                      # FALSE for repeated cross-sections
  weightsname = NULL                 # population or sampling weights; NULL = unit-weighted
)
summary(atts)

## ---- 2. Aggregations -------------------------------------------------------
# aggte's default type is "group"; event studies need type = "dynamic" explicitly.
# cband = TRUE gives simultaneous (uniform) bands via multiplier bootstrap.
# +/-15 is AAFP's window for a 41-period panel; set min_e/max_e from your own q and m.
es  <- aggte(atts, type = "dynamic", min_e = -15, max_e = 15, cband = TRUE)
att <- aggte(atts, type = "group")
# Calendar-time aggregation, ATT(t): the target when the question is about a specific period
# (a season, a platform change, a macro shock). Simple, group, calendar, and dynamic are four
# different parameters built from the same ATT(g,t), never robustness checks for one another.
cal <- aggte(atts, type = "calendar", cband = TRUE)
ggdid(es)
# Composition check: balanced-in-event-time aggregation (units observed over the window)
# balance_e = 5 is a placeholder; set it to the horizon you report. With gaps in the time grid,
# did 2.5.1 does not keep the cohorts fixed here; aggregate over a fixed cohort set instead.
es_bal <- aggte(atts, type = "dynamic", balance_e = 5, cband = TRUE)

## ---- 3. Honest sensitivity (Rambachan-Roth) --------------------------------
# Run for every event study: this family's own hardening of the canon's best-practice
# endorsement (did/prompt.md).
# The extraction below follows the AGGTEobj adapter in the HonestDiD README
# (github.com/asheshrambachan/HonestDiD, "staggered timing" section, fetched 2026-07-28),
# written out inline. It needs a dynamic aggregation on a universal base period with
# consecutive event times and -1 as the reference period.
stopifnot(es$type == "dynamic", es$DIDparams$base_period == "universal",
          all(diff(es$egt) == 1), any(es$egt == -1))
inf_es <- es$inf.function$dynamic.inf.func.e
V_es   <- t(inf_es) %*% inf_es / nrow(inf_es) / nrow(inf_es)
ref    <- which(es$egt == -1)
V_hd   <- V_es[-ref, -ref]          # drop the normalized reference period
b_hd   <- es$att.egt[-ref]
t_hd   <- es$egt[-ref]
npre   <- sum(t_hd < -1)
npost  <- length(b_hd) - npre
l_e0   <- basisVector(index = 1, size = npost)   # target: the effect at e = 0
orig_ci <- constructOriginalCS(betahat = b_hd, sigma = V_hd, numPrePeriods = npre,
                               numPostPeriods = npost, l_vec = l_e0)

# 3a. Relative magnitudes: post violations bounded by Mbar x the largest pre violation.
#     Report the breakdown Mbar at which the conclusion dies, and read it economically.
#     Widen Mbarvec until the breakdown Mbar sits inside the grid; a capped grid cannot
#     locate the breakdown this skill requires reporting.
hd_rm <- createSensitivityResults_relativeMagnitudes(
  betahat = b_hd, sigma = V_hd, numPrePeriods = npre, numPostPeriods = npost,
  l_vec = l_e0, gridPoints = 100, Mbarvec = seq(0.5, 3, by = 0.5))
createSensitivityPlot_relativeMagnitudes(hd_rm, orig_ci)

# 3b. Smoothness: violations bounded by M deviations from a linear extrapolation of the
#     pre-trend. Binds when the worry is a smoothly evolving confound (secular trend);
#     relative magnitudes binds when the worry is shocks like those seen pre-treatment.
hd_sm <- createSensitivityResults(
  betahat = b_hd, sigma = V_hd, numPrePeriods = npre, numPostPeriods = npost,
  l_vec = l_e0, Mvec = seq(0, 0.05, by = 0.01))   # scale M to your outcome units
createSensitivityPlot(hd_sm, orig_ci)

# 3c. Robustness values for one two-period contrast (Wang, Sant'Anna, Chernozhukov, and Cinelli
#     2026). Use when there is no usable pre-period or the objection is an omitted confounder.
#     Cohort G1 against units untreated through T1 (as in section 1), G1 - 1 to T1. Bias bound:
#     |bias| <= sqrt(R2_trend) * sqrt(R2_sel / (1 - R2_sel)) * S0, both R2 among the untreated.
#     Point values: they ignore sampling error (dml.sensemakr gives confidence-bound versions).
G1 <- min(df[[GNAME]][df[[GNAME]] > 0]); T1 <- G1   # placeholders: choose the contrast you report
pre <- df[df[[TNAME]] == G1 - 1 & (df[[GNAME]] %in% c(0, G1) | df[[GNAME]] > T1), ]
post <- df[df[[TNAME]] == T1, ]
pre$dY  <- post[[YNAME]][match(pre[[IDNAME]], post[[IDNAME]])] - pre[[YNAME]]
pre <- pre[!is.na(pre$dY), ]
pre$D1  <- as.integer(pre[[GNAME]] == G1)
rhs     <- if (is.null(XFORMLA)) "1" else paste(attr(terms(XFORMLA), "term.labels"), collapse = " + ")
# Untreated trend E[dY | X, D = 0] and treatment odds P(D = 1 | X) / P(D = 0 | X), linear and logit.
g0   <- predict(lm(as.formula(paste("dY ~", rhs)), data = pre, subset = D1 == 0), newdata = pre)
pX   <- predict(glm(as.formula(paste("D1 ~", rhs)), data = pre, family = binomial), type = "response")
odds <- (pX / (1 - pX)) / (mean(pre$D1) / (1 - mean(pre$D1)))
att1 <- mean((pre$dY - g0)[pre$D1 == 1])
S0   <- sqrt(mean((pre$dY - g0)[pre$D1 == 0]^2) * mean(odds[pre$D1 == 0]^2))
f2   <- (att1 / S0)^2
c(att = att1, robustness_value = (sqrt(f2^2 + 4 * f2) - f2) / 2, extreme_robustness_value = f2 / (1 + f2))

## ---- 4. Pre-test power (pretrends, GitHub) ---------------------------------
# Power of the pre-test against a violation you consider economically relevant.
# Uses the event-study coefficients and covariance extracted in section 3.
library(pretrends)
slope50 <- slope_for_power(sigma = V_hd, targetPower = 0.5,
                           tVec = t_hd, referencePeriod = -1)
pt <- pretrends(betahat = b_hd, sigma = V_hd, tVec = t_hd,
                referencePeriod = -1,
                deltatrue = slope50 * (t_hd - (-1)))
pt$df_power       # power, Bayes factor, likelihood ratio
pt$event_plot_pretest

## ---- 5. TWFE alongside, and Sun-Abraham cross-check ------------------------
# Post-treatment indicator for the TWFE, bacon, and twowayfeweights calls. Never-treated
# units (GNAME == 0) must stay 0: without the != 0 guard, TNAME >= 0 would mark them
# treated everywhere, the same cohort-recoding trap flagged for sunab below.
df$treat <- as.integer(df[[GNAME]] != 0 & df[[TNAME]] >= df[[GNAME]])
stopifnot(all(df$treat[df[[GNAME]] == 0] == 0))
# y_it = a_i + l_t + b * treat_it + e_it; unit and period FE; clustered by CLUSTER.
twfe <- feols(as.formula(paste(YNAME, "~ treat |", IDNAME, "+", TNAME)),
              data = df, cluster = df[[CLUSTER]])
# sunab treats any cohort value outside the observed periods as never-treated;
# recode 0 -> 10000 (do NOT feed the did-style 0, it would read as an early cohort).
# Read the cross-check for what it is: Sun-Abraham's cohort 2x2s use the last-treated cohort or
# never-treated, never the not-yet-treated, so against the CS-NYT fit in section 1 this compares
# two assumptions on one dataset. Neither agreement nor divergence is a robustness result.
df$first_treated_sunab <- ifelse(df[[GNAME]] == 0, 10000, df[[GNAME]])
# y_it = a_i + l_t + sum_{g, e != -1} b_ge 1{G_i = g} 1{t - g = e} + e_it, aggregated to
# event time with cohort-share weights; unit and period FE; clustered by CLUSTER.
sa <- feols(as.formula(paste(YNAME, "~ sunab(first_treated_sunab,", TNAME, ") |",
                             IDNAME, "+", TNAME)),
            data = df, cluster = df[[CLUSTER]])

## ---- 6. Divergence diagnostics (run when TWFE and CS disagree) -------------
# These two report opposite-looking things and both are right. bacon's weights sit on 2x2
# comparisons and are always positive; they combine a sample share with the treatment-timing
# variance Dbar(1 - Dbar), which peaks at 0.25 for a cohort treated at the panel midpoint, so
# TWFE upweights mid-panel cohorts and panel length moves the estimate through the weights
# alone. twowayfeweights' weights sit on unit-level treatment effects and can be negative.
# All-positive bacon weights therefore do not license TWFE. With effects that differ across
# units but not over time, TWFE identifies the variance-weighted ATT, which differs from the
# simple ATT (Goodman-Bacon 2021); effects that change over time add a further bias term.
# Run this to explain a divergence, not as a standing robustness table.
library(bacondecomp)
# The TWFE regression y_it = a_i + l_t + b * treat_it + e_it, decomposed into its 2x2 DiDs
# (no clustering: weights only).
bd <- bacon(as.formula(paste(YNAME, "~ treat")), data = df,
            id_var = IDNAME, time_var = TNAME)   # weights on each 2x2, incl. forbidden
library(TwoWayFEWeights)
# Same TWFE regression; weights on each treated (unit, period) cell's effect.
tw <- twowayfeweights(df, YNAME, IDNAME, TNAME, "treat", type = "feTR",
                      summary_measures = TRUE)   # negative weights, sign-reversal stats

## ---- 7. Imputation estimator (PT-all upgrade) ------------------------------
# Only when you will defend parallel pre-trends over the whole panel.
# didimputation codes never-treated as 0 or NA (same as did).
# pretrends = -5:-1 is a placeholder; match your panel.
# Without cluster_var the call clusters on idname, and the SEs stop being comparable to
# the other estimators in this file.
library(didimputation)
# y_it(0) = a_i + l_t + e_it fitted on untreated cells; tau_it = y_it - yhat_it(0) averaged
# by event-time horizon; pretrends regress untreated y on leads; clustered by CLUSTER.
imp <- did_imputation(data = df, yname = YNAME, gname = GNAME,
                      tname = TNAME, idname = IDNAME, cluster_var = CLUSTER,
                      horizon = TRUE, pretrends = -5:-1)

## ---- 8. Quasi-random timing (efficient estimator) --------------------------
# staggered codes never-treated as g = Inf.
# eventTime = 0:10 is a placeholder; match your panel.
library(staggered)
df$g_inf <- ifelse(df[[GNAME]] == 0, Inf, df[[GNAME]])
# ATT(e) for e in eventTime, efficient under randomly assigned adoption timing; outcome
# YNAME, cohort g_inf; design-based SEs (the call has no cluster argument).
st <- staggered(df = df, i = IDNAME, t = TNAME, g = "g_inf", y = YNAME,
                estimand = "eventstudy", eventTime = 0:10)

## ---- 8b. On-off treatments (de Chaisemartin-D'Haultfoeuille) ---------------
# For a treatment that switches on and off, or changes intensity, the absorbing-treatment
# estimators above do not apply unless every unit switches on the same dates (then plain
# fixed effects apply; see prompt.md). did_multiplegt_dyn compares switchers with units
# whose treatment has not yet changed. It needs the polars R package from r-universe:
#   install.packages("polars", repos = "https://rpolars.r-universe.dev")
# Attach polars before the call: DIDmultiplegtDYN 2.4.0 lists it only under Suggests.
# Replace "treat" (the absorbing indicator from section 5) with your on-off treatment column.
# effects = 5 and placebo = 3 are placeholders; match your panel.
# Before trusting a pooled effect, add design = list(0.8, "console") to see switchers'
# treatment paths.
library(polars); library(DIDmultiplegtDYN)
# DID_l = switchers' change in y from F-1 to F-1+l minus that of units with the same period-1
# treatment that have not switched yet; outcome YNAME, treatment "treat", group IDNAME;
# clustered by CLUSTER.
dcdh <- did_multiplegt_dyn(df = df, outcome = YNAME, group = IDNAME, time = TNAME,
                           treatment = "treat", effects = 5, placebo = 3,
                           cluster = CLUSTER, graph_off = TRUE)
# Static estimators with stayers (did_multiplegt_stat) and heterogeneous adoption designs
# (did_had) need a different data layout; their verified calls are in details.md,
# section "Beyond the absorbing binary treatment".

## ---- 8c. Triple differences (Ortiz-Villavicencio and Sant'Anna 2025) -------
# With covariates or staggered adoption, the saturated three-way-interaction OLS is invalid:
# DDD estimands then are not differences of two DiD estimands, and pooling not-yet-treated
# units adds bias (arXiv 2505.09942). triplediff::ddd() implements their doubly robust DDD.
# PNAME is the partition column: 1 for the subgroup eligible for treatment, 0 otherwise.
# gname is the period the unit's group enables treatment, 0 or Inf for never-enabled groups.
library(triplediff)
stopifnot(PNAME %in% names(df), all(df[[PNAME]] %in% c(0, 1)))
# ATT(g,t) = DiD(eligible, g vs not-yet-treated) - DiD(ineligible, same contrast), each
# doubly robust on XFORMLA from base period g-1; outcome YNAME; clustered by CLUSTER.
ddd_fit <- ddd(yname = YNAME, tname = TNAME, idname = IDNAME, gname = GNAME,
               pname = PNAME, xformla = if (is.null(XFORMLA)) ~1 else XFORMLA,
               data = df, control_group = "notyettreated", base_period = "universal",
               est_method = "dr", cluster = CLUSTER, boot = TRUE, nboot = 999,
               cband = TRUE)
ddd_es <- agg_ddd(ddd_fit, type = "eventstudy")

## ---- 8d. Continuous dose fixed at adoption (Callaway, Goodman-Bacon, Sant'Anna 2026) ----
# Run only when treated units adopt with different doses. DNAME holds the unit's dose in every
# period, pre-treatment included; the value for never-treated units is ignored.
# Needs contdid >= 0.1.3 and ptetools >= 1.1.0; earlier versions give wrong curves and SEs.
# degree = 2 is a placeholder: show the dose curve for other degrees too. No covariates.
library(contdid)
stopifnot(DNAME %in% names(df), packageVersion("contdid") >= "0.1.3",
          packageVersion("ptetools") >= "1.1.0",
          all(tapply(df[[DNAME]], df[[IDNAME]], function(x) length(unique(x)) == 1)))
# Level effect, standard PT: ATT(e) = E[y_{g+e} - y_{g-1} | dose > 0] minus the same change for
# not-yet-treated units; clustered by CLUSTER.
dose_lev <- cont_did(yname = YNAME, dname = DNAME, gname = GNAME, tname = TNAME, idname = IDNAME,
                     data = df, target_parameter = "level", aggregation = "eventstudy",
                     control_group = "notyettreated", base_period = "universal",
                     clustervars = CLUSTER, cband = TRUE)
# Average causal response by event time, strong PT: mean over treated doses of dE[change in y | d]/dd.
dose_slp <- cont_did(yname = YNAME, dname = DNAME, gname = GNAME, tname = TNAME, idname = IDNAME,
                     data = df, target_parameter = "slope", aggregation = "eventstudy", degree = 2,
                     control_group = "notyettreated", base_period = "universal",
                     clustervars = CLUSTER, cband = TRUE)
# Dose curves ATT(d) and ACRT(d) (dose_crv$att.d, dose_crv$acrt.d), averaged over cohorts and periods.
dose_crv <- cont_did(yname = YNAME, dname = DNAME, gname = GNAME, tname = TNAME, idname = IDNAME,
                     data = df, target_parameter = "level", aggregation = "dose", degree = 2,
                     control_group = "notyettreated", base_period = "universal",
                     clustervars = CLUSTER, cband = TRUE)
summary(dose_lev); summary(dose_slp); summary(dose_crv)

## ---- 8e. A covariate affected by treatment (Caetano, Callaway, Payne, and Sant'Anna 2026) ----
# Run only when BADX drives untreated trends and responds to treatment. If its pre-treatment value
# is enough, put BADX in XFORMLA in section 1 instead. WNAME moves BADX without treatment.
# Needs a balanced panel and one bad control. Other covariates go in xformula.
library(badcontrols)
stopifnot(c(BADX, WNAME) %in% names(df))
# Untreated path of BADX imputed from BADX and WNAME at g - 1 among not-yet-treated units; ATT(g,t)
# compares outcome changes at that imputed path; clustered by CLUSTER.
bc <- didbc(yname = YNAME, gname = GNAME, tname = TNAME, idname = IDNAME, data = df,
            bad_control_formula = as.formula(paste("~", BADX)),
            bad_control_cov_formula = as.formula(paste("~", WNAME)),
            xformula = if (is.null(XFORMLA)) ~1 else XFORMLA, est_method = "imputation",
            control_group = "notyettreated", base_period = "universal",
            clustervars = CLUSTER, biters = 1000)
summary(bc)
# Is it a bad control? ATT of treatment on BADX itself, same conditioning set.
bx <- att_gt(yname = BADX, tname = TNAME, idname = IDNAME, gname = GNAME,
             xformla = as.formula(paste("~", BADX, "+", WNAME)), data = df,
             control_group = "notyettreated", base_period = "universal", clustervars = CLUSTER)
aggte(bx, type = "dynamic")

## ---- 9. Covariate balance: normalized differences --------------------------
# nd = (mean_T - mean_C) / sqrt((var_T + var_C) / 2), ever-treated versus never-treated
# units, for levels in the first period and for changes from the first period to the last
# period before the earliest cohort adopts. Flag |nd| > 0.25 (0.1 if the covariate is known
# to matter). A change-imbalance reads as a PT violation only if the covariate is strictly
# exogenous.
t_first <- min(df[[TNAME]])
t_lastpre <- min(df[[GNAME]][df[[GNAME]] != 0]) - 1
b0 <- df[df[[TNAME]] == t_first, c(IDNAME, GNAME, BALVARS), drop = FALSE]
b1 <- df[df[[TNAME]] == t_lastpre, c(IDNAME, BALVARS), drop = FALSE]
b01 <- merge(b0, b1, by = IDNAME, suffixes = c("", ".pre"))
ever <- b01[[GNAME]] != 0
X_lev <- as.matrix(b01[, BALVARS, drop = FALSE])
pre_cols <- sub("$", ".pre", BALVARS)   # paste0 would return ".pre" for an empty BALVARS
X_chg <- as.matrix(b01[, pre_cols, drop = FALSE]) - X_lev
nd_lev <- (colMeans(X_lev[ever, , drop = FALSE]) - colMeans(X_lev[!ever, , drop = FALSE])) /
  sqrt((apply(X_lev[ever, , drop = FALSE], 2, var) +
        apply(X_lev[!ever, , drop = FALSE], 2, var)) / 2)
nd_chg <- (colMeans(X_chg[ever, , drop = FALSE]) - colMeans(X_chg[!ever, , drop = FALSE])) /
  sqrt((apply(X_chg[ever, , drop = FALSE], 2, var) +
        apply(X_chg[!ever, , drop = FALSE], 2, var)) / 2)
data.frame(covariate = BALVARS, nd_level = nd_lev, nd_change = nd_chg)

## ---- 10. Few clusters / few treated (MacKinnon-Nielsen-Webb) ----------------
# Signatures in this section verified 2026-07-29. summclust (0.7.0) and
# fwildclusterboot (0.14.3) are ARCHIVED from CRAN; install from r-universe:
#   install.packages(c("summclust", "fwildclusterboot"),
#                    repos = "https://s3alfisc.r-universe.dev")
# CRAN-resident fallbacks: clubSandwich (CR2 + Satterthwaite, 10c below) and sandwich's
# vcovBS(type = "jackknife"), the CV3-type estimator for linear models, without the
# leverage diagnostics.

# 10a. CV3 (cluster jackknife) with leverage diagnostics on the TWFE fit from section 5.
# Report G, the cluster-size distribution, leverage, partial leverage, and the effective
# number of clusters alongside N, always.
library(summclust)
# Section 5's TWFE (y_it = a_i + l_t + b * treat_it), CV3 jackknife by CLUSTER.
sc <- summclust(twfe, cluster = CLUSTER, params = "treat", type = "CRV3")
summary(sc)   # CV3 vcov with t(G-1); leverage_g, partial_leverage, beta_jack
# Report G from length(sc$N_G). Under summclust 0.7.0, a 40-cluster panel prints
# "Number of clusters: 7" in the summary header and sc$G is NULL.
G_sc <- length(sc$N_G)
plot(sc)
# If some leave-one-cluster-out estimate in beta_jack cannot be computed (the only
# treated cluster was deleted), do not believe the original estimates.

# 10b. Restricted wild cluster bootstrap (WCR: impose_null = TRUE). boottest's fixest
# method takes feols objects only and disallows weights combined with fixed effects.
# Use type = "webb" (6-point weights) when G is small: only 2^G Rademacher draws exist
# (G = 12 gives 4,096), and boottest enumerates them all when B > 2^G. Pick B so
# alpha * (B + 1) is an integer (9999 or 99999).
library(fwildclusterboot)
# boottest has no seed argument. With the default engine = "R" and Rademacher, Webb, or
# Normal weights, reproducibility comes from dqrng's generator, not base R's, so the
# set.seed in CONFIG does not cover these two calls. (Use set.seed instead only for
# engine = "R-lean", Mammen weights, or engine = "WildBootTests.jl".)
dqrng::dqset.seed(94305)
# Section 5's TWFE; restricted wild cluster bootstrap by CLUSTER, H0: b = 0.
wcr <- boottest(twfe, param = "treat", B = 9999, clustid = CLUSTER,
                type = "rademacher", impose_null = TRUE, bootstrap_type = "fnw11")
wcr           # p-value and CI to set beside the CV1 and CV3 answers
# Plot the bootstrap t-statistic distribution: bimodality is the few-treated failure
# signature (WCR then under-rejects while every CRVE over-rejects).
# Cross-check with the "33" variant (CV3 statistic, jackknife-transformed bootstrap
# scores); it over-rejects less as regressors multiply and cluster sizes diverge.
wcr33 <- boottest(twfe, param = "treat", B = 9999, clustid = CLUSTER,
                  type = "rademacher", impose_null = TRUE, bootstrap_type = "33")
# The same calls run on the Sun-Abraham fit (sa, section 5) with the sunab coefficient
# name as param, for event-study leads and lags.

# 10c. CRAN cross-check: CR2 with Satterthwaite dof (clubSandwich 0.7.0). The dof can
# fall far below G-1; the Imbens-Kolesar variant is inapplicable once cluster FEs are
# absorbed.
# clubSandwich has no fixest method, so this block refits the same TWFE spec as a plain
# lm with factor() fixed effects.
library(clubSandwich)
fml_lm  <- paste0(YNAME, " ~ treat + factor(", IDNAME, ") + factor(", TNAME, ")")
# y_it = a_i + l_t + b * treat_it + e_it with dummy FE; CR2 by CLUSTER, Satterthwaite dof.
twfe_lm <- lm(as.formula(fml_lm), data = df)
vc2 <- vcovCR(twfe_lm, cluster = df[[CLUSTER]], type = "CR2")
coef_test(twfe_lm, vcov = vc2, test = "Satterthwaite")

# 10d. Few treated (or control) clusters: CV1/CV2 standard errors can be too small by a
# factor of five or more at G1 = 1; CV3 over-rejects less but still fails when G1 is
# very small; WCR fails the other way (under-rejection, essentially zero at G1 = 1).
# Rescues, in order: the ordinary wild restricted (WR, observation-level weights)
# bootstrap; randomization inference; the synthetic-control handoff for one or very few
# treated. No R package implements MacKinnon-Webb RI-t; hand-roll it (about 20 lines):
#   1. enumerate the C(G, G1) assignments of which clusters are treated, or draw
#      B = 99999 re-randomizations without replacement when enumeration is infeasible
#      (B picked so alpha * (B + 1) is an integer, the same rule as in 10b);
#   2. re-estimate and compute the cluster-robust t statistic under each assignment;
#   3. the p-value counts the actual assignment among those at least as extreme (the
#      P*_2 convention).
# RI needs timing as good as random and treated clusters not systematically different.
# When treated clusters are systematically larger or smaller than controls, neither RI-beta
# nor RI-t performs well (MacKinnon, Nielsen, and Webb 2023, Section 6.2). RI-t usually does
# better and is the default here, but it may need far more clusters than the WCR bootstrap.
# One treated cluster: CV1, CV3, and the wild cluster bootstrap all fail. Aggregate to the
# treated unit and hand off to synthetic control, or run the cluster-level Fisher
# randomization test. When neither is feasible, the rescues are Ferman-Pinto and the
# ordinary WR bootstrap (details.md, few-clusters map).

## ---- 11. Functional form and nonlinear outcomes ----------------------------
# Signatures verified 2026-08-26 against fixest 0.14.2 and the etwfe 0.6.2 reference pages
# and R/etwfe.R source. Two jobs live here: 11a-11c pick the estimand for a heavy-tailed
# nonnegative outcome (Winkler et al. 2026); 11d is the Wooldridge (2023, 2026) nonlinear
# recipe for binary, fractional, and count outcomes, which also runs on repeated cross
# sections because it needs no unit fixed effects.

# 11a. Concentration diagnostic before anything: top-decile share of pre-period Y (report
# the Lorenz curve or Gini as well). Heavy tails mean the estimator's implicit weighting
# picks the estimand.
first_g <- min(df[[GNAME]][df[[GNAME]] != 0])
pre  <- df[df[[TNAME]] < first_g, ]
ybar <- tapply(pre[[YNAME]], pre[[IDNAME]], mean)
top10_share <- sum(sort(ybar, decreasing = TRUE)[seq_len(ceiling(0.1 * length(ybar)))]) /
  sum(ybar)

# 11b. PPML for the population-total proportional estimand (delta-delta log E[Y]).
# Consistent for any nonnegative Y under a correct conditional mean; equidispersion is an
# efficiency condition only, so the clustered sandwich SEs are the whole inference story.
# Zeros are handled natively. exp(coef) - 1 is the proportional change in E[Y].
# Stata: ppmlhdfe (Correia-Guimaraes-Zylkin 2020); see help ppmlhdfe for absorb() and vce().
# log E[y_it] = a_i + l_t + b * treat_it; Poisson QMLE, unit and period FE; clustered by
# CLUSTER.
ppml <- fepois(as.formula(paste(YNAME, "~ treat |", IDNAME, "+", TNAME)),
               data = df, cluster = df[[CLUSTER]])
exp(coef(ppml)["treat"]) - 1
# Levels OLS (twfe, section 5) targets delta-delta E[Y]; scale it by the pre-period mean to
# compare. Unweighted log OLS targets the typical-unit estimand delta-delta E[log Y];
# weighted log OLS with pre-period share weights is the transparency check on PPML when
# Y > 0. Report the estimators in one table with the estimand each targets, never as a
# robustness check of one another.

# 11c. Ciani-Fisher variance-shift diagnostic, before any log-OLS number is read as a
# proportional mean effect (Y > 0 rows only). A significant treat coefficient means
# treatment moves Var(log Y), and the mean-log DiD sits off the log-mean DiD by
# -delta-delta Var(log Y) / 2: log OLS then answers a different question from PPML.
df_pos <- df[df[[YNAME]] > 0, ]
# log y_it = a_i + l_t + b * treat_it + e_it on Y > 0 rows; unit and period FE; clustered
# by CLUSTER.
logols <- feols(as.formula(paste("log(", YNAME, ") ~ treat |", IDNAME, "+", TNAME)),
                data = df_pos, cluster = df_pos[[CLUSTER]])
df_pos$e2 <- NA_real_
df_pos$e2[obs(logols)] <- resid(logols)^2   # obs(): feols drops singleton and all-zero FE rows
# e2_it = a_i + l_t + theta * treat_it + u_it; unit and period FE; clustered by CLUSTER.
vshift <- feols(as.formula(paste("e2 ~ treat |", IDNAME, "+", TNAME)),
                data = df_pos, cluster = df_pos[[CLUSTER]])

# 11d. Wooldridge nonlinear ETWFE (binary -> "logit"; counts and nonnegative -> "poisson").
# PT is imposed on the index (log odds, log mean), whereas sections 1-8 impose it in levels,
# so this is a different assumption; Wooldridge recommends fitting both and comparing them.
# A nonlinear family makes etwfe drop unit FEs itself (ivar is forced to NULL) and enter
# cohort and period as explicit dummies, since emfx cannot compute SEs with absorbed FEs in
# nonlinear models. Nothing unit-level is used, which is why the same call runs on repeated
# cross sections (Wooldridge 2026; run on simulated repeated-cross-section data 2026-08-26). Controls go on the RHS
# of fml (y ~ 0 for none); etwfe demeans them by cohort (the Wooldridge 2023 panel form; the
# 2026 paper centers by cohort-period cell, which changes only the raw index coefficients,
# never the ATTs) and interacts them with cohort, period, and treatment.
# Never-treated coding: etwfe takes any gvar value above max(period), else any below
# min(period), as the reference, so the did-style 0 works when periods start at 1 and reads
# as a real cohort if a period is numbered 0; with cgroup = "never" an in-range value errors.
library(etwfe)
# E[y_it] = exp(a_g + l_t + sum_{g, s >= g} d_gs 1{G_i = g} 1{t = s}); cohort and period
# dummies, no unit FE; not-yet-treated comparison; clustered by CLUSTER.
nl <- etwfe(fml = as.formula(paste(YNAME, "~ 0")), tvar = TNAME, gvar = GNAME,
            data = df, cgroup = "notyet", family = "poisson",
            vcov = as.formula(paste0("~", CLUSTER)))
es_nl <- emfx(nl, type = "event")     # lags-only ATT by exposure time, response scale
                                      # (APEs of the treatment dummy, N_gt-weighted)
# Above 500,000 rows emfx compresses to cohort-period cells (compress = "auto"): exact for
# y ~ 0, an approximation once controls enter (covariates averaged within cell). Pass
# compress = FALSE in that case and accept the run time.
emfx(nl, type = "simple")             # one overall ATT
# Leads-and-lags version for the pretest and the index-scale event study. cgroup = "never"
# gives every cohort-period cell except g-1 a dummy, so leads exist, and emfx keeps every
# treated-cohort row for type = "event" (post_only is read only for "notyet" fits, where
# the leads are mechanically zero). Plot predict = "link": PT
# lives on the index, and that is the scale on which a violation shows (Wooldridge 2026).
# Report both versions; they have different sensitivities to PT violations and cannot be
# ranked on bias or efficiency.
# Same index model with a dummy for every cohort-period cell except g-1 (leads and lags);
# never-treated comparison; clustered by CLUSTER.
ll <- etwfe(fml = as.formula(paste(YNAME, "~ 0")), tvar = TNAME, gvar = GNAME,
            data = df, cgroup = "never", family = "poisson",
            vcov = as.formula(paste0("~", CLUSTER)))
es_idx <- emfx(ll, type = "event", predict = "link")
# Thin cohort cells: impose constant effects by exposure time (or one W dummy) and compare
# with es_nl; the flexible model's SEs are unreliable when N_gt is small. With repeated
# cross sections, cluster at the assignment level even under independent sampling.
# Stata: jwdid with method(poisson) or method(logit); omit ivar for repeated cross
# sections (see help jwdid for the option names; verified only that ivar is optional and
# that method() takes poisson, logit, ppmlhdfe).

## ---- Session ---------------------------------------------------------------
# Pin versions in the replication package: did >= 2.5, HonestDiD 0.2.8, etwfe 0.6.2,
# DRDID >= 1.4.0, contdid 0.1.3, ptetools 1.1.0, triplediff 0.2.4, DIDmultiplegtDYN 2.4.2
# (2.4.0 was the version run here) with polars from r-universe. did 2.5
# defaults faster_mode = TRUE and aggte's default type is "group", both changed
# from the 2.1.x tutorials. summclust 0.7.0 and fwildclusterboot 0.14.3 come from
# r-universe, not CRAN; record the repo in the replication package.
sessionInfo()
