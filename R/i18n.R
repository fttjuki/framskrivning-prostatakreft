# =============================================================================
# i18n.R – norsk / English tekster for appen
# =============================================================================

TXT <- list(
  # ---- Inputs ---------------------------------------------------------------
  in_method = c(no = "Metode", en = "Method"),
  in_nper = c(no = "Antall 5-års perioder i modellen", en = "Number of 5-year periods in the model"),
  in_cut = c(no = "Demping av trend", en = "Trend damping"),
  in_alt = c(no = "Befolkningsalternativ (SSB-stil)", en = "Population alternative (SSB style)"),
  in_pct = c(no = "Scenario: ekstra endring i risiko (% per år)", en = "Scenario: extra change in risk (% per year)"),
  in_mort = c(no = "Årlig dødelighet blant pasienter (%)", en = "Annual mortality among patients (%)"),
  in_workup = c(no = "Utredning per nytt tilfelle (NOK)", en = "Diagnostic work-up per new case (NOK)"),
  in_fu = c(no = "Kontroller per person i live med diagnose per år", en = "Follow-up visits per person living with diagnosis per year"),
  in_fu_cost = c(no = "Kostnad per kontroll (NOK)", en = "Cost per follow-up visit (NOK)"),
  m_constant = c(no = "Konstante rater", en = "Constant rates"),
  m_drift = c(no = "Poisson alder-drift", en = "Poisson age-drift"),
  m_apc = c(no = "Nordpred-lignende APC", en = "Nordpred-like APC"),
  cut_nordpred = c(no = "Nordpred-standard (0, 25, 50, 75 %)", en = "Nordpred default (0, 25, 50, 75 %)"),
  cut_none = c(no = "Ingen demping", en = "No damping"),
  cut_strong = c(no = "Sterk demping", en = "Strong damping"),
  alt_L = c(no = "Lav (L)", en = "Low (L)"),
  alt_M = c(no = "Middels (M)", en = "Main (M)"),
  alt_H = c(no = "Høy (H)", en = "High (H)"),
  sidebar_note = c(
    no = "<b>Kun offentlige, aggregerte data:</b> Kreftregisteret (<i>Cancer in Norway</i> 2010–2025) og SSB tabell 14740. Ingen persondata.",
    en = "<b>Public aggregate data only:</b> Cancer Registry of Norway (<i>Cancer in Norway</i> 2010–2025) and Statistics Norway table 14740. No individual data."),

  # ---- Intro ----------------------------------------------------------------
  intro_html = c(
    no = '
<div class="container-fluid" style="max-width:980px">
<h2>Hvor mange menn i Norge vil få prostatakreft fram mot 2070?</h2>
<p class="lead">Denne appen viser trinn for trinn hvordan man gjør en <b>framskrivning</b> av kreftforekomst:
hvor mange nye tilfeller, hvor mange som lever med sykdommen, og hva det betyr for helsetjenesten.</p>
<h4>Framskrivning er ikke det samme som prediksjon</h4>
<table class="table table-sm">
<thead><tr><th></th><th>Individuell prediksjon</th><th>Framskrivning (projection)</th></tr></thead>
<tbody>
<tr><td><b>Spørsmål</b></td><td>Hva er risikoen for <i>denne mannen</i>?</td><td>Hvor mange tilfeller får <i>befolkningen</i> i 2040?</td></tr>
<tr><td><b>Enhet</b></td><td>Person</td><td>Aldersgruppe × kalenderperiode</td></tr>
<tr><td><b>Typiske modeller</b></td><td>Logistisk/Cox, ML, PSA-baserte risikokalkulatorer</td><td>Rate × framskrevet befolkning, Poisson alder-periode-kohort (Nordpred), scenarier</td></tr>
<tr><td><b>Viktigste drivere</b></td><td>Biomarkører, alder, familiehistorie</td><td>Aldring, befolkningsvekst, endring i risiko og diagnostikk (PSA)</td></tr>
<tr><td><b>Brukes til</b></td><td>Klinisk beslutning</td><td>Kapasitets- og budsjettplanlegging, forebygging</td></tr>
</tbody></table>
<h4>Fem trinn</h4>
<ol>
<li><b>Data</b> – aldersspesifikke rater (kreftregisteret) og befolkningsframskrivinger (SSB).</li>
<li><b>Modell</b> – velg hvordan ratene skal se ut i framtiden: konstante, eller med trend (Poisson / Nordpred).</li>
<li><b>Resultat</b> – rate × framtidig befolkning = forventede tilfeller, med usikkerhetsintervall.</li>
<li><b>Dekomponering</b> – hvor mye skyldes flere menn, eldre menn og endret risiko?</li>
<li><b>Helsetjenestebyrde, scenarier og validering</b> – behandlinger, kontroller og kostnader; følsomhet for antakelser; tilbaketesting.</li>
</ol>
<p>Bruk menyen til venstre for å endre metode, befolkningsalternativ og scenario. Alle figurer oppdateres.</p>
<div class="alert alert-info"><b>Data:</b> Alle tall bygger på <b>offentlige, aggregerte data</b>: Kreftregisterets årsrapporter <i>Cancer in Norway</i>
(prostatakreft, ICD-10 C61, 2006–2025) og SSBs nasjonale befolkningsframskrivinger (tabell 14740). Se fanen <i>Om</i> for kilder.</div>
</div>',
    en = '
<div class="container-fluid" style="max-width:980px">
<h2>How many men in Norway will get prostate cancer up to 2070?</h2>
<p class="lead">This app shows step by step how to make a <b>projection</b> of cancer incidence:
how many new cases, how many people living with the disease, and what it means for health services.</p>
<h4>Projection is not the same as prediction</h4>
<table class="table table-sm">
<thead><tr><th></th><th>Individual risk prediction</th><th>Projection (framskrivning)</th></tr></thead>
<tbody>
<tr><td><b>Question</b></td><td>What is the risk for <i>this man</i>?</td><td>How many cases will the <i>population</i> have in 2040?</td></tr>
<tr><td><b>Unit</b></td><td>Person</td><td>Age group × calendar period</td></tr>
<tr><td><b>Typical models</b></td><td>Logistic/Cox, ML, PSA risk calculators</td><td>Rate × projected population, Poisson age-period-cohort (Nordpred), scenarios</td></tr>
<tr><td><b>Main drivers</b></td><td>Biomarkers, age, family history</td><td>Ageing, population growth, change in risk and diagnostics (PSA)</td></tr>
<tr><td><b>Used for</b></td><td>Clinical decisions</td><td>Capacity and budget planning, prevention</td></tr>
</tbody></table>
<h4>Five steps</h4>
<ol>
<li><b>Data</b> – age-specific rates (cancer registry) and population projections (Statistics Norway).</li>
<li><b>Model</b> – choose how future rates behave: constant, or with a trend (Poisson / Nordpred).</li>
<li><b>Result</b> – rate × future population = expected cases, with uncertainty.</li>
<li><b>Decomposition</b> – how much is due to more men, older men and changed risk?</li>
<li><b>Health-service burden, scenarios and validation</b> – treatments, follow-up and costs; sensitivity; back-testing.</li>
</ol>
<p>Use the panel on the left to change method, population alternative and scenario. All figures update.</p>
<div class="alert alert-info"><b>Data:</b> All numbers are based on <b>public aggregate data</b>: the annual reports from the Cancer Registry of Norway, <i>Cancer in Norway</i>
(prostate cancer, ICD-10 C61, 2006–2025) and the national population projections from Statistics Norway (table 14740). See the <i>About</i> tab for sources.</div>
</div>'),

  # ---- Data -----------------------------------------------------------------
  data_html = c(
    no = '<p class="mt-2">To inndata trengs: <b>(1)</b> gjennomsnittlig årlig antall nye tilfeller og aldersspesifikke rater per 5-års aldersgruppe for
2006–10, 2011–15, 2016–20 og 2021–25 (Kreftregisteret, <i>Cancer in Norway</i>; personår = tilfeller / rate), og
<b>(2)</b> framskrevet antall menn per aldersgruppe og år 2026–2070 fra SSB (tabell 14740), alternativene lav (LLL), hoved (MMM) og høy (HHH).
Antallet menn over 70 år øker kraftig – det er hovedgrunnen til at antallet krefttilfeller vil øke.</p>',
    en = '<p class="mt-2">Two inputs are needed: <b>(1)</b> average annual new cases and age-specific rates by 5-year age group for
2006–10, 2011–15, 2016–20 and 2021–25 (Cancer Registry of Norway, <i>Cancer in Norway</i>; person-years = cases / rate), and
<b>(2)</b> projected number of men by age group and year 2026–2070 from Statistics Norway (table 14740), alternatives low (LLL), main (MMM) and high (HHH).
The number of men aged 70+ rises sharply – the main reason case numbers will increase.</p>'),
  h_pyr = c(no = "Menn i Norge etter alder, 2026 og 2070 (SSB)", en = "Men in Norway by age, 2026 and 2070 (SSB)"),
  h_pop70 = c(no = "Menn 70 år og eldre: tre alternativer (SSB)", en = "Men aged 70+: three alternatives (SSB)"),
  h_rates = c(no = "Observert insidens etter alder og periode", en = "Observed incidence by age and period"),
  h_obs = c(no = "Nye tilfeller per år, gjennomsnitt per periode", en = "New cases per year, average per period"),
  lab_thousand_men = c(no = "Tusen menn", en = "Thousand men"),
  lab_thousand_men70 = c(no = "Tusen menn 70+", en = "Thousand men 70+"),
  lab_age = c(no = "Alder", en = "Age"),
  lab_rate = c(no = "Rate per 100 000 personår", en = "Rate per 100,000 person-years"),
  lab_cases_year = c(no = "Tilfeller per år", en = "Cases per year"),
  psa_era = c(no = "PSA-bølgen", en = "PSA wave"),

  # ---- Model ----------------------------------------------------------------
  model_html_constant = c(
    no = '<h4 class="mt-2">Metode: konstante rater</h4>
<p>Den enkleste framskrivningen: aldersspesifikke rater fra siste periode (2021–25) holdes uendret, og ganges med framtidig befolkning:</p>
<p style="font-family:monospace">Tilfeller(a, p) = rate<sub>2021–25</sub>(a) × befolkning(a, p)</p>
<p>Alt som endrer seg er da <b>antallet og alderen på mennene</b>. Dette er et godt referansepunkt («hva skjer bare pga. demografi?»).</p>',
    en = '<h4 class="mt-2">Method: constant rates</h4>
<p>The simplest projection: age-specific rates from the last period (2021–25) are kept unchanged and multiplied by the future population:</p>
<p style="font-family:monospace">Cases(a, p) = rate<sub>2021–25</sub>(a) × population(a, p)</p>
<p>Only the <b>number and age of men</b> changes. A good reference point ("what happens due to demography alone?").</p>'),
  model_html_drift = c(
    no = '<h4 class="mt-2">Metode: Poisson alder-drift</h4>
<p>Antall tilfeller modelleres som Poisson med personår som offset:</p>
<p style="font-family:monospace">log E[tilfeller<sub>a,p</sub>] = log(personår<sub>a,p</sub>) + α<sub>a</sub> + δ · p</p>
<p>α<sub>a</sub> er aldersprofilen og δ er en felles lineær trend («drift»). Trenden ekstrapoleres, men dempes gradvis (se menyen),
fordi det sjelden er realistisk at en trend fortsetter uendret i 40 år.</p>',
    en = '<h4 class="mt-2">Method: Poisson age-drift</h4>
<p>Case counts are modelled as Poisson with person-years as offset:</p>
<p style="font-family:monospace">log E[cases<sub>a,p</sub>] = log(PY<sub>a,p</sub>) + α<sub>a</sub> + δ · p</p>
<p>α<sub>a</sub> is the age profile and δ a common linear trend ("drift"). The trend is extrapolated but gradually damped (see panel),
because a trend rarely continues unchanged for 40 years.</p>'),
  model_html_apc = c(
    no = '<h4 class="mt-2">Metode: Nordpred-lignende alder-drift-kohort (APC)</h4>
<p>Som Nordpred (Møller et al. 2003), brukt av Kreftregisteret og i NORDCAN:</p>
<p style="font-family:monospace">log E[tilfeller<sub>a,p</sub>] = log(personår<sub>a,p</sub>) + α<sub>a</sub> + δ · p + γ<sub>c</sub>,&nbsp;&nbsp; c = p − a</p>
<ul><li>γ<sub>c</sub> er <b>kohortkrumning</b> (fødselskohort-effekt uten lineær trend, slik at δ er identifiserbar).</li>
<li>Modellen tilpasses de siste 4 periodene (20 år), som i Nordpred.</li>
<li>Framtidige kohorter får effekten til den yngste observerte kohorten.</li>
<li>Drift dempes i framtiden: 0 %, 25 %, 50 %, 75 % reduksjon i perioder 2, 3, 4 og senere («cuttrend»).</li>
<li>Overdispersjon (Pearson) brukes til å gjøre usikkerhetsintervallene bredere.</li></ul>
<p class="small text-muted">Forenkling: Nordpred bruker «power-5»-link; her brukes log-link for å holde koden kort og forklarbar.</p>',
    en = '<h4 class="mt-2">Method: Nordpred-like age-drift-cohort (APC)</h4>
<p>Like Nordpred (Møller et al. 2003), used by the Cancer Registry of Norway and NORDCAN:</p>
<p style="font-family:monospace">log E[cases<sub>a,p</sub>] = log(PY<sub>a,p</sub>) + α<sub>a</sub> + δ · p + γ<sub>c</sub>,&nbsp;&nbsp; c = p − a</p>
<ul><li>γ<sub>c</sub> is <b>cohort curvature</b> (birth-cohort effect with no linear trend, so δ is identifiable).</li>
<li>The model is fitted to the last 4 periods (20 years), as in Nordpred.</li>
<li>Future cohorts take the effect of the youngest observed cohort.</li>
<li>Drift is damped in the future: 0 %, 25 %, 50 %, 75 % reduction in periods 2, 3, 4 and later ("cuttrend").</li>
<li>Over-dispersion (Pearson) is used to widen the uncertainty intervals.</li></ul>
<p class="small text-muted">Simplification: Nordpred uses a power-5 link; here the log link keeps the code short and explainable.</p>'),
  h_fit = c(no = "Observerte (punkter) og tilpassede (linjer) rater", en = "Observed (points) and fitted (lines) rates"),
  h_coef = c(no = "Nøkkeltall fra modellen", en = "Key model estimates"),
  fit_caption = c(no = "Kun periodene som er brukt i modellen vises.", en = "Only periods used in the model are shown."),
  coef_drift = c(no = "Drift, endring per år (95 % KI)", en = "Drift, change per year (95 % CI)"),
  coef_disp = c(no = "Overdispersjon (Pearson χ²/df)", en = "Over-dispersion (Pearson χ²/df)"),
  coef_periods = c(no = "Perioder brukt", en = "Periods used"),
  coef_dev = c(no = "Devians / frihetsgrader", en = "Deviance / df"),
  coef_text = c(
    no = "Drift er den felles årlige endringen i risiko etter justering for alder (og kohort). Overdispersjon > 1 betyr mer variasjon enn Poisson antar – typisk for prostatakreft pga. PSA-testing.",
    en = "Drift is the common annual change in risk after adjusting for age (and cohort). Over-dispersion > 1 means more variation than Poisson assumes – typical for prostate cancer because of PSA testing."),

  # ---- Results --------------------------------------------------------------
  vb1 = c(no = "Tilfeller per år, 2021–25 (observert)", en = "Cases per year, 2021–25 (observed)"),
  vb2 = c(no = "Tilfeller per år, 2066–70 (framskrevet)", en = "Cases per year, 2066–70 (projected)"),
  vb3 = c(no = "Endring fra 2021–25 til 2066–70", en = "Change 2021–25 to 2066–70"),
  h_proj = c(no = "Observerte og framskrevne tilfeller per år", en = "Observed and projected cases per year"),
  proj_caption = c(no = "Grå søyler: observert. Tykk linje + bånd: valgt metode med 95 % prediksjonsintervall. Stiplet: de tre metodene sammenlignet.",
                   en = "Grey bars: observed. Thick line + band: selected method with 95 % prediction interval. Dashed: the three methods compared."),
  proj_text = c(
    no = "Prediksjonsintervallet tar hensyn til usikkerhet i modellparametrene (parametrisk bootstrap, 300 trekk) og tilfeldig variasjon (Poisson/negativ binomial). Det tar <b>ikke</b> hensyn til usikkerhet i befolkningsframskrivingen eller endringer i diagnostikk – det håndteres med scenarier.",
    en = "The prediction interval reflects uncertainty in model parameters (parametric bootstrap, 300 draws) and random variation (Poisson/negative binomial). It does <b>not</b> include uncertainty in the population projection or changes in diagnostics – those are handled with scenarios."),
  h_tab = c(no = "Framskrevne tilfeller per periode", en = "Projected cases by period"),
  h_age = c(no = "Tilfeller per år etter aldersgruppe", en = "Cases per year by age group"),
  col_period = c(no = "Periode", en = "Period"),
  col_cases = c(no = "Tilfeller per år", en = "Cases per year"),
  col_pi = c(no = "95 % PI", en = "95 % PI"),
  col_crude = c(no = "Rate 40+ per 100 000", en = "Rate 40+ per 100,000"),

  # ---- Decomposition --------------------------------------------------------
  dec_html = c(
    no = '<p class="mt-2">Økningen i antall tilfeller deles i tre deler (Bray &amp; Møller 2006):
<b>befolkningsstørrelse</b> (flere menn 40+, samme aldersfordeling), <b>aldring</b> (samme rater, ny aldersfordeling) og
<b>risiko</b> (endrede aldersspesifikke rater). Dette er nøkkelen for forebygging: bare risikodelen kan påvirkes av forebyggende tiltak.</p>',
    en = '<p class="mt-2">The change in case numbers is split into three parts (Bray &amp; Møller 2006):
<b>population size</b> (more men aged 40+, same age structure), <b>ageing</b> (same rates, new age structure) and
<b>risk</b> (changed age-specific rates). This matters for prevention: only the risk part can be influenced by preventive action.</p>'),
  h_dec = c(no = "Fra 2021–25 til valgt periode", en = "From 2021–25 to selected period"),
  h_dec_txt = c(no = "Tolkning", en = "Interpretation"),
  dec_size = c(no = "Befolkningsvekst", en = "Population size"),
  dec_age = c(no = "Aldring", en = "Ageing"),
  dec_risk = c(no = "Risikoendring", en = "Risk change"),
  dec_ref = c(no = "Referanse", en = "Reference"),
  dec_tgt = c(no = "Mål", en = "Target"),
  dec_text = c(
    no = "<p>Antall tilfeller går fra <b>%s</b> per år i %s til <b>%s</b> per år i %s, en endring på <b>%s</b>.</p><ul><li>Befolkningsvekst: %s (%.0f %%)</li><li>Aldring: %s (%.0f %%)</li><li>Risikoendring: %s (%.0f %%)</li></ul><p class='small text-muted'>Andelene er av total endring og kan være negative.</p>",
    en = "<p>Cases go from <b>%s</b> per year in %s to <b>%s</b> per year in %s, a change of <b>%s</b>.</p><ul><li>Population size: %s (%.0f %%)</li><li>Ageing: %s (%.0f %%)</li><li>Risk change: %s (%.0f %%)</li></ul><p class='small text-muted'>Shares are of the total change and may be negative.</p>"),

  # ---- Burden ---------------------------------------------------------------
  bur_html = c(
    no = '<p class="mt-2">Framskrevne tilfeller oversettes til <b>helsetjenestebehov</b>: behandlinger, antall som lever med diagnosen
(20-års prevalens) og årlige kontroller, og grove kostnader. Behandlingsfordeling og enhetskostnader er <b>illustrative antakelser</b>
– i en ekte analyse hentes de fra Kreftregisteret (behandlingsdata), NPR og DRG-vekter. Endre antakelsene til venstre.</p>',
    en = '<p class="mt-2">Projected cases are translated into <b>health-service needs</b>: treatments, number living with the diagnosis
(20-year prevalence), annual follow-up and rough costs. Treatment mix and unit costs are <b>illustrative assumptions</b>
– in a real analysis they come from the cancer registry (treatment data), the Norwegian Patient Registry and DRG weights. Change the assumptions on the left.</p>'),
  h_bur_ass = c(no = "Antakelser (illustrative)", en = "Assumptions (illustrative)"),
  h_bur = c(no = "Nye tilfeller, prevalens og behandlinger", en = "New cases, prevalence and treatments"),
  h_bur_tab = c(no = "Helsetjenestebyrde per år", en = "Health-service burden per year"),
  tx_as = c(no = "Aktiv overvåking", en = "Active surveillance"),
  tx_rp = c(no = "Radikal prostatektomi", en = "Radical prostatectomy"),
  tx_rt = c(no = "Strålebehandling", en = "Radiotherapy"),
  tx_adt = c(no = "Hormonbehandling", en = "Hormone therapy (ADT)"),
  tx_pal = c(no = "Palliativ / avansert", en = "Palliative / advanced"),
  col_tx = c(no = "Behandling", en = "Treatment"),
  col_share = c(no = "Andel", en = "Share"),
  col_unit = c(no = "NOK per pasient", en = "NOK per patient"),
  col_year = c(no = "År", en = "Year"),
  col_prev = c(no = "Lever med diagnose (20 år)", en = "Living with diagnosis (20 y)"),
  col_curative = c(no = "Operasjon + stråling", en = "Surgery + radiotherapy"),
  col_fu = c(no = "Kontroller", en = "Follow-up visits"),
  col_cost = c(no = "Kostnad (mill. NOK)", en = "Cost (million NOK)"),
  col_vs2024 = c(no = "vs. 2023", en = "vs. 2023"),
  lab_new = c(no = "Nye tilfeller per år", en = "New cases per year"),
  lab_prev10 = c(no = "Lever med diagnose (÷ 10)", en = "Living with diagnosis (÷ 10)"),
  lab_treat = c(no = "Pasienter per år etter primærbehandling", en = "Patients per year by primary treatment"),
  bur_text = c(
    no = "Prevalens: Σ tilfeller(år − k) × (1 − dødelighet)<sup>k</sup>, k = 0…19. Kostnad = utredning + primærbehandling for nye tilfeller + kontroller for alle som lever med diagnosen. Faste priser, ingen diskontering. År = midtpunkt i 5-års perioder (2023 = 2021–25).",
    en = "Prevalence: Σ cases(year − k) × (1 − mortality)<sup>k</sup>, k = 0…19. Cost = work-up + primary treatment for new cases + follow-up for everyone living with the diagnosis. Fixed prices, no discounting. Years are period midpoints (2023 = 2021–25)."),

  # ---- Scenarios ------------------------------------------------------------
  scen_html = c(
    no = '<p class="mt-2">Framskrivninger er «hva hvis»-beregninger. Her kombineres <b>3 metoder × 3 befolkningsalternativer × 3 risikoscenarier</b>
(−1 %, 0 % og +1 % ekstra endring per år, f.eks. mindre PSA-testing, uendret praksis, eller organisert screening). Spennet viser hvor
mye resultatet avhenger av antakelsene.</p>',
    en = '<p class="mt-2">Projections are "what if" calculations. Here <b>3 methods × 3 population alternatives × 3 risk scenarios</b> are combined
(−1 %, 0 % and +1 % extra change per year, e.g. less PSA testing, unchanged practice, or organised screening). The spread shows how much
the result depends on assumptions.</p>'),
  h_scen = c(no = "Tilfeller per år under ulike scenarier", en = "Cases per year under different scenarios"),
  h_scen_tab = c(no = "Tilfeller per år i 2066–70", en = "Cases per year in 2066–70"),
  lab_extra_risk = c(no = "Ekstra risiko", en = "Extra risk"),
  scen_caption = c(no = "Prikket horisontal linje: observert nivå 2021–25.", en = "Dotted horizontal line: observed level 2021–25."),

  # ---- Validation -----------------------------------------------------------
  val_html = c(
    no = '<p class="mt-2"><b>Tilbaketesting:</b> modellene tilpasses data for 2006–2020 og framskriver 2021–25 med <i>kjent</i> befolkning (personår).
Da ser vi hvor godt hver metode ville ha truffet. Med bare fire perioder er dette en enkel test, men det er den beste måten å velge metode på.</p>',
    en = '<p class="mt-2"><b>Back-testing:</b> models are fitted to 2006–2020 and project 2021–25 using the <i>known</i> population (person-years).
This shows how well each method would have performed. With only four periods it is a simple test, but it is the best way to choose a method.</p>'),
  h_val = c(no = "Observert (søyle) og framskrevet (punkter), 2021–25", en = "Observed (bar) and projected (points), 2021–25"),
  h_val_tab = c(no = "Feil i tilbaketesting", en = "Back-test error"),
  col_obs = c(no = "Observert", en = "Observed"),
  col_pred = c(no = "Framskrevet", en = "Projected"),
  col_err = c(no = "Feil", en = "Error"),
  val_caption = c(no = "Modeller tilpasset 2006–2020.", en = "Models fitted to 2006–2020."),
  val_text = c(
    no = '<div class="alert alert-info"><b>Lærdom for prostatakreft:</b> aldersspesifikke rater toppet seg i 2011–15 (PSA-testing) og har falt siden,
særlig blant de eldste. Likevel øker <i>antallet</i> tilfeller, fordi det blir flere eldre menn. Konstante rater overvurderer derfor 2021–25 mest,
mens trendmodellene, som fanger noe av nedgangen, bommer litt mindre. Om nedgangen fortsetter (endret PSA-praksis, MR før biopsi, mulig organisert testing) er det viktigste usikre
spørsmålet – derfor demping av trend, flere metoder side om side og scenarier.</div>',
    en = '<div class="alert alert-info"><b>Lesson for prostate cancer:</b> age-specific rates peaked in 2011–15 (PSA testing) and have fallen since,
especially among the oldest men. Yet the <i>number</i> of cases keeps rising because there are more older men. Constant rates therefore overestimate
2021–25 the most, while the trend models, which capture part of the decline, miss by a little less. Whether the decline continues (changing PSA practice, MRI before biopsy, possible organised
testing) is the key uncertainty – hence trend damping, several methods side by side, and scenarios.</div>'),

  # ---- About ----------------------------------------------------------------
  about_html = c(
    no = '
<div class="container-fluid" style="max-width:980px">
<h3 class="mt-2">Om appen</h3>
<p>Laget av Tingting Feng (epidemiolog/biostatistiker, NTNU) som demonstrasjon av framskrivningsmetodikk.
Kode og data: <a href="https://github.com/fttjuki/framskrivning-prostatakreft" target="_blank">github.com/fttjuki/framskrivning-prostatakreft</a>.</p>
<h4>Data</h4>
<ul>
<li>Kun <b>offentlige, aggregerte</b> tall. Ingen persondata.</li>
<li>Dataene lastes ned automatisk med GitHub Actions (<code>data-raw/fetch_public_data.R</code>): tekst fra tabellsidene i rapportene lagres i <code>data-raw/cin_text/</code>,
og <code>data-raw/parse_cin.R</code> lager <code>data/incidence.csv</code>. Alt kan etterprøves.</li>
<li>Personår er beregnet som tilfeller / rate × 100 000. Fordi ratene er avrundet til én desimal, er personår for de minste cellene omtrentlige.</li>
<li>Aldersgruppen 85+ i 2021–25 er summen av 85–89, 90–94 og 95+.</li>
<li>Rapporten for 2001–05 kunne ikke leses maskinelt, så modellene bruker fire perioder (2006–2025).</li>
</ul>
<h4>Referanser og datakilder</h4>
<ul>
<li>Kreftregisteret / Folkehelseinstituttet. <i>Cancer in Norway</i> 2010, 2015, 2020 og 2025: tabellene «Average annual number of new cases by primary site and five-year age group» og «Age-specific incidence rates per 100 000 person-years by primary site and five-year age group», menn, prostata (C61). fhi.no</li>
<li>Statistisk sentralbyrå. Tabell 14740: Framskrevet folkemengde 1. januar, etter kjønn, alder, innvandringskategori, alternativ og år. data.ssb.no</li>
<li>Møller B, Fekjær H, Hakulinen T, et al. Prediction of cancer incidence in the Nordic countries: empirical comparison of different approaches. <i>Stat Med</i> 2003;22:2751–66.</li>
<li>Møller B, Fekjær H, Hakulinen T, et al. Prediction of cancer incidence in the Nordic countries up to the year 2020. <i>Eur J Cancer Prev</i> 2002;11 Suppl 1:S1–96.</li>
<li>Bray F, Møller B. Predicting the future burden of cancer. <i>Nat Rev Cancer</i> 2006;6:63–74.</li>
</ul>
</div>',
    en = '
<div class="container-fluid" style="max-width:980px">
<h3 class="mt-2">About</h3>
<p>Made by Tingting Feng (epidemiologist/biostatistician, NTNU) as a demonstration of projection methodology.
Code and data: <a href="https://github.com/fttjuki/framskrivning-prostatakreft" target="_blank">github.com/fttjuki/framskrivning-prostatakreft</a>.</p>
<h4>Data</h4>
<ul>
<li><b>Public aggregate</b> figures only. No individual data.</li>
<li>Data are downloaded automatically with GitHub Actions (<code>data-raw/fetch_public_data.R</code>): text of the report table pages is stored in <code>data-raw/cin_text/</code>,
and <code>data-raw/parse_cin.R</code> builds <code>data/incidence.csv</code>. Everything can be checked.</li>
<li>Person-years are computed as cases / rate × 100 000. Because rates are rounded to one decimal, person-years in the smallest cells are approximate.</li>
<li>Age group 85+ in 2021–25 is the sum of 85–89, 90–94 and 95+.</li>
<li>The 2001–05 report could not be machine-read, so the models use four periods (2006–2025).</li>
</ul>
<h4>References and data sources</h4>
<ul>
<li>Cancer Registry of Norway / Norwegian Institute of Public Health. <i>Cancer in Norway</i> 2010, 2015, 2020 and 2025: tables "Average annual number of new cases by primary site and five-year age group" and "Age-specific incidence rates per 100 000 person-years by primary site and five-year age group", males, prostate (C61). fhi.no</li>
<li>Statistics Norway. Table 14740: Projected population 1 January by sex, age, immigrant category, alternative and year. data.ssb.no</li>
<li>Møller B, Fekjær H, Hakulinen T, et al. Prediction of cancer incidence in the Nordic countries: empirical comparison of different approaches. <i>Stat Med</i> 2003;22:2751–66.</li>
<li>Møller B, Fekjær H, Hakulinen T, et al. Prediction of cancer incidence in the Nordic countries up to the year 2020. <i>Eur J Cancer Prev</i> 2002;11 Suppl 1:S1–96.</li>
<li>Bray F, Møller B. Predicting the future burden of cancer. <i>Nat Rev Cancer</i> 2006;6:63–74.</li>
</ul>
</div>')
)

i18n <- function(key, lang = "no") {
  x <- TXT[[key]]
  if (is.null(x)) return(key)
  x[[lang]]
}
