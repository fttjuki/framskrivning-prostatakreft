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
    no = "<b>Alle data er simulerte.</b> Ingen HUNT-data og ingen persondata. Nivåene ligner offentlig publiserte tall for Trøndelag, men er ikke offisielle.",
    en = "<b>All data are simulated.</b> No HUNT data and no individual data. Levels resemble published figures for Trøndelag but are not official."),

  # ---- Intro ----------------------------------------------------------------
  intro_html = c(
    no = '
<div class="container-fluid" style="max-width:980px">
<h2>Hvor mange vil få prostatakreft i Trøndelag fram mot 2070?</h2>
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
<div class="alert alert-warning"><b>Merk:</b> Alle tall i appen er <b>simulerte</b> for demonstrasjon. Ekte HUNT-data forlater aldri HUNT Cloud.
Se fanen <i>Om</i> for hvordan metoden kan kjøres med ekte data.</div>
</div>',
    en = '
<div class="container-fluid" style="max-width:980px">
<h2>How many men in Trøndelag will get prostate cancer up to 2070?</h2>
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
<div class="alert alert-warning"><b>Note:</b> All numbers are <b>simulated</b> for demonstration. Real HUNT data never leave HUNT Cloud.
See the <i>About</i> tab for how to run the method on real data.</div>
</div>'),

  # ---- Data -----------------------------------------------------------------
  data_html = c(
    no = '<p class="mt-2">To inndata trengs: <b>(1)</b> antall nye tilfeller og personår per 5-års aldersgruppe og kalenderperiode (1995–2024), og
<b>(2)</b> framskrevet befolkning per aldersgruppe og år (2025–2069) i tre alternativer, slik SSB publiserer (lav / middels / høy).
Legg merke til at antallet menn over 70 år øker med rundt 60 % fram mot 2069 – det er hovedgrunnen til at kreftforekomsten vil øke.</p>',
    en = '<p class="mt-2">Two inputs are needed: <b>(1)</b> new cases and person-years by 5-year age group and calendar period (1995–2024), and
<b>(2)</b> projected population by age group and year (2025–2069) in three alternatives, as Statistics Norway publishes them (low / main / high).
Note that the number of men aged 70+ grows by about 60 % up to 2069 – the main reason incidence will rise.</p>'),
  h_pyr = c(no = "Menn i Trøndelag etter alder, 2024 og 2069", en = "Men in Trøndelag by age, 2024 and 2069"),
  h_pop70 = c(no = "Menn 70 år og eldre: tre befolkningsalternativer", en = "Men aged 70+: three population alternatives"),
  h_rates = c(no = "Observert insidens etter alder og periode", en = "Observed incidence by age and period"),
  h_obs = c(no = "Nye tilfeller per år (observert, simulert)", en = "New cases per year (observed, simulated)"),
  lab_thousand_men = c(no = "Tusen menn", en = "Thousand men"),
  lab_thousand_men70 = c(no = "Tusen menn 70+", en = "Thousand men 70+"),
  lab_age = c(no = "Alder", en = "Age"),
  lab_rate = c(no = "Rate per 100 000 personår", en = "Rate per 100,000 person-years"),
  lab_cases_year = c(no = "Tilfeller per år", en = "Cases per year"),
  psa_era = c(no = "PSA-bølgen", en = "PSA wave"),

  # ---- Model ----------------------------------------------------------------
  model_html_constant = c(
    no = '<h4 class="mt-2">Metode: konstante rater</h4>
<p>Den enkleste framskrivningen: aldersspesifikke rater fra siste periode (2020–24) holdes uendret, og ganges med framtidig befolkning:</p>
<p style="font-family:monospace">Tilfeller(a, p) = rate<sub>2020–24</sub>(a) × befolkning(a, p)</p>
<p>Alt som endrer seg er da <b>antallet og alderen på mennene</b>. Dette er et godt referansepunkt («hva skjer bare pga. demografi?»).</p>',
    en = '<h4 class="mt-2">Method: constant rates</h4>
<p>The simplest projection: age-specific rates from the last period (2020–24) are kept unchanged and multiplied by the future population:</p>
<p style="font-family:monospace">Cases(a, p) = rate<sub>2020–24</sub>(a) × population(a, p)</p>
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
  vb1 = c(no = "Tilfeller per år, 2020–24 (observert)", en = "Cases per year, 2020–24 (observed)"),
  vb2 = c(no = "Tilfeller per år, 2065–69 (framskrevet)", en = "Cases per year, 2065–69 (projected)"),
  vb3 = c(no = "Endring fra 2020–24 til 2065–69", en = "Change 2020–24 to 2065–69"),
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
<b>befolkningsstørrelse</b> (flere menn, samme aldersfordeling), <b>aldring</b> (samme rater, ny aldersfordeling) og
<b>risiko</b> (endrede aldersspesifikke rater). Dette er nøkkelen for forebygging: bare risikodelen kan påvirkes av forebyggende tiltak.</p>',
    en = '<p class="mt-2">The change in case numbers is split into three parts (Bray &amp; Møller 2006):
<b>population size</b> (more men, same age structure), <b>ageing</b> (same rates, new age structure) and
<b>risk</b> (changed age-specific rates). This matters for prevention: only the risk part can be influenced by preventive action.</p>'),
  h_dec = c(no = "Fra 2020–24 til valgt periode", en = "From 2020–24 to selected period"),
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
  col_vs2024 = c(no = "vs. 2024", en = "vs. 2024"),
  lab_new = c(no = "Nye tilfeller per år", en = "New cases per year"),
  lab_prev10 = c(no = "Lever med diagnose (÷ 10)", en = "Living with diagnosis (÷ 10)"),
  lab_treat = c(no = "Pasienter per år etter primærbehandling", en = "Patients per year by primary treatment"),
  bur_text = c(
    no = "Prevalens: Σ tilfeller(år − k) × (1 − dødelighet)<sup>k</sup>, k = 0…19. Kostnad = utredning + primærbehandling for nye tilfeller + kontroller for alle som lever med diagnosen. Faste 2024-priser, ingen diskontering.",
    en = "Prevalence: Σ cases(year − k) × (1 − mortality)<sup>k</sup>, k = 0…19. Cost = work-up + primary treatment for new cases + follow-up for everyone living with the diagnosis. Fixed 2024 prices, no discounting."),

  # ---- Scenarios ------------------------------------------------------------
  scen_html = c(
    no = '<p class="mt-2">Framskrivninger er «hva hvis»-beregninger. Her kombineres <b>3 metoder × 3 befolkningsalternativer × 3 risikoscenarier</b>
(−1 %, 0 % og +1 % ekstra endring per år, f.eks. mindre PSA-testing, uendret praksis, eller organisert screening). Spennet viser hvor
mye resultatet avhenger av antakelsene.</p>',
    en = '<p class="mt-2">Projections are "what if" calculations. Here <b>3 methods × 3 population alternatives × 3 risk scenarios</b> are combined
(−1 %, 0 % and +1 % extra change per year, e.g. less PSA testing, unchanged practice, or organised screening). The spread shows how much
the result depends on assumptions.</p>'),
  h_scen = c(no = "Tilfeller per år under ulike scenarier", en = "Cases per year under different scenarios"),
  h_scen_tab = c(no = "Tilfeller per år i 2065–69", en = "Cases per year in 2065–69"),
  lab_extra_risk = c(no = "Ekstra risiko", en = "Extra risk"),
  scen_caption = c(no = "Prikket horisontal linje: observert nivå 2020–24.", en = "Dotted horizontal line: observed level 2020–24."),

  # ---- Validation -----------------------------------------------------------
  val_html = c(
    no = '<p class="mt-2"><b>Tilbaketesting:</b> modellene tilpasses data t.o.m. 2014, og framskriver 2015–24 med <i>kjent</i> befolkning.
Da ser vi hvor godt hver metode ville ha truffet. Dette er den beste måten å velge metode på.</p>',
    en = '<p class="mt-2"><b>Back-testing:</b> models are fitted to data up to 2014 and project 2015–24 using the <i>known</i> population.
This shows how well each method would have performed – the best way to choose a method.</p>'),
  h_val = c(no = "Observert (søyler) og framskrevet (punkter), 2015–24", en = "Observed (bars) and projected (points), 2015–24"),
  h_val_tab = c(no = "Feil i tilbaketesting", en = "Back-test error"),
  col_obs = c(no = "Observert", en = "Observed"),
  col_pred = c(no = "Framskrevet", en = "Projected"),
  col_err = c(no = "Feil", en = "Error"),
  val_caption = c(no = "Modeller tilpasset 1995–2014.", en = "Models fitted to 1995–2014."),
  val_text = c(
    no = '<div class="alert alert-info"><b>Lærdom for prostatakreft:</b> trendmodeller tilpasset en periode med kraftig økning i PSA-testing
(ca. 2000–2010) overvurderer framtiden, fordi «trenden» skyldes diagnostikk, ikke risiko. Derfor brukes demping av trend, flere metoder side om side,
og scenarier. Dette er et typisk diskusjonspunkt i et intervju.</div>',
    en = '<div class="alert alert-info"><b>Lesson for prostate cancer:</b> trend models fitted to a period with a strong rise in PSA testing
(about 2000–2010) overestimate the future, because the "trend" reflects diagnostics, not risk. Hence trend damping, several methods side by side,
and scenarios. A typical discussion point in an interview.</div>'),

  # ---- About ----------------------------------------------------------------
  about_html = c(
    no = '
<div class="container-fluid" style="max-width:980px">
<h3 class="mt-2">Om appen</h3>
<p>Laget av Tingting Feng (epidemiolog/biostatistiker, NTNU) som demonstrasjon av framskrivningsmetodikk.
Kode: <a href="https://github.com/fttjuki/framskrivning-prostatakreft-trondelag" target="_blank">github.com/fttjuki/framskrivning-prostatakreft-trondelag</a>.</p>
<h4>Data og personvern</h4>
<ul>
<li><b>Alle data er simulerte</b> (<code>data-raw/simulate_data.R</code>) med nivåer som ligner offentlig publiserte, aggregerte tall for Trøndelag.</li>
<li><b>Ingen HUNT-data</b> og ingen persondata er brukt eller publisert. Ekte HUNT-data forlater aldri HUNT Cloud.</li>
<li>Med ekte data byttes de to CSV-filene i <code>data/</code> ut med: insidens fra Kreftregisteret (Statistikkbank / «Cancer in Norway») for Trøndelag,
og SSB tabell 14288 (framskrevet folkemengde etter region, kjønn og alder; alternativ LLML/MMMM/HHMH).</li>
<li>Med HUNT: kjøres i HUNT Cloud med <code>hunt-cloud/hunt_cloud_template.R</code>. Kun aggregerte resultater som er godkjent etter HUNTs eksportregler (små celler skjult) tas ut.
NB: HUNT-deltakere er friskere enn befolkningen og dekker Nord-Trøndelag; derfor bør HUNT-rater kalibreres mot Kreftregisteret før framskrivning for hele Trøndelag.</li>
</ul>
<h4>Referanser</h4>
<ul>
<li>Møller B, Fekjær H, Hakulinen T, et al. Prediction of cancer incidence in the Nordic countries: empirical comparison of different approaches. <i>Stat Med</i> 2003;22:2751–66.</li>
<li>Møller B, Fekjær H, Hakulinen T, et al. Prediction of cancer incidence in the Nordic countries up to the year 2020. <i>Eur J Cancer Prev</i> 2002;11 Suppl 1:S1–96.</li>
<li>Bray F, Møller B. Predicting the future burden of cancer. <i>Nat Rev Cancer</i> 2006;6:63–74.</li>
<li>Kreftregisteret. Cancer in Norway (årlig rapport). kreftregisteret.no</li>
<li>Statistisk sentralbyrå. Nasjonale befolkningsframskrivinger, tabell 14288. ssb.no/statbank</li>
<li>NORDCAN – Cancer statistics for the Nordic countries. nordcan.iarc.fr</li>
</ul>
</div>',
    en = '
<div class="container-fluid" style="max-width:980px">
<h3 class="mt-2">About</h3>
<p>Made by Tingting Feng (epidemiologist/biostatistician, NTNU) as a demonstration of projection methodology.
Code: <a href="https://github.com/fttjuki/framskrivning-prostatakreft-trondelag" target="_blank">github.com/fttjuki/framskrivning-prostatakreft-trondelag</a>.</p>
<h4>Data and privacy</h4>
<ul>
<li><b>All data are simulated</b> (<code>data-raw/simulate_data.R</code>) with levels resembling published aggregate figures for Trøndelag.</li>
<li><b>No HUNT data</b> and no individual data are used or published. Real HUNT data never leave HUNT Cloud.</li>
<li>With real data, replace the two CSV files in <code>data/</code> with: incidence from the Cancer Registry of Norway for Trøndelag,
and Statistics Norway table 14288 (projected population by region, sex and age; alternatives LLML/MMMM/HHMH).</li>
<li>With HUNT: run inside HUNT Cloud using <code>hunt-cloud/hunt_cloud_template.R</code>. Only aggregate results cleared under HUNT export rules (small cells suppressed) are exported.
Note: HUNT participants are healthier than the general population and cover Nord-Trøndelag, so HUNT rates should be calibrated to registry data before projecting for all of Trøndelag.</li>
</ul>
<h4>References</h4>
<ul>
<li>Møller B, Fekjær H, Hakulinen T, et al. Prediction of cancer incidence in the Nordic countries: empirical comparison of different approaches. <i>Stat Med</i> 2003;22:2751–66.</li>
<li>Møller B, Fekjær H, Hakulinen T, et al. Prediction of cancer incidence in the Nordic countries up to the year 2020. <i>Eur J Cancer Prev</i> 2002;11 Suppl 1:S1–96.</li>
<li>Bray F, Møller B. Predicting the future burden of cancer. <i>Nat Rev Cancer</i> 2006;6:63–74.</li>
<li>Cancer Registry of Norway. Cancer in Norway (annual report). kreftregisteret.no</li>
<li>Statistics Norway. National population projections, table 14288. ssb.no/statbank</li>
<li>NORDCAN – Cancer statistics for the Nordic countries. nordcan.iarc.fr</li>
</ul>
</div>')
)

i18n <- function(key, lang = "no") {
  x <- TXT[[key]]
  if (is.null(x)) return(key)
  x[[lang]]
}
