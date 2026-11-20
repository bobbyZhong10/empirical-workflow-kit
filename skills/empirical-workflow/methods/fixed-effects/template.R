# Purpose: pooled OLS next to the two-way within estimator of d on y in a unit-period panel.
# Inputs: `panel`, one row per unit-period, columns unit, period, y, d, assignment_cluster.
# Outputs: variation_audit; etable(pooled, within).
# Constructed variables:
#   within_var       per-unit variance of d (NA for a singleton unit)
#   variation_audit  number of units, and of units with no within-unit variation in d
#
# Plain panel fixed-effects reference implementation.
# Adapted from ericluo04/claude-academic-workflow commit
# 8958cc246e65cdf7c36604f397a1c1719b7e2c14, with corrections synced at commit
# 7801e3c6f6f2f32a3b1d62e14fa32122b9f2269c.
# Verified end to end on simulated data on 2026-11-20 (R 4.6.1; fixest 0.14.2).

library(fixest)

required <- c("unit", "period", "y", "d", "assignment_cluster")
stopifnot(all(required %in% names(panel)))
stopifnot(!anyDuplicated(panel[c("unit", "period")]))

# fixest keeps units with no within variation in d in the sample, the fixed-effect
# count, and the R2 without a message, so count them here (singletons return NA).
within_var <- tapply(panel$d, panel$unit, var, na.rm = TRUE)
variation_audit <- c(
  units = length(within_var),
  no_within_variation = sum(is.na(within_var) | within_var == 0)
)
print(variation_audit)

# Cluster by assignment_cluster only when the design justifies it: it is the sampled
# cluster or the level at which treatment was assigned (abadie2023clustering).
# Pooled OLS: y_it = a + b*d_it + e_it; no FE; cluster: assignment_cluster.
pooled <- feols(y ~ d, data = panel, cluster = ~assignment_cluster)
# Within: y_it = a_i + g_t + b*d_it + e_it; FE: unit, period; cluster: assignment_cluster.
# If every unit switches on the same dates, d_it = d_t is collinear with g_t and feols
# drops d: two-way FE needs timing that varies across units (prompt.md routes that case).
within <- feols(
  y ~ d | unit + period,
  data = panel,
  cluster = ~assignment_cluster
)
etable(pooled, within)
sessionInfo()
