# Framskrivning av prostatakreft i Trøndelag 2025–2070

*Projecting prostate cancer incidence and health-service burden in Trøndelag, Norway – an interactive R Shiny demonstration.*

> **Alle data i dette repoet er simulerte.** Ingen HUNT-data og ingen persondata er brukt eller publisert.
> **All data in this repository are simulated.** No HUNT data and no individual-level data are used or published.

---

## Norsk

### Hva er dette?
En Shiny-app som viser trinn for trinn hvordan man gjør en **framskrivning** av kreftforekomst på befolkningsnivå:
hvor mange menn i Trøndelag som vil få prostatakreft fram mot 2070, hvor mange som vil leve med sykdommen,
og hva det betyr for helsetjenesten (behandlinger, kontroller, kostnader).

**Framskrivning ≠ prediksjon.** Individuell prediksjon svarer på «hva er risikoen for denne mannen?».
Framskrivning svarer på «hvor mange tilfeller får befolkningen i 2040?» og drives av aldring,
befolkningsvekst og endringer i risiko og diagnostikk.

### Innhold i appen
| Fane | Hva den viser |
|---|---|
| 1 · Intro | Framskrivning vs. prediksjon, de fem trinnene |
| 2 · Data | Befolkning (SSB-stil L/M/H-alternativer), observerte aldersspesifikke rater 1995–2024 |
| 3 · Modell | Konstante rater, Poisson alder-drift, Nordpred-lignende alder-drift-kohort (APC) med demping av trend |
| 4 · Resultater | Framskrevne tilfeller 2025–2069 med 95 % prediksjonsintervall (parametrisk bootstrap) |
| 5 · Dekomponering | Endring fordelt på befolkningsvekst, aldring og risikoendring (Bray & Møller 2006) |
| 6 · Helsetjenestebyrde | Behandlinger, 20-års prevalens, kontroller og grove kostnader (justerbare antakelser) |
| 7 · Scenarier | 3 metoder × 3 befolkningsalternativer × 3 risikoscenarier |
| 8 · Validering | Tilbaketesting: tilpasset t.o.m. 2014, framskrevet 2015–24 |
| 9 · Om | Data, personvern, referanser |

Appen kan veksles mellom **norsk og engelsk**.

### Kjør lokalt
```r
install.packages(c("shiny", "bslib", "ggplot2"))   # MASS følger med R
shiny::runApp()                                    # fra rotmappa i repoet
```
Tester: `Rscript tests/test_projection.R`

### Publiser på shinyapps.io (gratis konto)
1. Lag konto på <https://www.shinyapps.io> og gå til *Account → Tokens → Show → Copy to clipboard*.
2. I R:
```r
install.packages("rsconnect")
rsconnect::setAccountInfo(name = "<kontonavn>", token = "<token>", secret = "<secret>")
rsconnect::deployApp(appName = "framskrivning-prostatakreft-trondelag",
                     appFiles = c("app.R", "R", "data"))
```
3. Lenken blir `https://<kontonavn>.shinyapps.io/framskrivning-prostatakreft-trondelag/` – den kan deles med arbeidsgivere.

Token og secret skal **aldri** legges i repoet (`.Renviron` og `rsconnect/` er i `.gitignore`).

### Bruke ekte data
| Inndata | Offentlig kilde | Format (`data/*.csv`) |
|---|---|---|
| Insidens | Kreftregisteret (Statistikkbank, *Cancer in Norway*), NORDCAN | `year, age_group, cases, person_years` |
| Befolkning | SSB tabell 14288 (framskrevet folkemengde etter region, kjønn, alder; alternativ LLML / MMMM / HHMH) og 07459 (historisk) | `year, age_group, population, alternative` (L/M/H) |

Bytt ut de to CSV-filene og start appen på nytt. Aldersgrupper: `0-4`, …, `80-84`, `85+`.

### HUNT-data
Ekte HUNT-data forlater **aldri** HUNT Cloud. `hunt-cloud/hunt_cloud_template.R` viser hvordan HUNT-baserte
rater (HUNT koblet til Kreftregisteret) kan lages og brukes i framskrivningen *inne i* HUNT Cloud.
Kun aggregerte resultater som er godkjent etter HUNTs eksportrutiner (små celler skjult) kan tas ut.
Merk at HUNT-deltakere er friskere enn befolkningen og dekker Nord-Trøndelag, så HUNT-rater bør kalibreres
mot Kreftregisteret før man framskriver for hele Trøndelag.

---

## English

### What is this?
A Shiny app demonstrating, step by step, how to **project** cancer incidence at population level:
how many men in Trøndelag will be diagnosed with prostate cancer up to 2070, how many will live with the
disease, and what this means for health services.

### Methods
* **Constant rates:** latest age-specific rates × projected population (demography-only reference).
* **Poisson age-drift:** `log E[cases] = log(PY) + α_age + δ·period`.
* **Nordpred-like APC:** `log E[cases] = log(PY) + α_age + δ·period + γ_cohort` with cohort curvature
  constrained to zero sum and zero slope (so drift is identifiable), fitted to the last 4 five-year periods,
  extreme cohorts pooled, drift damped in the future (0/25/50/75 % — Nordpred "cuttrend").
  Simplification: log link instead of Nordpred's power-5 link.
* **Uncertainty:** parametric bootstrap of model coefficients (variance scaled by Pearson over-dispersion)
  plus Poisson/negative-binomial noise. Population uncertainty is handled by L/M/H alternatives.
* **Decomposition:** change split into population size, ageing and risk (Bray & Møller 2006).
* **Burden:** treatment mix, 20-year limited-duration prevalence, follow-up visits and costs
  (**illustrative** assumptions, editable in the app).
* **Back-testing:** fit to 1995–2014, project 2015–24, compare. In the simulated data, trend models fitted
  across the PSA-testing wave overshoot – the classic prostate-cancer projection pitfall.

### Repository structure
```
app.R                         Shiny app
R/projection_functions.R      projection, bootstrap, decomposition, burden, back-test
R/i18n.R                      Norwegian / English text
data/                         simulated inputs (CSV)
data-raw/simulate_data.R      how the simulated data were generated
hunt-cloud/                   template to run inside HUNT Cloud (no data)
tests/test_projection.R       sanity tests
```

### References
* Møller B, Fekjær H, Hakulinen T, et al. Prediction of cancer incidence in the Nordic countries: empirical comparison of different approaches. *Stat Med* 2003;22:2751–66.
* Møller B, Fekjær H, Hakulinen T, et al. Prediction of cancer incidence in the Nordic countries up to the year 2020. *Eur J Cancer Prev* 2002;11 Suppl 1:S1–96.
* Bray F, Møller B. Predicting the future burden of cancer. *Nat Rev Cancer* 2006;6:63–74.
* Cancer Registry of Norway. *Cancer in Norway* (annual report).
* Statistics Norway (SSB). National population projections, table 14288.
* NORDCAN – Cancer statistics for the Nordic countries (IARC).

### Author
Tingting Feng – epidemiologist / biostatistician, NTNU. Licence: MIT.
