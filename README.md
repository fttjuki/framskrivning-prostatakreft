# Framskrivning av prostatakreft i Norge 2026–2070

*Projecting prostate cancer incidence and health-service burden in Norway – an interactive R Shiny app built on public data.*

**▶ Live app:** <https://o2bchc-fttjuki.shinyapps.io/framskrivning-prostatakreft/>

> **Kun offentlige, aggregerte data.** Kreftregisteret (*Cancer in Norway*) og SSB. Ingen persondata.
> **Public aggregate data only.** Cancer Registry of Norway (*Cancer in Norway*) and Statistics Norway. No individual-level data.

---

## Norsk

### Hva er dette?
En Shiny-app som viser trinn for trinn hvordan man gjør en **framskrivning** av kreftforekomst på befolkningsnivå:
hvor mange menn i Norge som vil få prostatakreft fram mot 2070, hvor mange som vil leve med sykdommen,
og hva det betyr for helsetjenesten (behandlinger, kontroller, kostnader).

**Framskrivning ≠ prediksjon.** Individuell prediksjon svarer på «hva er risikoen for denne mannen?».
Framskrivning svarer på «hvor mange tilfeller får befolkningen i 2040?» og drives av aldring,
befolkningsvekst og endringer i risiko og diagnostikk.

### Hovedfunn (hovedalternativet, Nordpred-lignende modell)
* 2021–25: **5 344** nye tilfeller per år (observert).
* 2066–70: rundt **7 900** per år (95 % prediksjonsintervall ca. 6 300–10 000), dvs. nesten 50 % flere.
* Aldersspesifikke rater toppet seg i 2011–15 og har falt siden – økningen skyldes **aldring**, ikke økt risiko.

### Data
| Inndata | Kilde | Fil |
|---|---|---|
| Nye tilfeller og aldersspesifikke rater, menn, prostata (C61), 5-års aldersgrupper, 2006–10, 2011–15, 2016–20, 2021–25 | Kreftregisteret / FHI, *Cancer in Norway* 2010, 2015, 2020, 2025 | `data/incidence.csv` |
| Framskrevet antall menn etter ettårig alder 2026–2070, alternativ LLL / MMM / HHH | SSB tabell 14740 (PxWebApi) | `data/population.csv` |

Dataene hentes automatisk med GitHub Actions (*Actions → Fetch public data → Run workflow*):
1. `data-raw/fetch_public_data.R` laster ned rapportene (lenker i `data-raw/cin_sources.csv`), lagrer teksten fra tabellsidene i
   `data-raw/cin_text/`, og henter SSB-tabellen.
2. `data-raw/parse_cin.R` leser tabellene og lager `data/incidence.csv`. Personår = tilfeller / rate × 100 000.

Alt er sporbart: tallene i `data/incidence.csv` kan sjekkes mot tekstfilene og mot rapportene.
Begrensninger: personår for de minste cellene er omtrentlige (ratene er avrundet); 2001–05-rapporten kunne ikke leses maskinelt,
så modellene bruker fire perioder.

### Innhold i appen
| Fane | Hva den viser |
|---|---|
| 1 · Intro | Framskrivning vs. prediksjon, de fem trinnene |
| 2 · Data | Befolkning (SSB L/M/H), observerte aldersspesifikke rater 2006–2025 |
| 3 · Modell | Konstante rater, Poisson alder-drift, Nordpred-lignende alder-drift-kohort (APC) med demping av trend |
| 4 · Resultater | Framskrevne tilfeller 2026–2070 med 95 % prediksjonsintervall (parametrisk bootstrap) |
| 5 · Dekomponering | Endring fordelt på befolkningsvekst, aldring og risikoendring (Bray & Møller 2006) |
| 6 · Helsetjenestebyrde | Behandlinger, 20-års prevalens, kontroller og grove kostnader (justerbare, illustrative antakelser) |
| 7 · Scenarier | 3 metoder × 3 befolkningsalternativer × 3 risikoscenarier |
| 8 · Validering | Tilbaketesting: tilpasset 2006–2020, framskrevet 2021–25 |
| 9 · Om | Data, kilder, referanser |

Appen kan veksles mellom **norsk og engelsk**.

### Kjør lokalt
```r
install.packages(c("shiny", "bslib", "ggplot2"))   # MASS følger med R
shiny::runApp()                                    # fra rotmappa i repoet
```
Tester: `Rscript tests/test_projection.R`

### Publiser på shinyapps.io (gratis konto)
**Automatisk (anbefalt):**
1. shinyapps.io → *Account → Tokens* → **Show** → **Show secret** → **Copy to clipboard**
   (kopierer hele linja `rsconnect::setAccountInfo(name=..., token=..., secret=...)`).
2. GitHub → *Settings → Secrets and variables → Actions → New repository secret*:
   Name = `SHINYAPPS_SETUP`, Secret = lim inn hele linja → *Add secret*.
3. Workflowen *Deploy to shinyapps.io* publiserer appen ved hver endring i `app.R`, `R/` eller `data/`
   (eller manuelt via *Actions → Run workflow*).

**Manuelt fra R:**
```r
install.packages("rsconnect")
rsconnect::setAccountInfo(name = "<kontonavn>", token = "<token>", secret = "<secret>")
rsconnect::deployApp(appName = "framskrivning-prostatakreft",
                     appFiles = c("app.R", "R", "data"))
```
Lenken blir `https://<kontonavn>.shinyapps.io/framskrivning-prostatakreft/`.

Token og secret skal **aldri** legges i repoet (`.Renviron` og `rsconnect/` er i `.gitignore`).

---

## English

### Methods
* **Constant rates:** latest age-specific rates (2021–25) × projected population (demography-only reference).
* **Poisson age-drift:** `log E[cases] = log(PY) + α_age + δ·period`.
* **Nordpred-like APC:** `log E[cases] = log(PY) + α_age + δ·period + γ_cohort`, with cohort curvature
  constrained to zero sum and zero slope (so drift is identifiable), extreme cohorts pooled, and drift damped
  in future periods (0/25/50/75 % — Nordpred "cuttrend"). Simplification: log link instead of Nordpred's power-5 link.
* **Uncertainty:** parametric bootstrap of model coefficients (variance scaled by Pearson over-dispersion)
  plus Poisson/negative-binomial noise. Population uncertainty is shown with the SSB low/main/high alternatives.
* **Decomposition:** change split into population size (men 40+), ageing and risk (Bray & Møller 2006).
* **Burden:** treatment mix, 20-year limited-duration prevalence, follow-up visits and costs
  (**illustrative** assumptions, editable in the app).
* **Back-testing:** fit to 2006–2020, project 2021–25 with known person-years, compare with observed.

### Repository structure
```
app.R                          Shiny app
R/projection_functions.R       projection, bootstrap, decomposition, burden, back-test
R/i18n.R                       Norwegian / English text
data/                          inputs used by the app (CSV)
data-raw/fetch_public_data.R   downloads reports + SSB table (run by GitHub Actions)
data-raw/parse_cin.R           parses report tables into data/incidence.csv
data-raw/cin_text/             text of the report table pages (audit trail)
.github/workflows/             "Fetch public data" workflow
tests/test_projection.R        sanity tests
```

### References
* Cancer Registry of Norway / Norwegian Institute of Public Health. *Cancer in Norway* 2010, 2015, 2020, 2025.
* Statistics Norway (SSB). Table 14740: Projected population 1 January by sex, age, immigrant category, alternative and year.
* Møller B, Fekjær H, Hakulinen T, et al. Prediction of cancer incidence in the Nordic countries: empirical comparison of different approaches. *Stat Med* 2003;22:2751–66.
* Møller B, Fekjær H, Hakulinen T, et al. Prediction of cancer incidence in the Nordic countries up to the year 2020. *Eur J Cancer Prev* 2002;11 Suppl 1:S1–96.
* Bray F, Møller B. Predicting the future burden of cancer. *Nat Rev Cancer* 2006;6:63–74.

### Author
Tingting Feng – epidemiologist / biostatistician, NTNU. Code licence: MIT. Data belong to their sources.
