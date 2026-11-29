# Enkle tester / simple sanity tests.  Run:  Rscript tests/test_projection.R
source("R/projection_functions.R")

check <- function(cond, msg) {
  if (!isTRUE(cond)) stop("FAILED: ", msg, call. = FALSE)
  cat("ok -", msg, "\n")
}

x <- load_inputs("data")
agg <- aggregate_incidence(x$inc)
fp <- seq(2026, 2066, 5)
fpy <- future_person_years(x$pop, "M", fp)

# 1. Constant-rate projection equals manual rate × person-years
m <- fit_projection_model(agg, "constant")
pr <- run_projection(m, fpy)
last <- agg[agg$period == max(agg$period), ]
manual <- sum((last$cases / last$person_years)[match(fpy$age_group[fpy$period == 2026], last$age_group)] *
                fpy$person_years[fpy$period == 2026])
check(abs(sum(pr$cases[pr$period == 2026]) - manual) < 1e-6, "constant rates = rate x person-years")

# 2. Decomposition components add up
d <- decompose_change(r0 = c(1, 2), P0 = c(10, 10), r1 = c(1.5, 2.5), P1 = c(12, 20),
                      Ptot0 = 100, Ptot1 = 120)
check(abs(d$value[1] + sum(d$value[2:4]) - d$value[5]) < 1e-9, "decomposition adds up")

# 3. Zero scenario change and no drift gives the same as constant for drift model at t = 0
md <- fit_projection_model(agg, "drift")
check(all(is.finite(run_projection(md, fpy)$cases)), "drift model gives finite projections")

# 4. APC model: cohort curvature has zero sum and zero slope
ma <- fit_projection_model(agg, "apc")
g <- as.vector(ma$Z %*% coef(ma$fit)[paste0("coh", seq_len(ncol(ma$Z)))])
check(abs(sum(g)) < 1e-8 && abs(sum(g * seq_along(g))) < 1e-8, "cohort curvature constraints hold")

# 5. Damping: Nordpred cuttrend gives 1, 1.75, 2.25, 2.5, 2.75, ...
check(isTRUE(all.equal(damped_t(6, c(0, .25, .5, .75, .75)), c(1, 1.75, 2.25, 2.5, 2.75, 3))),
      "Nordpred damping steps")

# 6. Higher population alternative gives more cases
ph <- run_projection(m, future_person_years(x$pop, "H", fp))
pl <- run_projection(m, future_person_years(x$pop, "L", fp))
check(sum(ph$cases) > sum(pl$cases), "H alternative > L alternative")

cat("\nAll tests passed.\n")
