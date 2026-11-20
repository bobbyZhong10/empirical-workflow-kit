# Purpose: AMCEs and marginal means from a forced-choice conjoint, with measurement-error
#   correction, multiplicity, proportion bounds, subgroups, diagnostics, and the
#   commented pAMCE, interaction, HB, and WTP routes.
# Inputs: `df`, long, one row per respondent-task-profile: id, task, profile, y (chosen
#   0/1), rep (TRUE on the repeated task), A1..A3 (factors), group (section 5). df_wide,
#   df_choice, and lgtdata for sections 6-9 are described in CONFIG.
# Outputs: summary(amce_fit); mm_A1; out_mm, out_amce, out_all (tau-corrected); the ash
#   table; mt (raw, BH, Holm p); c(lo, hi) bounds; mm_g, f1, f2, ct; commented fit_p,
#   fit_i, diag_hb, partworths, wtp_q, wtp_fit.
# Constructed variables:
#   df_est                   df without the repeated task
#   est, se, p_raw           AMCE estimates, SEs, p-values (intercept dropped)
#   a                        ash fit: shrunk estimates, posterior sds, lfsr
#   mt                       raw, BH, and Holm p-values
#   pi_amce, n_lev, K_prof   AMCE of A1's first non-reference level, its level count,
#                            and the number of possible profiles
#   akm_lo, akm_hi           bounds on the share strictly preferring that level
#   tau_hat                  IRR extrapolated from task-pair agreement
#
# Conjoint template: the randomized-experiment pipeline plus the HB and WTP blocks.
# Ran on 2026-11-20 (R 4.6.1; estimatr 2.0.1, bayesm 3.1-7, posterior 1.7.0,
# bayesplot 1.16.0) on simulated respondents: sections 1, 3 (p.adjust lines), 4, 5, 6,
# and the bayesm lines of sections 8 and 9. Not run on 2026-11-20 because the packages
# are not installed: projoint (2), ashr (3), cjoint (1), CRTConjoint (6), factorEx (7),
# FindIt (7b), and logitr (9). Their calls were checked on 2026-11-20 against the CRAN
# reference manuals (projoint 1.1.4, factorEx 1.1.0, logitr 1.2.0) and the projoint and
# factorEx sources; cjoint, ashr, CRTConjoint, and FindIt were verified on 2026-07-31 and
# 2026-08-05. Pins: details.md, "Package index". Adapt CONFIG and run section by section.
#
# API traps verified against docs/source:
#   - projoint: EVERY argument is dot-prefixed (.data, .irr, .estimand). Choice level
#     (the default structure) stops without a .qoi from set_qoi(), one contrast per
#     call; only profile level sweeps every attribute. Subgroup trap: .by_var is
#     honored only with .structure = "profile_level"; choice-level subgroup comparisons
#     run projoint separately per group with group-specific tau. The repeated task's
#     outcome goes LAST in .outcomes, and .flipped = TRUE means the repeat showed the
#     profiles in reversed columns.
#   - cjoint::amce: cluster = TRUE alone does nothing useful; pass BOTH
#     cluster = TRUE and respondent.id = "<id column>".
#   - factorEx::model_pAMCE: target_type is "marginal" or "target_data" only
#     (partial_joint exists only in design_pAMCE); ord_fac has no default, pass it.
#     decompose_pAMCE has no default for effect_name.
#   - ashr: input is estimates + SEs (any estimator); accessors get_pm/get_psd/get_lfsr.
#   - CRTConjoint: design = "Uniform" is capitalized; the default seed is RANDOM, set it.
#   - bayesm sign constraints: any nonzero SignRes silently switches every prior
#     default, and the shipped constrained V contradicts the man page AND vignette;
#     pass the FULL Prior explicitly (see section 8). bayesm runs one chain per call.
#   - logitr: WTP space is switched by scalePar = "price" (modelSpace/price/randPrice
#     are the deprecated pre-0.7.0 interface; do not use them).
#   - FindIt::CausalANOVA: vcov and CI.table come back ONLY when screen and collapse are
#     both FALSE; with either TRUE the intervals must come from test.CausalANOVA on a
#     held-out half. AME/AMIE2 are baselined at the GRAND MEAN, not a level. The FindIt
#     manual writes "select=FALSE and collapse=FALSE"; CausalANOVA has no `select`
#     argument, and the manual means `screen`.

library(estimatr)
library(projoint)
library(ashr)
# library(factorEx)     # section 7
# library(CRTConjoint)  # section 6
# library(bayesm)       # section 8
# library(posterior)    # section 8, convergence diagnostics
# library(bayesplot)    # section 8, rank plots
# library(logitr)       # section 9

## ---- CONFIG ----------------------------------------------------------------------------
## df: LONG, one row per respondent-task-profile (the display format), with:
##   id        respondent id (clustering unit)
##   task      task number 1..K (the repeated final task, if fielded, flagged in `rep`)
##   profile   1 or 2 (left/right)
##   y         1 if this profile was chosen in the task, else 0
##   A1..AL    the attributes, as factors with the reference level set first
## The hand-rolled sections (1, 5, 6) run on this profile-stacked HHY structure with
## respondent-clustered SEs (valid; it is the estimator HHY themselves use). The skill's
## default for choice modeling stays choice-level (one row per respondent-task), which
## projoint reshapes to internally. Qualtrics exports skip df entirely:
## read_Qualtrics() + reshape_projoint().
## Data layouts by section:
##   df (above): sections 1, 3, 4, 5, 6 directly; section 2 builds its projoint object
##     from it. cjoint (section 1) takes df_est, one row per profile as in its own
##     example data; on a one-row-per-task layout it runs but uses half the rows.
##   df_wide: one row per respondent-task with left and right attribute columns
##     (left_cols, right_cols), for CRTConjoint in section 6.
##   df_choice: one row per respondent-task-profile with a pair id (pair_id), an
##     observation id (obs), and price, for factorEx (7), FindIt (7b), and logitr (9).
##   Section 8 (bayesm) takes its own lgtdata list, built per respondent.

## ---- 1. AMCEs and MMs by hand (uniform independent randomization) ----------------------
# One regression, all AMCEs. Cluster by respondent because respondents are the sampled
# units and every task is drawn within one (shared-rules.md, "Clustering").
# The repeat duplicates task 1: estimation and the F-tests drop it (only IRR uses it).
df_est <- df[!df$rep, ]
# y_itj = a + sum_l b_l 1[A_l level] + e; no FE; CR2 SEs clustered by respondent id.
amce_fit <- lm_robust(y ~ A1 + A2 + A3, data = df_est, clusters = id)
summary(amce_fit)
# Marginal means, the reporting primitive: per attribute, mean outcome at each level.
# y_itj = sum_k m_k 1[A1 = k] + e; no intercept, no FE; clustered by respondent id.
mm_A1 <- lm_robust(y ~ 0 + A1, data = df_est, clusters = id)
# RESTRICTED or WEIGHTED randomization: plain dummies silently change the estimand.
# Include the linked interactions and report the probability-weighted combination over
# admissible strata (HHY eq. 9; details.md). The packaged route:
# AMCE_l = E[y | A_l = level] - E[y | A_l = ref], weighted over admissible strata; cluster: id.
# cjoint::amce(y ~ A1 + A2 + A3, data = df_est, design = my_design,
#              cluster = TRUE, respondent.id = "id")   # design from makeDesign()

## ---- 2. Measurement error: IRR and the tau correction (projoint) -----------------------
# Design route: the final task repeated task 1 with columns flipped. From Qualtrics:
#   raw <- read_Qualtrics("export.csv")
#   pj  <- reshape_projoint(raw, .outcomes = c(paste0("choice", 1:K), "choice_rep"),
#                           .repeated = TRUE, .flipped = TRUE)   # repeat outcome LAST
# Long non-Qualtrics data (the CONFIG df): projoint wants the repeated choice on the rows
# of task 1, as y_rep, in task 1's profile numbering. With flipped columns, the repeat's
# profile 2 showed task 1's profile 1, hence 3 - profile:
# df_pj <- df[!df$rep, ]; r <- df[df$rep, ]; t1 <- df_pj$task == 1
# df_pj$y_rep <- NA
# df_pj$y_rep[t1] <- r$y[match(paste(df_pj$id, 3 - df_pj$profile)[t1],
#                              paste(r$id, r$profile))]
# pj <- make_projoint_data(df_pj, .attribute_vars = c("A1", "A2", "A3"),
#                          .selected_var = "y", .selected_repeated_var = "y_rep")
# Choice level (the default structure) stops without a .qoi: build one set_qoi() object
# per reported contrast. projoint renames attributes and levels ("att1", "att1:level2",
# numbered in sorted order of the level values); read the ids from pj$labels and pass
# levels WITHOUT the "attN:" prefix, since projoint pastes it on.
# Choice-level MM: P(choose level2 when paired with level1), attribute att1; tau from the
# repeated task; respondent-clustered SEs (.auto_cluster = TRUE default).
q_mm <- set_qoi(.structure = "choice_level", .estimand = "mm",
                .att_choose = "att1", .lev_choose = "level2",
                .att_notchoose = "att1", .lev_notchoose = "level1")
# Choice-level AMCE: (level3 over level1) minus the baseline (level2 over level1).
q_amce <- set_qoi(.structure = "choice_level", .estimand = "amce",
                  .att_choose = "att1", .lev_choose = "level3",
                  .att_notchoose = "att1", .lev_notchoose = "level1",
                  .att_choose_b = "att1", .lev_choose_b = "level2",
                  .att_notchoose_b = "att1", .lev_notchoose_b = "level1")
# Choice-level MM and AMCE, deflated by the repeated-task IRR tau; cluster: id.
out_mm   <- projoint(pj, q_mm)
out_amce <- projoint(pj, q_amce)
summary(out_mm); plot(out_mm, .estimates = "corrected")
# The all-levels MM plot runs at PROFILE level, the only structure that sweeps every
# attribute without a .qoi. Say so in the figure note.
# Profile-level MM of every attribute level, tau-corrected; cluster: id.
out_all <- projoint(pj, .structure = "profile_level", .estimand = "mm")
plot(out_all, .estimates = "both")
# Existing data with NO repeated task: extrapolate tau from task-pair agreement.
tau_hat <- predict_tau(pj)      # $irr row x = 0 is the extrapolated IRR; $figure the fit
# Same choice-level MM, deflated by the extrapolated tau.
out_mm2 <- projoint(pj, q_mm, .irr = tau_hat$irr$predicted[tau_hat$irr$x == 0])
# Report corrected AND uncorrected. Correction is for binary forced choice ONLY.
# Uncertainty in tau: .se_method = "analytical" (default) / "simulation" / "bootstrap".

## ---- 3. Multiple testing (never report an uncorrected forest of stars) -----------------
est <- amce_fit$coefficients[-1]                 # drop the intercept
se  <- amce_fit$std.error[-1]
# est_l ~ N(b_l, se_l^2), b_l ~ mixture of zero-centered normals; posterior b_l and lfsr.
a   <- ash(est, se, mixcompdist = "normal")      # adaptive shrinkage; preregister family
# mixcompdist "normal": symmetric unimodal shrinkage is the sensible default for AMCE
# effects; the uniform- and normal-mixture families performed similarly in Liu and
# Shiraito's simulations.
cbind(raw = est, shrunk = get_pm(a), psd = get_psd(a), lfsr = get_lfsr(a))
# Shared family rule (shared-rules.md, "Multiplicity"). Screening: BH at q = .10.
# Confirmatory: Romano-Wolf stepdown with the bootstrap resampling respondents, over the
# preregistered family m; Holm is the fallback where resampling is impractical.
p_raw <- amce_fit$p.value[-1]
mt <- cbind(raw = p_raw, bh = p.adjust(p_raw, "BH"), holm = p.adjust(p_raw, "holm"))
mt
mt[, "bh"] < .10                                 # the screening flags at q = .10
# NEVER "bonferroni": "holm" rejects everything Bonferroni rejects and sometimes more,
# under the same assumptions. Screening uses "BH", not the adaptive BKY variant: BH
# controls FDR under PRDS (Benjamini and Yekutieli 2001), BKY is proven only under
# independence, and that AMCE tests are PRDS is the skill's judgment (prompt.md).
# Composing ash with tau-corrected estimates is mechanically fine but unstudied in the
# canon; label the combination as our own judgment.

## ---- 4. The bounds gate for any proportion claim ---------------------------------------
# Abramson et al. 2022 Prop 2, assuming separable feature preferences: sharp bounds on
# the share strictly preferring level t1 to t0, from the AMCE, the number of possible
# profiles, and the attribute's level count. Swap in the tau-CORRECTED AMCE from
# section 2 before any claim (correction first, then bounds).
pi_amce <- amce_fit$coefficients[[2]]            # AMCE of A1's first non-reference level
n_lev   <- nlevels(df_est$A1)
K_prof  <- nlevels(df_est$A1) * nlevels(df_est$A2) * nlevels(df_est$A3)
den     <- K_prof * (n_lev - 1) + n_lev
akm_lo  <- max((pi_amce * n_lev * K_prof + n_lev) / den, 0)
akm_hi  <- min((pi_amce * n_lev * K_prof + K_prof * (n_lev - 1)) / den, 1)
c(lo = akm_lo, hi = akm_hi)
# "A majority prefers t1" ships only if akm_lo > 0.5. Screens: binary attribute at large
# K needs AMCE > 0.25.

## ---- 5. Subgroups: conditional MMs, omnibus F, subgroup-specific tau -------------------
# NEVER difference conditional AMCEs for preference claims (reference-category artifact).
# y = sum_{k,g} m_kg 1[A1 = k, group = g] + e; no FE; clustered by respondent id.
mm_g <- lm_robust(y ~ 0 + A1:group, data = df_est, clusters = id)   # conditional MMs
# Omnibus "groups agree overall": cluster-robust Wald test that all group-by-level
# interactions are zero (restricted vs unrestricted fit).
# Restricted: y = a + sum_l b_l 1[A_l level] + e; unrestricted adds every dummy x group
# term; no FE; both clustered by respondent id.
f1 <- lm_robust(y ~ A1 + A2 + A3, data = df_est, clusters = id)
f2 <- lm_robust(y ~ (A1 + A2 + A3) * group, data = df_est, clusters = id)
# Compare via a Wald test on f2's interaction block (car::linearHypothesis on the
# interaction coefficient names, or refit with lm + lmtest::waldtest, vcovCL).
# Measurement error: tau varies by respondent characteristics, so estimate IRR and
# correct WITHIN each subgroup before differencing (separate projoint runs per group at
# choice level; .by_var works only at profile level). ~5% of subgroup differences
# flipped sign under correction in the replications.

## ---- 6. Diagnostics battery ------------------------------------------------------------
# Carryover: AMCEs by task number + F-test (expect a small task-1 drop, then flat).
# y = a + sum_k b_k 1[A1 = k] + sum_t c_t 1[task = t] + sum_kt g_kt 1[A1 = k, task = t] + e;
# no FE; clustered by respondent id.
ct <- lm_robust(y ~ A1 * factor(task), data = df_est, clusters = id)
# Profile order: y ~ A1 * factor(profile). Balance: respondent covariate ~ all attribute
# dummies, omnibus F. Row order (if randomized): row-specific AMCEs + F.
# Satisficing share: proportion of respondents choosing the same side / accepting all.
# Sharp modern carryover test (optional; hiernet is slow):
# CRT H0: y independent of earlier tasks' attributes given the current ones; HierNet stat.
# CRT_carryovereffect(y ~ A1 + A2 + A3, data = df_wide, left = left_cols,
#                     right = right_cols, task = "task", design = "Uniform",
#                     B = 200, seed = 42)$p_val    # set seed: the default is random
# B = 200 keeps the CRT cheap but the p-value coarse; raise B when p lands near the
# threshold.

## ---- 7. pAMCE under a target profile distribution (factorEx) ---------------------------
# target_dist: named list of per-factor marginals (names = the data's levels). EVERY
# factor in the formula needs one, in the formula's factor order and the data's level
# order: model_pAMCE checks the target against the sample distribution and stops on a
# mismatch. Give a factor you do not retarget its design marginal.
# target_dist <- list(A1 = c(lev1 = .70, lev2 = .30), A2 = c(a = .1, b = .5, c = .4),
#                     A3 = c(x = .5, y = .5))
# pAMCE: paired-choice LPM with main effects and two-way interactions, weighted by the
# target marginals; regularized; respondent block bootstrap (cluster_id).
# fit_p <- model_pAMCE(y ~ A1 + A2 + A3, data = df_choice, ord_fac = rep(FALSE, 3),
#                      pair = TRUE, pair_id = df_choice$pair_id,  # pair defaults to FALSE
#                      cluster_id = df_choice$id, target_dist = target_dist,
#                      target_type = "marginal", reg = TRUE, boot = 2000, seed = 42)
# summary(fit_p)
# decompose_pAMCE(fit_p, effect_name = c("A1", "lev2"))   # c(factor, level); required
# Without target_diff it compares the target with the in-sample (uniform design)
# distribution, which is where the uAMCE-pAMCE gap comes from.
# Design-based route (target enters the randomization): design_pAMCE(..., target_type =
# "partial_joint", partial_joint_name = list(c("A1","A2"), "A3")). Run the ESS check
# before fielding (details.md).

## ---- 7b. Causal interaction: AMEs and AMIEs (FindIt) -----------------------------------
# The estimand behind section 7's gap. Do NOT read a dummy-coded interaction coefficient as
# the causal interaction: its relative magnitude depends on the baseline level, and any
# interaction involving a baseline level is mechanically zero.
# library(FindIt)   # 1.3.0
# Declare level order FIRST; it decides which merges the collapse step may make.
# df_choice$A1 <- factor(df_choice$A1, ordered = TRUE, levels = c("low","mid","high"))
# df_choice$A2 <- factor(df_choice$A2, ordered = FALSE, levels = c("x","y"))
#
# No regularization: full-sample AMEs and two-way AMIEs with ordinary intervals.
# AME and two-way AMIE (A1:A2) against the grand mean, paired choice; cluster: id.
# fit_i <- CausalANOVA(y ~ A1 + A2 + A3, int2.formula = ~ A1:A2, data = df_choice,
#                      nway = 2, diff = TRUE, pair.id = df_choice$pair_id,
#                      cluster = df_choice$id, screen = FALSE, collapse = FALSE)
# summary(fit_i)                                   # vcov + CI.table only in this mode
# ConditionalEffect(fit_i, treat.fac = "A1", cond.fac = "A2")   # = AME + AMIE
#
# Regularized, when the design is large (>~6 factors to screen, >~6 levels to collapse).
# Post-collapsing inference is unsolved, so SPLIT: regularize on half, estimate on the rest.
# tr <- sample(unique(df_choice$id), length(unique(df_choice$id)) %/% 2)
# d_tr <- df_choice[df_choice$id %in% tr, ]; d_te <- df_choice[!df_choice$id %in% tr, ]
# Same AMEs and AMIEs after screening and collapsing on the training half; cluster: id.
# fit_r <- CausalANOVA(y ~ A1 + A2 + A3, data = d_tr, nway = 2, diff = TRUE,
#                      pair.id = d_tr$pair_id, cluster = d_tr$id,
#                      screen = TRUE, collapse = TRUE)
# fit_t <- test.CausalANOVA(fit_r, newdata = d_te, diff = TRUE,
#                           pair.id = d_te$pair_id, cluster = d_te$id)
# summary(fit_t); plot(fit_t, type = "ConditionalEffect", fac.name = c("A1","A2"))
# Without a split, report selection probabilities instead of intervals and say FWER is not
# controlled: select.prob = TRUE, boot = 5000 (docs disagree on the default, pass it).
# Traps: AME/AMIE2 are reported against the GRAND MEAN, so they will not match section 1's
# dummy coefficients; nway = 3 requires every pair inside a three-way term to appear in
# int2.formula (strong hierarchy); screen = TRUE delegates to glinternet, which regularizes
# coefficients rather than their differences, so the baseline-invariance argument covers the
# collapse and estimation stages only.

## ---- 8. The HB block (preference-measurement track; bayesm) ----------------------------
# lgtdata: list of per-respondent lists; y in 1..p; X of (n_i * p) x nvar rows via
# createX; "none" option = all-zero row; price in ~unit scale (hundreds/thousands).
# data_hb  <- list(lgtdata = lgtdata, p = p)     # + Z = centered covariates, no intercept
# prior_hb <- list(ncomp = 1)
# ## Sign-constrained price (LAST column): pass the FULL prior, the shipped defaults
# ## contradict their own documentation (vignette values shown). The constraint makes the
# ## price coefficient lognormal (beta = -exp(beta*)), which section 9's WTP needs:
# # nvar <- ncol(lgtdata[[1]]$X)
# # prior_hb <- list(ncomp = 1, SignRes = c(rep(0, nvar - 1), -1),
# #                  mubar = c(rep(0, nvar - 1), 2), Amu = 0.1, nu = nvar + 15,
# #                  V = (nvar + 15) * diag(c(rep(4, nvar - 1), 0.1)))
# mcmc_hb <- list(R = 50000, keep = 10, nprint = 1000)  # man page: "Large R values may
#                                                        # be required (>20,000)"
# Convergence (Vehtari, Gelman, Simpson, Carpenter, and Buerkner 2021): four chains,
# split rank-normalized R-hat < 1.01 and bulk and tail ESS > 400 for EVERY parameter,
# rank plots in place of trace plots. bayesm runs one chain per call, so run four seeded
# calls and diagnose them jointly. Discard the first half of each chain as warm-up (the
# 10% burn-in of summary() is a convention). bayesm starts every chain at each
# respondent's fractional-likelihood estimate, so the seeds differ only in the
# Metropolis path, and R-hat is weaker than from overdispersed starts.
# n_chain <- 4
# betadraw_c <- vector("list", n_chain); nmix_c <- vector("list", n_chain)
# for (s in seq_len(n_chain)) {
#   set.seed(s)
#   # P(i picks j) = exp(x_ij'b_i) / sum_k exp(x_ik'b_i), b_i ~ mixture of normals (ncomp)
#   run_s <- rhierMnlRwMixture(Data = data_hb, Prior = prior_hb, Mcmc = mcmc_hb)
#   betadraw_c[[s]] <- run_s$betadraw           # nlgt x nvar x kept draws
#   nmix_c[[s]] <- run_s$nmix
# }
# ndraw <- dim(betadraw_c[[1]])[3]; keep_it <- (floor(ndraw / 2) + 1):ndraw
# nlgt <- dim(betadraw_c[[1]])[1]; nvar <- dim(betadraw_c[[1]])[2]
# # Stack into iterations x chains x variables; variable (i, j) sits at i + nlgt*(j - 1).
# arr <- array(NA_real_, c(length(keep_it), n_chain, nlgt * nvar))
# for (s in seq_len(n_chain)) {
#   arr[, s, ] <- matrix(aperm(betadraw_c[[s]][, , keep_it, drop = FALSE], c(3, 1, 2)),
#                        nrow = length(keep_it))
# }
# dimnames(arr) <- list(NULL, NULL,
#   paste0("beta[", rep(seq_len(nlgt), nvar), ",", rep(seq_len(nvar), each = nlgt), "]"))
# dr <- posterior::as_draws_array(arr)
# diag_hb <- posterior::summarise_draws(dr, "rhat", "ess_bulk", "ess_tail")
# ok <- with(diag_hb, rhat < 1.01 & ess_bulk > 400 & ess_tail > 400)
# bad <- diag_hb[is.na(ok) | !ok, ]    # an NA R-hat or ESS counts as a failure
# nrow(bad)    # must be 0; otherwise raise R and rerun all four chains
# c(max_rhat = max(diag_hb$rhat), min_ess_bulk = min(diag_hb$ess_bulk),
#   min_ess_tail = min(diag_hb$ess_tail))       # report these in the methods paragraph
# bayesplot::mcmc_rank_overlay(dr, pars = head(diag_hb$variable[order(-diag_hb$rhat)], 6))
# partworths <- matrix(colMeans(arr, dims = 2), nlgt, nvar)   # pooled post-warm-up draws
# Report QUANTILES, not just posterior means and sds (the authors' explicit instruction).
# Mixture components are label-switched across draws, so read the implied population
# moments, never the component draws, with the same half warm-up:
# summary(nmix_c[[1]], burnin = floor(ndraw / 2))

## ---- 9. WTP space (when WTP or prices are the deliverable) -----------------------------
# The Sonnier rule: put the heterogeneity prior on WTP directly; never feed a
# partworth-space posterior into a price optimizer; validate on holdout LPD, never
# in-sample LMD/DIC.
# HB route (stays on the section 8 posterior): WTP = -beta_ik / beta_i,price, computed
# draw by draw, never as a ratio of posterior means. With a normal or normal-mixture
# price coefficient the ratio has no finite mean or variance (Daly, Hess, and Train
# 2012), so sign-constrain price (lognormal, section 8) and report QUANTILES.
# k <- 1                                        # attribute column whose WTP is reported
# wtp_draws <- -arr[, , (k - 1) * nlgt + seq_len(nlgt)] /
#                arr[, , (nvar - 1) * nlgt + seq_len(nlgt)]   # iter x chain x respondent
# wtp_q <- t(apply(wtp_draws, 3, quantile, c(.05, .5, .95)))   # per respondent
# quantile(wtp_draws, c(.05, .25, .5, .75, .95))               # pooled over respondents
# ML route: logitr is MAXIMUM LIKELIHOOD (simulated), not Bayesian. It fits the WTP-space
# mixed logit directly; randScale = "ln" makes the scale lognormal, which is Sonnier's
# surplus model, (x'beta_i - p) / mu_i with log mu_i normal.
# u_ij = lambda_i (w_i'x_ij - price_ij) + e_ij, e_ij logit, w_i normal, lambda_i lognormal;
# panel: id.
# wtp_fit <- logitr(data = df_choice, outcome = "y", obsID = "obs", panelID = "id",
#                   pars = c("A1", "A2", "A3"), scalePar = "price",   # WTP space
#                   randPars = c(A1 = "n", A2 = "n", A3 = "n"),       # mixed logit
#                   randScale = "ln", numMultiStarts = 10)
# numMultiStarts = 10: mixed-logit likelihoods are multimodal; 10 starts balance
# local-optimum risk against runtime, raise for publication runs.
# scalePar = NULL gives preference space for the comparison. Holdout: one randomly
# selected middle task per respondent, never task 1 (it seeds the repeat) and never the
# final task (the design puts the flipped repeat of task 1 in the last slot, so it
# duplicates task 1's information); compare on holdout log predictive density.

## ---- Session ---------------------------------------------------------------------------
# Pins: details.md, "Package index". Record sessionInfo with every run (defaults changed
# across bayesm releases; the record makes the priors auditable).
sessionInfo()
