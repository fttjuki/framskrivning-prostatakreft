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

# Dump the text of the age-table pages so that parsing is transparent and
# reproducible (data-raw/cin_text/). Tables often span several pages.
dir.create("data-raw/cin_text", showWarnings = FALSE)
for (i in seq_len(nrow(CIN))) {
  s <- CIN[i, ]
  dest <- file.path("data-raw/cache", paste0("cin", s$report_year, ".pdf"))
  urls <- strsplit(s$urls, " ")[[1]]
  got <- FALSE
  for (u in urls) if (download_pdf(u, dest)) { got <- TRUE; log("OK   %s <- %s", s$period, u); break }
  if (!got) { log("FAIL %s: could not download any of %s", s$period, s$urls); next }
  pages <- pdf_text(dest)
  log("---- %s (report %s, %d pages)", s$period, s$report_year, length(pages))
  for (kind in c("count", "rate")) {
    rx <- if (kind == "count") "average annual number of new cases.{0,80}(five-year|5-year|five year) age group"
          else "age-specific incidence rates.{0,80}(five-year|5-year|five year) age group"
    flat <- gsub("\\s+", " ", pages)
    hits <- which(grepl(rx, flat, ignore.case = TRUE))
    log("  %s pages matching title: %s", kind, paste(hits, collapse = ","))
    keep <- unique(unlist(lapply(hits, function(h) h:min(h + 3, length(pages)))))
    keep <- keep[grepl("Prostate", pages[keep]) & !grepl("females", pages[keep], ignore.case = TRUE)]
    for (k in keep) writeLines(pages[k], sprintf("data-raw/cin_text/cin%s_%s_p%03d.txt", s$report_year, kind, k))
    log("  %s pages with a prostate row written: %s", kind, paste(keep, collapse = ","))
  }
}

# ---- 2. SSB population projections ------------------------------------------
# Table 14740: Framskrevet folkemengde 1. januar, etter kjønn, alder,
# innvandringskategori, alternativ og år (national projections, latest round).
ssb_query <- list(
  query = list(
    list(code = "Kjonn", selection = list(filter = "item", values = list("1"))),
    list(code = "Alder", selection = list(filter = "all", values = list("*"))),
    list(code = "InnvandrLandbakgr", selection = list(filter = "item", values = list("00"))),
    list(code = "Framskriv", selection = list(filter = "item", values = list("LLL", "MMM", "HHH"))),
    list(code = "ContentsCode", selection = list(filter = "item", values = list("Folkemengde"))),
    list(code = "Tid", selection = list(filter = "item", values = as.list(as.character(2026:2070))))
  ),
  response = list(format = "json-stat2")
)
r <- POST("https://data.ssb.no/api/v0/no/table/14740", body = toJSON(ssb_query, auto_unbox = TRUE),
          content_type_json(), timeout(120))
log("SSB 14740 status %d", status_code(r))
js <- fromJSON(content(r, "text", encoding = "UTF-8"), simplifyVector = FALSE)
ids <- unlist(js$id); size <- unlist(js$size)
cats <- lapply(ids, function(d) names(js$dimension[[d]]$category$index)[order(unlist(js$dimension[[d]]$category$index))])
names(cats) <- ids
grid <- expand.grid(rev(cats), stringsAsFactors = FALSE)   # json-stat: last dimension varies fastest
grid <- grid[, rev(names(grid))]
grid$value <- vapply(js$value, function(v) if (is.null(v)) NA_real_ else as.numeric(v), numeric(1))
grid$age <- as.numeric(gsub("[^0-9]", "", grid$Alder))
age_breaks <- c(seq(0, 85, 5), Inf)
age_labels <- c(paste0(seq(0, 80, 5), "-", seq(4, 84, 5)), "85+")
grid$age_group <- as.character(cut(grid$age, age_breaks, labels = age_labels, right = FALSE))
alt_map <- c(LLL = "L", MMM = "M", HHH = "H")
pop <- aggregate(value ~ Tid + age_group + Framskriv, data = grid, FUN = sum)
pop <- data.frame(year = as.integer(pop$Tid), age_group = pop$age_group,
                  population = round(pop$value), alternative = alt_map[pop$Framskriv])
pop <- pop[order(pop$alternative, pop$year, match(pop$age_group, age_labels)), ]
write.csv(pop, "data/population.csv", row.names = FALSE)
log("Wrote data/population.csv (%d rows). Men total 2026 (M): %s; 2070 (M): %s", nrow(pop),
    sum(pop$population[pop$year == 2026 & pop$alternative == "M"]),
    sum(pop$population[pop$year == 2070 & pop$alternative == "M"]))
