# =============================================================================
# fetch_public_data.R
# Laster ned OFFENTLIGE, aggregerte data og lager data/incidence.csv og
# data/population.csv. Downloads PUBLIC aggregate data.
#
# Kilder / sources
#   * Kreftregisteret (FHI): «Cancer in Norway» årsrapporter, tabellene
#     «Average annual number of new cases by primary site and five-year age
#     group» og «Age-specific incidence rates per 100 000 person-years by
#     primary site and five-year age group», menn, prostata (ICD-10 C61).
#     Én rapport per 5-års periode.
#   * Statistisk sentralbyrå (SSB), PxWebApi: nasjonale befolkningsframskrivinger
#     (menn etter ettårig alder, alternativ lav / hoved / høy).
#
# Kjøres av GitHub Actions (.github/workflows/fetch-data.yml) eller lokalt:
#   Rscript data-raw/fetch_public_data.R
# =============================================================================

suppressPackageStartupMessages({
  library(pdftools)
  library(httr)
  library(jsonlite)
})

dir.create("data", showWarnings = FALSE)
dir.create("data-raw/cache", showWarnings = FALSE, recursive = TRUE)
log <- function(...) cat(sprintf(...), "\n", sep = "")

# ---- 1. Cancer in Norway reports ---------------------------------------------
# One report per 5-year period; each reports the latest 5 years by age group.
CIN <- read.csv("data-raw/cin_sources.csv", stringsAsFactors = FALSE)

download_pdf <- function(url, dest) {
  if (file.exists(dest) && file.size(dest) > 1e5) return(TRUE)
  r <- try(GET(url, write_disk(dest, overwrite = TRUE), timeout(120),
               user_agent("Mozilla/5.0 (research script)")), silent = TRUE)
  ok <- !inherits(r, "try-error") && status_code(r) == 200 && file.size(dest) > 1e5
  if (!ok) unlink(dest)
  ok
}

num <- function(x) as.numeric(gsub(",", ".", gsub("[^0-9.,-]", "", x)))

#' Find the prostate row in an age table on a page. Returns numeric vector and
#' the age-group header found on that page.
parse_age_table <- function(pages, title_regex) {
  hits <- which(grepl(title_regex, pages, ignore.case = TRUE) &
                  grepl("male", pages, ignore.case = TRUE) &
                  !grepl("female", substr(pages, 1, 400), ignore.case = TRUE))
  for (h in hits) {
    lines <- strsplit(pages[h], "\n")[[1]]
    pl <- grep("^\\s*(C61\\s+)?Prostate|Prostate\\s+C61|C61\\s+Prostate", lines, value = TRUE)
    if (!length(pl)) next
    hdr <- grep("0\\s*-\\s*4|00-04|0-04", lines, value = TRUE)[1]
    vals <- regmatches(pl[1], gregexpr("[0-9]+[.,]?[0-9]*", pl[1]))[[1]]
    vals <- vals[vals != "61"]                 # drop the ICD code
    return(list(page = h, line = pl[1], header = hdr, values = num(vals)))
  }
  NULL
}

inc_rows <- list()
for (i in seq_len(nrow(CIN))) {
  s <- CIN[i, ]
  dest <- file.path("data-raw/cache", paste0("cin", s$report_year, ".pdf"))
  urls <- strsplit(s$urls, " ")[[1]]
  got <- FALSE
  for (u in urls) if (download_pdf(u, dest)) { got <- TRUE; log("OK   %s <- %s", s$period, u); break }
  if (!got) { log("FAIL %s: could not download any of %s", s$period, s$urls); next }
  pages <- pdf_text(dest)
  cnt <- parse_age_table(pages, "average annual number of new cases.*(five-year|5-year) age group")
  rte <- parse_age_table(pages, "age-specific incidence rates.*(five-year|5-year) age group")
  log("---- %s (report %s, %d pages)", s$period, s$report_year, length(pages))
  for (nm in c("cnt", "rte")) {
    x <- get(nm)
    if (is.null(x)) { log("  %s: NOT FOUND", nm); next }
    log("  %s page %d\n  header: %s\n  line:   %s\n  values (%d): %s", nm, x$page, x$header, x$line,
        length(x$values), paste(x$values, collapse = " "))
  }
  if (is.null(cnt) || is.null(rte)) next
  inc_rows[[s$period]] <- list(period = as.integer(substr(s$period, 1, 4)), cnt = cnt$values, rte = rte$values)
}

#' Collapse to 40-44, ..., 85+ using the column layout of each report.
#' Layout: [total?] 0-4 ... 85+ (18 groups) or ... 85-89 90-94 95+ (20 groups).
to_age_groups <- function(cnt, rte) {
  n <- length(cnt)
  ng <- if (n %in% c(20, 21)) 20 else 18
  cnt <- tail(cnt, ng); rte <- tail(rte, ng)
  py <- ifelse(rte > 0, cnt / rte * 1e5, NA)
  idx40 <- 9                                       # 40-44 is the 9th group
  out_c <- cnt[idx40:17]; out_py <- py[idx40:17]    # 40-44 ... 80-84
  out_c <- c(out_c, sum(cnt[18:ng])); out_py <- c(out_py, sum(py[18:ng], na.rm = TRUE))
  data.frame(age_group = c("40-44", "45-49", "50-54", "55-59", "60-64", "65-69",
                           "70-74", "75-79", "80-84", "85+"),
             cases = out_c, person_years = out_py)
}

if (length(inc_rows)) {
  inc <- do.call(rbind, lapply(inc_rows, function(r) {
    d <- to_age_groups(r$cnt, r$rte)
    d$period <- r$period
    d
  }))
  # file format used by the app: one row per period, totals over 5 years,
  # stored with year = first year of period
  out <- data.frame(year = inc$period, age_group = inc$age_group,
                    cases = round(inc$cases * 5), person_years = round(inc$person_years * 5))
  write.csv(out, "data/incidence.csv", row.names = FALSE)
  log("Wrote data/incidence.csv (%d rows)", nrow(out))
}

# ---- 2. SSB population projections ------------------------------------------
ssb_meta <- function(tab) {
  r <- GET(paste0("https://data.ssb.no/api/v0/no/table/", tab), timeout(60))
  if (status_code(r) != 200) return(NULL)
  fromJSON(content(r, "text", encoding = "UTF-8"), simplifyVector = FALSE)
}
for (tab in c("14288", "14282", "14740", "13599")) {
  m <- ssb_meta(tab)
  if (is.null(m)) { log("SSB %s: no metadata", tab); next }
  log("SSB %s: %s", tab, m$title)
  for (v in m$variables) log("   %s (%s): %d values, e.g. %s", v$code, v$text, length(v$values),
                             paste(head(paste0(v$values, "=", v$valueTexts), 6), collapse = "; "))
}
