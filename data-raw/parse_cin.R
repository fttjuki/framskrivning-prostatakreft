# =============================================================================
# parse_cin.R
# Leser tekstsidene fra «Cancer in Norway» (data-raw/cin_text/, laget av
# fetch_public_data.R) og lager data/incidence.csv for prostatakreft (C61).
#
# Tabellene er delt over to sider: side A har ICD-kode, navn og aldersgruppene
# 0–4 … 30–34; side B har resten av aldersgruppene (35–39 … 85+) med radene i
# samme rekkefølge, men uten navn. Vi finner prostata-raden på side A og tar
# samme radnummer på side B.
#
# Run from repo root:  Rscript data-raw/parse_cin.R
# =============================================================================

read_page <- function(f) readLines(f, encoding = "UTF-8", warn = FALSE)
norm <- function(x) gsub("–|—", "-", x)

split_values <- function(line) {
  # values are separated by 2+ spaces; thousands use a single space ("1 522")
  v <- strsplit(trimws(line), "\\s{2,}")[[1]]
  as.numeric(gsub(" ", "", v))
}

parse_pair <- function(fa, fb) {
  a <- norm(read_page(fa)); b <- norm(read_page(fb))
  rows_a <- grep("^\\s*C[0-9]{2}", a)                      # rows with ICD codes
  i <- which(grepl("Prostate", a[rows_a]))
  stopifnot(length(i) == 1)
  hdr <- grep("35-39", b, value = TRUE)[1]
  ages <- strsplit(trimws(hdr), "\\s+")[[1]]
  num_rows <- grep("^\\s*[0-9][0-9 .]*$", b, value = TRUE)
  num_rows <- num_rows[vapply(num_rows, function(l) length(split_values(l)) == length(ages), logical(1))]
  if (length(num_rows) != length(rows_a))
    stop(sprintf("%s/%s: %d named rows but %d numeric rows", basename(fa), basename(fb),
                 length(rows_a), length(num_rows)))
  vals <- split_values(num_rows[i])
  setNames(vals, ages)
}

title_page <- function(report, kind) {
  fs <- list.files("data-raw/cin_text", sprintf("^cin%s_%s_p[0-9]+\\.txt$", report, kind), full.names = TRUE)
  rx <- if (kind == "count") "Average annual number of new cases" else "Age-specific incidence rates"
  for (f in sort(fs)) {
    txt <- gsub("\\s+", " ", paste(norm(read_page(f)), collapse = " "))
    is_male <- (grepl("males", txt) && !grepl("females", txt)) || grepl("Table\\s*[0-9]+a[. ]", txt)
    if (grepl(rx, txt) && grepl("age group", txt) && is_male) {
      pn <- as.integer(sub(".*_p([0-9]+)\\.txt$", "\\1", f))
      fb <- sprintf("data-raw/cin_text/cin%s_%s_p%03d.txt", report, kind, pn + 1)
      if (file.exists(fb)) return(c(f, fb))
    }
  }
  NULL
}

reports <- c(`2006` = "2010", `2011` = "2015", `2016` = "2020", `2021` = "2025")
out <- list()
for (p in names(reports)) {
  r <- reports[[p]]
  fc <- title_page(r, "count"); fr <- title_page(r, "rate")
  if (is.null(fc) || is.null(fr)) { message("Report ", r, ": tables not found"); next }
  cnt <- parse_pair(fc[1], fc[2]); rte <- parse_pair(fr[1], fr[2])
  stopifnot(identical(names(cnt), names(rte)))
  py <- cnt / rte * 1e5                       # person-years implied by count / rate
  ages <- names(cnt)
  old <- ages %in% c("85+", "85-89", "90-94", "95+")
  keep <- ages %in% c("40-44", "45-49", "50-54", "55-59", "60-64", "65-69", "70-74", "75-79", "80-84")
  d <- data.frame(year = as.integer(p),
                  age_group = c(ages[keep], "85+"),
                  avg_cases = c(cnt[keep], sum(cnt[old])),
                  avg_py = c(py[keep], sum(py[old])),
                  report = paste0("Cancer in Norway ", r))
  message(sprintf("%s-%d (report %s): %s cases/yr age 40+; ages read: %s",
                  p, as.integer(p) + 4, r, format(sum(d$avg_cases)), paste(ages, collapse = " ")))
  out[[p]] <- d
}
inc <- do.call(rbind, out)
inc$cases <- round(inc$avg_cases * 5)
inc$person_years <- round(inc$avg_py * 5)
write.csv(inc[, c("year", "age_group", "cases", "person_years", "report")], "data/incidence.csv", row.names = FALSE)
print(inc[, c("year", "age_group", "avg_cases", "cases", "person_years")], row.names = FALSE)
