# =============================================================================
# projection_functions.R
# Framskrivning av krefttilfeller: rate × framskrevet befolkning.
# Cancer incidence projection: rate × projected population.
#
# Methods
#   "constant" : age-specific rates from the latest period(s) held constant.
#   "drift"    : Poisson age-drift model, log(rate) = age + drift * period.
#   "apc"      : Nordpred-inspired Poisson age-drift-cohort model,
#                log(rate) = age + drift * period + cohort curvature,
#                with damping of the drift in future periods ("cuttrend").
#                (Original Nordpred uses a power-5 link; we use the log link.)
# Plus: scenario multiplier on rates, decomposition of change (Bray & Møller
# 2006; Bashir & Estève 2000), parametric bootstrap prediction intervals and
# back-testing.
# =============================================================================

AGE_GROUPS <- c("40-44", "45-49", "50-54", "55-59", "60-64", "65-69",
                "70-74", "75-79", "80-84", "85+")
AGE_MID    <- setNames(c(seq(42, 82, 5), 87), AGE_GROUPS)

period_of <- function(year) 5 * floor(year / 5)          # 1995, 2000, ...
period_label <- function(p) paste0(p, "-", p + 4)

# ---- Data preparation -------------------------------------------------------

load_inputs <- function(dir = "data") {
  pop <- read.csv(file.path(dir, "population.csv"), stringsAsFactors = FALSE)
  inc <- read.csv(file.path(dir, "incidence.csv"), stringsAsFactors = FALSE)
  list(pop = pop, inc = inc)
}

#' Aggregate yearly incidence to 5-year periods (as Nordpred does).
aggregate_incidence <- function(inc) {
  inc$period <- period_of(inc$year)
  inc <- inc[inc$age_group %in% AGE_GROUPS, ]
  agg <- aggregate(cbind(cases, person_years) ~ period + age_group, data = inc, FUN = sum)
  agg$age_idx <- match(agg$age_group, AGE_GROUPS)
  agg$age_group <- factor(agg$age_group, levels = AGE_GROUPS)
  agg$cohort <- agg$period - AGE_MID[as.character(agg$age_group)]   # mid birth year
  agg$rate <- agg$cases / agg$person_years
  agg[order(agg$period, agg$age_idx), ]
}

#' Person-years per future 5-year period for one population alternative.
future_person_years <- function(pop, alternative = "M", periods) {
  p <- pop[pop$alternative == alternative & pop$age_group %in% AGE_GROUPS, ]
  p$period <- period_of(p$year)
  p <- p[p$period %in% periods, ]
  agg <- aggregate(population ~ period + age_group, data = p, FUN = sum)
  names(agg)[names(agg) == "population"] <- "person_years"
  agg$age_group <- factor(agg$age_group, levels = AGE_GROUPS)
  agg$cohort <- agg$period - AGE_MID[as.character(agg$age_group)]
  agg[order(agg$period, agg$age_group), ]
}

#' Total male population (all ages) per period, used for the "size" component.
total_population <- function(pop, alternative = "M") {
  p <- pop[pop$alternative == alternative, ]
  p$period <- period_of(p$year)
  aggregate(population ~ period, data = p, FUN = sum)
}

# ---- Model fitting ----------------------------------------------------------

#' Basis for cohort curvature: coefficients constrained to sum 0 and have
#' zero linear trend, so that drift (the linear trend) is identifiable.
cohort_basis <- function(cohorts) {
  K <- length(cohorts)
  C <- cbind(1, seq_len(K))
  Z <- MASS::Null(C)          # K x (K-2), orthonormal, columns ⟂ [1, k]
  rownames(Z) <- cohorts
  Z
}

#' Fit a projection model on the last `n_periods` observed periods.
fit_projection_model <- function(agg, method = c("constant", "drift", "apc"),
                                 n_periods = 4) {
  method <- match.arg(method)
  periods <- sort(unique(agg$period))
  use <- tail(periods, n_periods)
  d <- agg[agg$period %in% use, ]
  # Nordpred: drop age groups with very few cases (rates there are held constant)
  d$t <- (d$period - max(use)) / 5                 # 0 in last period, -1, -2 ...
  out <- list(method = method, periods = use, last_period = max(use), data = d)

  if (method == "constant") {
    last <- d[d$period == max(use), ]
    out$rate <- setNames(last$cases / last$person_years, as.character(last$age_group))
    out$cases_last <- setNames(last$cases, as.character(last$age_group))
    out$py_last <- setNames(last$person_years, as.character(last$age_group))
    return(out)
  }

  if (method == "drift") {
    fit <- glm(cases ~ 0 + age_group + t + offset(log(person_years)),
               family = poisson(), data = d)
  } else {
    # The oldest and youngest cohorts are seen in only one or two cells, so
    # their effects are very unstable. Pool them with the nearest cohort that
    # is observed in at least min(3, n_periods) cells.
    n_cells <- table(d$cohort)
    ok <- as.numeric(names(n_cells)[n_cells >= min(3, length(use))])
    d$cohort_fit <- pmin(pmax(d$cohort, min(ok)), max(ok))
    coh <- sort(unique(d$cohort_fit))
    if (length(coh) < 3) stop("Too few cohorts for APC model")
    Z <- cohort_basis(coh)
    Xc <- Z[as.character(d$cohort_fit), , drop = FALSE]
    colnames(Xc) <- paste0("coh", seq_len(ncol(Xc)))
    d <- cbind(d, Xc)
    f <- as.formula(paste("cases ~ 0 + age_group + t +",
                          paste(colnames(Xc), collapse = " + "),
                          "+ offset(log(person_years))"))
    fit <- glm(f, family = poisson(), data = d)
    out$Z <- Z
    out$cohorts <- coh
  }
  # Over-dispersion (Pearson), used to widen uncertainty (quasi-Poisson logic)
  out$dispersion <- max(1, sum(residuals(fit, type = "pearson")^2) / fit$df.residual)
  out$fit <- fit
  out$data <- d
  out
}

#' Drift multiplier per future period with Nordpred-style damping.
#' cut = c(0, .25, .5, .75, .75) means the 1st future period gets full drift,
#' the 2nd 75 %, the 3rd 50 %, the 4th and 5th 25 % of the drift increment.
damped_t <- function(n_future, cut) {
  cut <- c(cut, rep(cut[length(cut)], max(0, n_future - length(cut))))[seq_len(n_future)]
  cumsum(1 - cut)
}

#' Log-rate design for new (period, age) cells given a coefficient vector.
predict_log_rate <- function(model, newdata, beta, cut) {
  fut_periods <- sort(unique(newdata$period))
  steps <- (fut_periods - model$last_period) / 5
  tt <- if (all(steps > 0)) damped_t(max(steps), cut)[steps] else steps
  t_new <- tt[match(newdata$period, fut_periods)]
  age_coef <- beta[paste0("age_group", AGE_GROUPS)]
  lr <- age_coef[match(as.character(newdata$age_group), AGE_GROUPS)] + beta["t"] * t_new
  if (model$method == "apc") {
    gamma <- as.vector(model$Z %*% beta[paste0("coh", seq_len(ncol(model$Z)))])
    names(gamma) <- model$cohorts
    # Unobserved (younger) cohorts take the value of the youngest estimated one,
    # older ones the oldest estimated one (Nordpred convention).
    cc <- pmin(pmax(newdata$cohort, min(model$cohorts)), max(model$cohorts))
    cc <- model$cohorts[findInterval(cc, model$cohorts)]
    lr <- lr + gamma[as.character(cc)]
  }
  as.vector(lr)
}

#' Projected rates (per person-year) for future cells.
project_rates <- function(model, newdata, cut = c(0, .25, .5, .75, .75)) {
  if (model$method == "constant") {
    return(as.vector(model$rate[as.character(newdata$age_group)]))
  }
  exp(predict_log_rate(model, newdata, coef(model$fit), cut))
}

#' Scenario multiplier: annual % change in risk applied from the last observed
#' period onwards (on top of the model), e.g. more PSA testing or screening.
scenario_multiplier <- function(period, last_period, annual_pct) {
  years_ahead <- (period + 2) - (last_period + 2)   # midpoint to midpoint
  (1 + annual_pct / 100)^years_ahead
}

#' Main projection: returns one row per future period × age group.
run_projection <- function(model, fpy, cut = c(0, .25, .5, .75, .75),
                           annual_pct = 0) {
  fpy$rate <- project_rates(model, fpy, cut) *
    scenario_multiplier(fpy$period, model$last_period, annual_pct)
  fpy$cases <- fpy$rate * fpy$person_years
  fpy
}

# ---- Uncertainty: parametric bootstrap --------------------------------------

#' Prediction intervals for total cases per future period.
#' Draws model coefficients (scaled by over-dispersion) and then Poisson noise.
bootstrap_projection <- function(model, fpy, cut = c(0, .25, .5, .75, .75),
                                 annual_pct = 0, B = 300, seed = 1) {
  set.seed(seed)
  mult <- scenario_multiplier(fpy$period, model$last_period, annual_pct)
  periods <- sort(unique(fpy$period))
  sims <- matrix(NA_real_, nrow = B, ncol = length(periods))
  if (model$method == "constant") {
    for (b in seq_len(B)) {
      r <- stats::rgamma(length(model$cases_last), shape = model$cases_last + 0.5) / model$py_last
      names(r) <- names(model$cases_last)
      mu <- r[as.character(fpy$age_group)] * fpy$person_years * mult
      y <- stats::rpois(length(mu), mu)
      sims[b, ] <- tapply(y, fpy$period, sum)
    }
  } else {
    V <- vcov(model$fit) * model$dispersion
    betas <- MASS::mvrnorm(B, coef(model$fit), V)
    for (b in seq_len(B)) {
      mu <- exp(predict_log_rate(model, fpy, betas[b, ], cut)) * fpy$person_years * mult
      # Negative-binomial-ish noise if over-dispersed: Poisson-gamma mixture
      if (model$dispersion > 1.05) {
        k <- mu / (model$dispersion - 1)
        mu <- stats::rgamma(length(mu), shape = k, rate = k / mu)
      }
      y <- stats::rpois(length(mu), mu)
      sims[b, ] <- tapply(y, fpy$period, sum)
    }
  }
  data.frame(period = periods,
             lower = apply(sims, 2, stats::quantile, 0.025),
             median = apply(sims, 2, stats::quantile, 0.5),
             upper = apply(sims, 2, stats::quantile, 0.975))
}

# ---- Decomposition ----------------------------------------------------------

#' Decompose change in cases between a reference and a target period into
#' population size, age structure (ageing) and risk (rate change).
#'   N0      = Σ r0 P0
#'   N_size  = Σ r0 P0 × (Ptot1 / Ptot0)          (only more people)
#'   N_age   = Σ r0 P1                            (+ new age structure)
#'   N1      = Σ r1 P1                            (+ new rates)
#' size = N_size − N0, ageing = N_age − N_size, risk = N1 − N_age.
decompose_change <- function(r0, P0, r1, P1, Ptot0, Ptot1) {
  N0 <- sum(r0 * P0)
  N_size <- N0 * Ptot1 / Ptot0
  N_age <- sum(r0 * P1)
  N1 <- sum(r1 * P1)
  data.frame(
    component = c("reference", "size", "ageing", "risk", "target"),
    value = c(N0, N_size - N0, N_age - N_size, N1 - N_age, N1)
  )
}

# ---- Back-testing -----------------------------------------------------------

#' Fit on data up to `cutoff_period - 1`, project the hold-out periods using
#' the *observed* person-years, and compare with observed cases.
backtest <- function(agg, method, n_periods = 4, holdout = 2,
                     cut = c(0, .25, .5, .75, .75)) {
  periods <- sort(unique(agg$period))
  test_p <- tail(periods, holdout)
  train <- agg[!agg$period %in% test_p, ]
  m <- fit_projection_model(train, method, n_periods = min(n_periods, length(unique(train$period))))
  test <- agg[agg$period %in% test_p, c("period", "age_group", "cohort", "person_years", "cases")]
  names(test)[names(test) == "cases"] <- "observed"
  test$predicted <- project_rates(m, test, cut) * test$person_years
  res <- aggregate(cbind(observed, predicted) ~ period, data = test, FUN = sum)
  res$pct_error <- 100 * (res$predicted - res$observed) / res$observed
  res$method <- method
  res
}

# ---- Healthcare burden ------------------------------------------------------

#' Annual series: observed cases up to the last observed year, then projected
#' period averages linearly interpolated between period midpoints.
annual_cases <- function(obs_year, proj_period) {
  pa <- aggregate(cases ~ period, data = proj_period, FUN = sum)
  last_obs <- max(obs_year$year)
  # anchor: mean of the last observed 5-year period at its midpoint
  anchor_p <- period_of(last_obs)
  anchor <- mean(obs_year$cases[period_of(obs_year$year) == anchor_p])
  x <- c(anchor_p + 2, pa$period + 2)
  y <- c(anchor, pa$cases / 5)
  fut_years <- (last_obs + 1):(max(pa$period) + 4)
  rbind(data.frame(year = obs_year$year, cases = obs_year$cases, type = "observed"),
        data.frame(year = fut_years, cases = approx(x, y, xout = fut_years, rule = 2)$y,
                   type = "projected"))
}

#' Limited-duration prevalence: people alive with a prostate cancer diagnosis
#' made within the last `max_years` years. S(k) = (1 - annual_mort)^k.
prevalence_series <- function(ann, annual_mort = 0.06, max_years = 20) {
  S <- (1 - annual_mort)^(0:(max_years - 1))
  prev <- sapply(seq_len(nrow(ann)), function(i) {
    idx <- i - (0:(max_years - 1))
    ok <- idx >= 1
    sum(ann$cases[idx[ok]] * S[ok])
  })
  out <- data.frame(year = ann$year, prevalence = prev)
  out[out$year >= min(ann$year) + max_years - 1, ]   # drop burn-in years
}

#' Default (illustrative!) treatment mix and unit costs. Not official numbers.
default_burden_assumptions <- function() {
  data.frame(
    key = c("as", "rp", "rt", "adt", "pal"),
    share = c(0.35, 0.20, 0.25, 0.15, 0.05),
    cost_nok = c(40000, 180000, 150000, 120000, 300000)
  )
}

#' Annual burden for selected years.
burden_table <- function(ann, prev, years, assumptions, workup_nok = 30000,
                         followups_per_prev = 2, cost_followup_nok = 3000) {
  a <- ann[match(years, ann$year), ]
  p <- prev$prevalence[match(years, prev$year)]
  treat <- outer(a$cases, assumptions$share)
  colnames(treat) <- assumptions$key
  cost <- a$cases * workup_nok + as.vector(treat %*% assumptions$cost_nok) +
    p * followups_per_prev * cost_followup_nok
  data.frame(year = years, cases = a$cases, prevalence = p, treat,
             followups = p * followups_per_prev, cost_mnok = cost / 1e6)
}
