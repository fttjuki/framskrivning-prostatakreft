# =============================================================================
# simulate_data.R
# Lager SIMULERTE data for demonstrasjon av framskrivning (projection).
# Creates SIMULATED data for demonstrating cancer incidence projection.
#
# INGEN ekte persondata, INGEN HUNT-data. No real individual data, no HUNT data.
# Nivåene er grovt kalibrert slik at de ligner publiserte, aggregerte tall for
# Norge (Kreftregisteret «Cancer in Norway», SSB befolkningsframskrivinger),
# men tallene er IKKE offisielle og skal ikke siteres som fakta.
#
# Output:
#   data/population.csv : menn, 5-års aldersgrupper, år 1995-2069, Trøndelag (simulert),
#                         alternativ L / M / H (lav / middels / høy), som SSB.
#   data/incidence.csv  : prostatakrefttilfeller per år og aldersgruppe 1995-2024.
#
# Run from repo root:  Rscript data-raw/simulate_data.R
# =============================================================================

set.seed(20261129)

age_breaks <- c(seq(0, 85, 5), Inf)
age_labels <- c(paste0(seq(0, 80, 5), "-", seq(4, 84, 5)), "85+")

# ---- 1. Cohort-component population model (single years, men) --------------
years_all <- 1890:2069
# Region: Trøndelag (approx. 8.7 % of Norway's population)
REGION_SHARE <- 0.087
ages      <- 0:100

births <- function(y, alt = "M") {
  # Rough shape of Norwegian male births (thousands): stylised, not official.
  b <- approx(
    x = c(1890, 1920, 1935, 1946, 1950, 1970, 1983, 1990, 2009, 2020, 2024),
    y = c(31,   31,   23,   36,   33,   34,   26,   31,   32,   27,   27),
    xout = min(y, 2024), rule = 2
  )$y * 1000 * REGION_SHARE
  if (y > 2024) {
    target <- c(L = 23000, M = 28000, H = 32000)[[alt]] * REGION_SHARE
    w <- min(1, (y - 2024) / 15)
    b <- (1 - w) * b + w * target
  }
  b
}

gompertz_a <- function(y, alt = "M") {
  # log baseline hazard; declines over calendar time (mortality improvement)
  base <- -10.2
  if (y <= 1995) return(exp(base + 0.012 * (1995 - y)))
  if (y <= 2024) return(exp(base - 0.017 * (y - 1995)))
  imp <- c(L = 0.004, M = 0.008, H = 0.012)[[alt]]
  exp(base - 0.017 * (2024 - 1995) - imp * (y - 2024))
}

net_migration <- function(y, alt = "M") {
  total <- if (y < 1995) 1000 else if (y < 2006) 3000 else if (y < 2017) 15000 else if (y <= 2024) 8000
           else c(L = 3000, M = 7000, H = 12000)[[alt]]
  total <- total * REGION_SHARE
  w <- dnorm(ages, mean = 27, sd = 7)
  w[ages < 15 | ages > 55] <- 0
  total * w / sum(w)
}

simulate_population <- function(alt = "M") {
  pop <- matrix(0, nrow = length(years_all), ncol = length(ages),
                dimnames = list(years_all, ages))
  pop[1, 1] <- births(years_all[1], alt)
  for (i in 2:length(years_all)) {
    y   <- years_all[i]
    prv <- pop[i - 1, ]
    haz <- 0.0005 + gompertz_a(y, alt) * exp(0.095 * ages)
    haz[1] <- 0.006 * exp(-0.04 * (y - 1950))  # infant mortality
    surv <- exp(-pmin(haz, 5))
    new <- numeric(length(ages))
    new[2:length(ages)] <- prv[1:(length(ages) - 1)] * surv[1:(length(ages) - 1)]
    new[length(ages)] <- new[length(ages)] + prv[length(ages)] * surv[length(ages)]
    new[1] <- births(y, alt)
    new <- pmax(new + net_migration(y, alt), 0)
    pop[i, ] <- new
  }
  keep <- years_all >= 1995
  pop <- pop[keep, ]
  grp <- cut(ages, age_breaks, labels = age_labels, right = FALSE)
  out <- t(apply(pop, 1, function(r) tapply(r, grp, sum)))
  data.frame(
    year = rep(as.integer(rownames(out)), times = ncol(out)),
    age_group = rep(colnames(out), each = nrow(out)),
    population = round(as.vector(out)),
    alternative = alt
  )
}

pop <- do.call(rbind, lapply(c("L", "M", "H"), simulate_population))
# Historical years (<= 2024) are identical across alternatives (as for SSB).
pop <- pop[order(pop$alternative, pop$year, match(pop$age_group, age_labels)), ]

# ---- 2. Simulated prostate cancer incidence 1995-2024 ------------------------
# "True" rates per 100 000 person-years around 2020, by 5-year age group.
rate_2020 <- c(`40-44` = 3, `45-49` = 15, `50-54` = 65, `55-59` = 210,
               `60-64` = 460, `65-69` = 820, `70-74` = 1020, `75-79` = 920,
               `80-84` = 820, `85+` = 760)

# Period effect: PSA-testing era (rise to ~2008, fall, then slight rise again).
period_effect <- function(y) {
  approx(c(1995, 2001, 2008, 2015, 2020, 2024),
         c(0.70, 0.90, 1.18, 0.95, 1.00, 1.04), xout = y)$y
}
# Mild birth-cohort effect: later cohorts somewhat higher risk.
cohort_effect <- function(c) exp(0.004 * (c - 1950))

age_mid <- c(seq(42, 82, 5), 87)
names(age_mid) <- names(rate_2020)

inc <- subset(pop, alternative == "M" & year <= 2024 & age_group %in% names(rate_2020))
inc$rate_true <- with(inc, rate_2020[age_group] / 1e5 *
                        period_effect(year) / period_effect(2020) *
                        cohort_effect(year - age_mid[age_group]) /
                        cohort_effect(2020 - age_mid[age_group]))
inc$cases <- rpois(nrow(inc), inc$rate_true * inc$population)
inc <- inc[, c("year", "age_group", "cases", "population")]
names(inc)[names(inc) == "population"] <- "person_years"

dir.create("data", showWarnings = FALSE)
write.csv(pop, "data/population.csv", row.names = FALSE)
write.csv(inc, "data/incidence.csv", row.names = FALSE)

cat("Cases per year (simulated):\n")
print(tapply(inc$cases, inc$year, sum))
cat("\nMen 70+ (M alternative), selected years:\n")
p70 <- subset(pop, alternative == "M" & age_group %in% c("70-74", "75-79", "80-84", "85+"))
print(tapply(p70$population, p70$year, sum)[c("1995", "2024", "2045", "2069")])
