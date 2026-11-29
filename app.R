# =============================================================================
# Framskrivning av prostatakreft – Shiny-demo
# Projecting prostate cancer incidence – Shiny demo
#
# All data are SIMULATED (see data-raw/simulate_data.R). No HUNT data, no real
# individual-level data. / Alle data er simulerte.
# =============================================================================

library(shiny)
library(bslib)
library(ggplot2)

invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))

source("R/projection_functions.R")
source("R/i18n.R")

if (!file.exists("data/population.csv")) source("data-raw/simulate_data.R")
inputs <- load_inputs("data")
AGG <- aggregate_incidence(inputs$inc)
FUTURE_PERIODS <- seq(2025, 2065, 5)
TARGET <- max(FUTURE_PERIODS)
LAST_OBS <- max(AGG$period)
CUTS <- list(nordpred = c(0, .25, .5, .75, .75), none = c(0, 0, 0, 0, 0),
             strong = c(.25, .5, .75, 1, 1))
POP_COLS <- c(L = "#7aa6c2", M = "#1f5f8b", H = "#0b2e4a")
METH_COLS <- c(constant = "#8c8c8c", drift = "#d17a22", apc = "#1f5f8b")

theme_set(theme_minimal(base_size = 13) +
            theme(legend.position = "bottom", panel.grid.minor = element_blank(),
                  plot.title = element_text(face = "bold")))

fmt <- function(x, d = 0) formatC(x, format = "f", digits = d, big.mark = " ")

# ---- UI ---------------------------------------------------------------------
ui <- page_navbar(
  title = "Framskrivning · prostatakreft i Trøndelag",
  theme = bs_theme(version = 5, bootswatch = "flatly", primary = "#1f5f8b"),
  window_title = "Framskrivning prostatakreft Trøndelag",
  sidebar = sidebar(
    width = 300,
    radioButtons("lang", NULL, c("Norsk" = "no", "English" = "en"), inline = TRUE),
    uiOutput("controls"),
    hr(),
    uiOutput("sidebar_note")
  ),
  nav_panel("1 · Intro", uiOutput("intro")),
  nav_panel("2 · Data",
            uiOutput("data_text"),
            layout_columns(
              card(card_header(textOutput("h_pyr")), plotOutput("p_pyramid", height = 380)),
              card(card_header(textOutput("h_pop70")), plotOutput("p_pop70", height = 380))
            ),
            layout_columns(
              card(card_header(textOutput("h_rates")), plotOutput("p_rates", height = 380)),
              card(card_header(textOutput("h_obs")), plotOutput("p_obs", height = 380))
            )),
  nav_panel("3 · Modell / Model",
            uiOutput("model_text"),
            layout_columns(
              card(card_header(textOutput("h_fit")), plotOutput("p_fit", height = 420)),
              card(card_header(textOutput("h_coef")), tableOutput("t_coef"), uiOutput("coef_text"))
            )),
  nav_panel("4 · Resultater / Results",
            layout_columns(fill = FALSE,
              value_box(title = textOutput("vb1_t"), value = textOutput("vb1")),
              value_box(title = textOutput("vb2_t"), value = textOutput("vb2"), textOutput("vb2_pi")),
              value_box(title = textOutput("vb3_t"), value = textOutput("vb3"))
            ),
            card(card_header(textOutput("h_proj")), plotOutput("p_proj", height = 420),
                 uiOutput("proj_text")),
            layout_columns(
              card(card_header(textOutput("h_tab")), tableOutput("t_proj")),
              card(card_header(textOutput("h_age")), plotOutput("p_age", height = 360))
            )),
  nav_panel("5 · Dekomponering",
            uiOutput("dec_intro"),
            layout_columns(col_widths = c(7, 5),
              card(card_header(textOutput("h_dec")),
                   selectInput("target", NULL, choices = setNames(FUTURE_PERIODS, period_label(FUTURE_PERIODS)),
                               selected = TARGET),
                   plotOutput("p_dec", height = 380)),
              card(card_header(textOutput("h_dec_txt")), uiOutput("dec_text"), tableOutput("t_dec"))
            )),
  nav_panel("6 · Helsetjenestebyrde",
            uiOutput("bur_intro"),
            layout_columns(col_widths = c(4, 8),
              card(card_header(textOutput("h_bur_ass")),
                   uiOutput("bur_inputs"),
                   tableOutput("t_mix")),
              card(card_header(textOutput("h_bur")), plotOutput("p_prev", height = 300),
                   plotOutput("p_cost", height = 300))
            ),
            card(card_header(textOutput("h_bur_tab")), tableOutput("t_bur")),
            uiOutput("bur_text")),
  nav_panel("7 · Scenarier",
            uiOutput("scen_intro"),
            card(card_header(textOutput("h_scen")), plotOutput("p_scen", height = 440)),
            card(card_header(textOutput("h_scen_tab")), tableOutput("t_scen"))),
  nav_panel("8 · Validering",
            uiOutput("val_intro"),
            layout_columns(
              card(card_header(textOutput("h_val")), plotOutput("p_val", height = 380)),
              card(card_header(textOutput("h_val_tab")), tableOutput("t_val"))
            ),
            uiOutput("val_text")),
  nav_panel("9 · Om / About", uiOutput("about"))
)

# ---- Server -----------------------------------------------------------------
server <- function(input, output, session) {
  L <- reactive(input$lang)
  tr <- function(key) i18n(key, L())

  # Inputs are re-rendered when the language changes; current values are kept.
  keep <- function(id, default) { v <- isolate(input[[id]]); if (is.null(v)) default else v }
  output$controls <- renderUI({
    L()
    tagList(
      selectInput("method", tr("in_method"),
                  choices = setNames(c("constant", "drift", "apc"),
                                     c(tr("m_constant"), tr("m_drift"), tr("m_apc"))),
                  selected = keep("method", "apc")),
      sliderInput("n_periods", tr("in_nper"), min = 3, max = 6, value = keep("n_periods", 4), step = 1),
      selectInput("cut", tr("in_cut"),
                  choices = setNames(c("nordpred", "none", "strong"),
                                     c(tr("cut_nordpred"), tr("cut_none"), tr("cut_strong"))),
                  selected = keep("cut", "nordpred")),
      radioButtons("alt", tr("in_alt"),
                   choices = setNames(c("L", "M", "H"), c(tr("alt_L"), tr("alt_M"), tr("alt_H"))),
                   selected = keep("alt", "M"), inline = TRUE),
      sliderInput("pct", tr("in_pct"), min = -3, max = 3, value = keep("pct", 0), step = 0.5, post = " %")
    )
  })
  output$bur_inputs <- renderUI({
    L()
    tagList(
      numericInput("mort", tr("in_mort"), keep("mort", 6), min = 1, max = 20, step = 0.5),
      numericInput("workup", tr("in_workup"), keep("workup", 30000), min = 0, step = 5000),
      numericInput("fu", tr("in_fu"), keep("fu", 2), min = 0, max = 6, step = 0.5),
      numericInput("fu_cost", tr("in_fu_cost"), keep("fu_cost", 3000), min = 0, step = 500)
    )
  })
  outputOptions(output, "bur_inputs", suspendWhenHidden = FALSE)

  output$sidebar_note <- renderUI(div(class = "small text-muted", HTML(tr("sidebar_note"))))

  # ---- Core reactives -------------------------------------------------------
  model <- reactive({ req(input$method, input$n_periods); fit_projection_model(AGG, input$method, input$n_periods) })
  fpy <- reactive({ req(input$alt); future_person_years(inputs$pop, input$alt, FUTURE_PERIODS) })
  proj <- reactive({ req(input$cut, !is.null(input$pct)); run_projection(model(), fpy(), CUTS[[input$cut]], input$pct) })
  boot <- reactive({ req(input$cut); bootstrap_projection(model(), fpy(), CUTS[[input$cut]], input$pct, B = 300) })

  proj_total <- reactive({
    p <- proj()
    tot <- aggregate(cases ~ period, data = p, FUN = sum)
    b <- boot()
    tot <- merge(tot, b, by = "period")
    tot
  })

  obs_year <- reactive(aggregate(cases ~ year, data = inputs$inc, FUN = sum))
  obs_last <- reactive(sum(AGG$cases[AGG$period == LAST_OBS]) / 5)

  # ---- 1. Intro -------------------------------------------------------------
  output$intro <- renderUI(HTML(tr("intro_html")))

  # ---- 2. Data --------------------------------------------------------------
  output$data_text <- renderUI(HTML(tr("data_html")))
  output$h_pyr <- renderText(tr("h_pyr"))
  output$h_pop70 <- renderText(tr("h_pop70"))
  output$h_rates <- renderText(tr("h_rates"))
  output$h_obs <- renderText(tr("h_obs"))

  output$p_pyramid <- renderPlot({
    p <- inputs$pop[inputs$pop$alternative == input$alt & inputs$pop$year %in% c(2024, 2069), ]
    p$age_group <- factor(p$age_group, levels = unique(inputs$pop$age_group))
    p$year <- factor(p$year)
    ggplot(p, aes(age_group, population / 1000, fill = year)) +
      geom_col(position = "dodge", width = 0.8) +
      coord_flip() +
      scale_fill_manual(values = c("2024" = "#9fb7c9", "2069" = "#1f5f8b"), name = NULL) +
      labs(x = NULL, y = tr("lab_thousand_men"))
  })

  output$p_pop70 <- renderPlot({
    p <- inputs$pop[inputs$pop$age_group %in% c("70-74", "75-79", "80-84", "85+"), ]
    p <- aggregate(population ~ year + alternative, data = p, FUN = sum)
    ggplot(p, aes(year, population / 1000, colour = alternative)) +
      geom_vline(xintercept = 2024.5, linetype = 2, colour = "grey60") +
      geom_line(linewidth = 1.1) +
      scale_colour_manual(values = POP_COLS, labels = c(H = tr("alt_H"), L = tr("alt_L"), M = tr("alt_M")),
                          name = NULL) +
      labs(x = NULL, y = tr("lab_thousand_men70"))
  })

  output$p_rates <- renderPlot({
    d <- AGG
    d$period_lab <- factor(period_label(d$period))
    ggplot(d, aes(age_group, rate * 1e5, colour = period_lab, group = period_lab)) +
      geom_line(linewidth = 1) + geom_point() +
      scale_colour_viridis_d(end = 0.9, name = NULL) +
      labs(x = tr("lab_age"), y = tr("lab_rate")) +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))
  })

  output$p_obs <- renderPlot({
    ggplot(obs_year(), aes(year, cases)) +
      annotate("rect", xmin = 2000, xmax = 2010, ymin = -Inf, ymax = Inf, alpha = .08, fill = "#d17a22") +
      annotate("text", x = 2005, y = max(obs_year()$cases) * 1.04, label = tr("psa_era"), size = 3.6) +
      geom_col(fill = "#1f5f8b", width = 0.8) +
      labs(x = NULL, y = tr("lab_cases_year"))
  })

  # ---- 3. Model -------------------------------------------------------------
  output$model_text <- renderUI(HTML(tr(paste0("model_html_", input$method))))
  output$h_fit <- renderText(tr("h_fit"))
  output$h_coef <- renderText(tr("h_coef"))

  output$p_fit <- renderPlot({
    m <- model()
    d <- m$data
    d$fitted <- if (m$method == "constant") NA else fitted(m$fit) / d$person_years
    d$period_lab <- factor(period_label(d$period))
    g <- ggplot(d, aes(age_group, rate * 1e5, colour = period_lab, group = period_lab)) +
      geom_point(size = 2.4) +
      scale_colour_viridis_d(end = 0.9, name = NULL) +
      labs(x = tr("lab_age"), y = tr("lab_rate"), caption = tr("fit_caption")) +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))
    if (m$method != "constant") g <- g + geom_line(aes(y = fitted * 1e5), linewidth = 0.9)
    g
  })

  output$t_coef <- renderTable({
    m <- model()
    if (m$method == "constant") {
      data.frame(Alder = names(m$rate), `Rate per 100 000` = fmt(m$rate * 1e5, 1), check.names = FALSE)
    } else {
      b <- coef(m$fit); se <- sqrt(diag(vcov(m$fit)) * m$dispersion)
      drift_year <- exp(b["t"] / 5) - 1
      lo <- exp((b["t"] - 1.96 * se["t"]) / 5) - 1; hi <- exp((b["t"] + 1.96 * se["t"]) / 5) - 1
      out <- data.frame(
        k = c(tr("coef_drift"), tr("coef_disp"), tr("coef_periods"), tr("coef_dev")),
        v = c(sprintf("%+.2f %% (%+.2f; %+.2f)", 100 * drift_year, 100 * lo, 100 * hi),
              fmt(m$dispersion, 2),
              paste(period_label(range(m$periods)), collapse = " … "),
              sprintf("%.1f / %d df", deviance(m$fit), m$fit$df.residual)))
      names(out) <- c("", "")
      out
    }
  })
  output$coef_text <- renderUI(div(class = "small text-muted", HTML(tr("coef_text"))))

  # ---- 4. Results -----------------------------------------------------------
  output$vb1_t <- renderText(tr("vb1"))
  output$vb2_t <- renderText(tr("vb2"))
  output$vb3_t <- renderText(tr("vb3"))
  output$vb1 <- renderText(fmt(obs_last()))
  output$vb2 <- renderText({ t <- proj_total(); fmt(t$cases[t$period == TARGET] / 5) })
  output$vb2_pi <- renderText({
    t <- proj_total(); r <- t[t$period == TARGET, ]
    sprintf("95 %% PI: %s–%s", fmt(r$lower / 5), fmt(r$upper / 5))
  })
  output$vb3 <- renderText({
    t <- proj_total(); sprintf("%+.0f %%", 100 * (t$cases[t$period == TARGET] / 5 / obs_last() - 1))
  })

  output$h_proj <- renderText(tr("h_proj"))
  output$p_proj <- renderPlot({
    t <- proj_total(); t$mid <- t$period + 2
    obs <- obs_year()
    # all three methods, same settings, for comparison
    comp <- do.call(rbind, lapply(c("constant", "drift", "apc"), function(mm) {
      mo <- fit_projection_model(AGG, mm, input$n_periods)
      pr <- run_projection(mo, fpy(), CUTS[[input$cut]], input$pct)
      data.frame(method = mm, mid = FUTURE_PERIODS + 2, cases = tapply(pr$cases, pr$period, sum) / 5)
    }))
    comp <- rbind(comp, data.frame(method = rep(c("constant", "drift", "apc"), each = 1),
                                   mid = LAST_OBS + 2, cases = obs_last()))
    ggplot() +
      geom_col(data = obs, aes(year, cases), fill = "grey75", width = 0.8) +
      geom_ribbon(data = t, aes(mid, ymin = lower / 5, ymax = upper / 5), fill = "#1f5f8b", alpha = .18) +
      geom_line(data = comp, aes(mid, cases, colour = method), linewidth = 0.8, linetype = 2) +
      geom_line(data = t, aes(mid, cases / 5), colour = METH_COLS[input$method], linewidth = 1.6) +
      geom_point(data = t, aes(mid, cases / 5), colour = METH_COLS[input$method], size = 3) +
      geom_vline(xintercept = 2024.5, linetype = 3) +
      scale_colour_manual(values = METH_COLS, name = NULL,
                          labels = c(constant = tr("m_constant"), drift = tr("m_drift"), apc = tr("m_apc"))) +
      labs(x = NULL, y = tr("lab_cases_year"), caption = tr("proj_caption")) +
      expand_limits(y = 0)
  })
  output$proj_text <- renderUI(div(class = "small", HTML(tr("proj_text"))))

  output$h_tab <- renderText(tr("h_tab"))
  output$t_proj <- renderTable({
    t <- proj_total()
    py <- aggregate(person_years ~ period, data = fpy(), FUN = sum)
    t <- merge(t, py)
    out <- data.frame(period_label(t$period), fmt(t$cases / 5),
                      paste0(fmt(t$lower / 5), "–", fmt(t$upper / 5)),
                      fmt(t$cases / t$person_years * 1e5, 0))
    names(out) <- c(tr("col_period"), tr("col_cases"), tr("col_pi"), tr("col_crude"))
    out
  })

  output$h_age <- renderText(tr("h_age"))
  output$p_age <- renderPlot({
    p <- proj()
    p$grp <- cut(match(as.character(p$age_group), AGE_GROUPS), c(0, 4, 7, 10),
                 labels = c("40-59", "60-74", "75+"))
    hist <- AGG[AGG$period == LAST_OBS, ]
    hist$grp <- cut(hist$age_idx, c(0, 4, 7, 10), labels = c("40-59", "60-74", "75+"))
    d <- rbind(data.frame(period = hist$period, grp = hist$grp, cases = hist$cases),
               data.frame(period = p$period, grp = p$grp, cases = p$cases))
    d <- aggregate(cases ~ period + grp, data = d, FUN = sum)
    ggplot(d, aes(factor(period_label(period)), cases / 5, fill = grp)) +
      geom_col(width = 0.75) +
      scale_fill_manual(values = c("#bcd3e3", "#5c8fb5", "#0b2e4a"), name = tr("lab_age")) +
      labs(x = NULL, y = tr("lab_cases_year")) +
      theme(axis.text.x = element_text(angle = 30, hjust = 1))
  })

  # ---- 5. Decomposition -----------------------------------------------------
  output$dec_intro <- renderUI(HTML(tr("dec_html")))
  output$h_dec <- renderText(tr("h_dec"))
  output$h_dec_txt <- renderText(tr("h_dec_txt"))

  dec <- reactive({
    ref <- AGG[AGG$period == LAST_OBS, ]
    tgt <- proj()[proj()$period == as.numeric(input$target), ]
    tgt <- tgt[match(AGE_GROUPS, as.character(tgt$age_group)), ]
    ref <- ref[match(AGE_GROUPS, as.character(ref$age_group)), ]
    tp <- total_population(inputs$pop, input$alt)
    d <- decompose_change(ref$rate, ref$person_years, tgt$rate, tgt$person_years,
                          tp$population[tp$period == LAST_OBS], tp$population[tp$period == as.numeric(input$target)])
    d$value <- d$value / 5
    d
  })

  output$p_dec <- renderPlot({
    d <- dec()
    lab <- c(reference = period_label(LAST_OBS), size = tr("dec_size"), ageing = tr("dec_age"),
             risk = tr("dec_risk"), target = period_label(as.numeric(input$target)))
    d$label <- factor(lab[d$component], levels = lab)
    d$end <- cumsum(ifelse(d$component %in% c("reference", "target"), 0, d$value)) + d$value[1]
    d$start <- c(0, head(d$end, -1))
    d$start[d$component == "target"] <- 0
    d$end[d$component == "reference"] <- d$value[1]
    d$end[d$component == "target"] <- d$value[d$component == "target"]
    d$type <- ifelse(d$component %in% c("reference", "target"), "total",
                     ifelse(d$value >= 0, "up", "down"))
    ggplot(d, aes(xmin = as.numeric(label) - .38, xmax = as.numeric(label) + .38, ymin = start, ymax = end, fill = type)) +
      geom_rect() +
      geom_text(aes(x = as.numeric(label), y = pmax(start, end), label = ifelse(type == "total", fmt(value), sprintf("%+.0f", value))),
                vjust = -0.4, size = 4.2) +
      scale_x_continuous(breaks = seq_along(levels(d$label)), labels = levels(d$label)) +
      scale_fill_manual(values = c(total = "#1f5f8b", up = "#d17a22", down = "#4c9a6a"), guide = "none") +
      labs(x = NULL, y = tr("lab_cases_year")) + expand_limits(y = 0)
  })

  output$dec_text <- renderUI({
    d <- dec(); ch <- d$value[5] - d$value[1]
    sh <- 100 * d$value[2:4] / ch
    HTML(sprintf(tr("dec_text"), fmt(d$value[1]), period_label(LAST_OBS), fmt(d$value[5]),
                 period_label(as.numeric(input$target)), fmt(ch),
                 fmt(d$value[2]), sh[1], fmt(d$value[3]), sh[2], sprintf("%+.0f", d$value[4]), sh[3]))
  })
  output$t_dec <- renderTable({
    d <- dec()
    data.frame(` ` = c(tr("dec_ref"), tr("dec_size"), tr("dec_age"), tr("dec_risk"), tr("dec_tgt")),
               `N/år` = fmt(d$value), check.names = FALSE)
  })

  # ---- 6. Healthcare burden ------------------------------------------------
  output$bur_intro <- renderUI(HTML(tr("bur_html")))
  output$h_bur_ass <- renderText(tr("h_bur_ass"))
  output$h_bur <- renderText(tr("h_bur"))
  output$h_bur_tab <- renderText(tr("h_bur_tab"))
  ASSUME <- default_burden_assumptions()
  tr_keys <- function() c(as = tr("tx_as"), rp = tr("tx_rp"), rt = tr("tx_rt"), adt = tr("tx_adt"), pal = tr("tx_pal"))

  ann <- reactive(annual_cases(obs_year(), proj()))
  prev <- reactive({ req(input$mort); prevalence_series(ann(), annual_mort = input$mort / 100, max_years = 20) })
  bur <- reactive({ req(input$workup, input$fu, input$fu_cost); burden_table(ann(), prev(), c(2024, 2035, 2045, 2055, 2069), ASSUME,
                               workup_nok = input$workup, followups_per_prev = input$fu,
                               cost_followup_nok = input$fu_cost) })

  output$t_mix <- renderTable({
    out <- data.frame(tr_keys()[ASSUME$key], paste0(100 * ASSUME$share, " %"), fmt(ASSUME$cost_nok))
    names(out) <- c(tr("col_tx"), tr("col_share"), tr("col_unit"))
    out
  })

  output$p_prev <- renderPlot({
    a <- ann(); pv <- prev()
    d <- rbind(data.frame(year = a$year, value = a$cases, what = tr("lab_new")),
               data.frame(year = pv$year, value = pv$prevalence / 10, what = tr("lab_prev10")))
    ggplot(d, aes(year, value, colour = what)) +
      geom_vline(xintercept = 2024.5, linetype = 3) +
      geom_line(linewidth = 1.2) +
      scale_colour_manual(values = c("#d17a22", "#1f5f8b"), name = NULL) +
      labs(x = NULL, y = NULL) + expand_limits(y = 0)
  })

  output$p_cost <- renderPlot({
    b <- bur()
    long <- data.frame(year = rep(b$year, 5), tx = rep(tr_keys()[ASSUME$key], each = nrow(b)),
                       n = as.vector(as.matrix(b[, ASSUME$key])))
    long$tx <- factor(long$tx, levels = tr_keys()[ASSUME$key])
    ggplot(long, aes(factor(year), n, fill = tx)) + geom_col(width = 0.7) +
      scale_fill_manual(values = c("#bcd3e3", "#5c8fb5", "#1f5f8b", "#0b2e4a", "#d17a22"), name = NULL) +
      labs(x = NULL, y = tr("lab_treat"))
  })

  output$t_bur <- renderTable({
    b <- bur()
    out <- data.frame(as.integer(b$year), fmt(b$cases), fmt(b$prevalence), fmt(b$rp + b$rt), fmt(b$followups),
                      fmt(b$cost_mnok, 1), sprintf("%+.0f %%", 100 * (b$cost_mnok / b$cost_mnok[1] - 1)))
    names(out) <- c(tr("col_year"), tr("col_cases"), tr("col_prev"), tr("col_curative"),
                    tr("col_fu"), tr("col_cost"), tr("col_vs2024"))
    out
  })
  output$bur_text <- renderUI(div(class = "small text-muted", HTML(tr("bur_text"))))

  # ---- 7. Scenarios ---------------------------------------------------------
  output$scen_intro <- renderUI(HTML(tr("scen_html")))
  output$h_scen <- renderText(tr("h_scen"))
  output$h_scen_tab <- renderText(tr("h_scen_tab"))

  scen <- reactive({
    req(input$n_periods, input$cut)
    grid <- expand.grid(method = c("constant", "drift", "apc"), alt = c("L", "M", "H"),
                        pct = c(-1, 0, 1), stringsAsFactors = FALSE)
    models <- lapply(setNames(nm = c("constant", "drift", "apc")),
                     function(mm) fit_projection_model(AGG, mm, input$n_periods))
    fps <- lapply(setNames(nm = c("L", "M", "H")), function(a) future_person_years(inputs$pop, a, FUTURE_PERIODS))
    do.call(rbind, lapply(seq_len(nrow(grid)), function(i) {
      g <- grid[i, ]
      pr <- run_projection(models[[g$method]], fps[[g$alt]], CUTS[[input$cut]], g$pct)
      data.frame(g, period = FUTURE_PERIODS, row.names = NULL, cases = as.vector(tapply(pr$cases, pr$period, sum)) / 5)
    }))
  })

  output$p_scen <- renderPlot({
    s <- scen()
    s$pct_lab <- factor(sprintf("%+g %%/år", s$pct), levels = c("-1 %/år", "+0 %/år", "+1 %/år"))
    s$method_lab <- factor(c(constant = tr("m_constant"), drift = tr("m_drift"), apc = tr("m_apc"))[s$method],
                           levels = c(tr("m_constant"), tr("m_drift"), tr("m_apc")))
    ggplot(s, aes(period + 2, cases, colour = alt, linetype = pct_lab)) +
      geom_hline(yintercept = obs_last(), colour = "grey50", linetype = 3) +
      geom_line(linewidth = 1) +
      facet_wrap(~method_lab) +
      scale_colour_manual(values = POP_COLS, name = NULL,
                          labels = c(H = tr("alt_H"), L = tr("alt_L"), M = tr("alt_M"))) +
      scale_linetype_manual(values = c(3, 1, 2), name = tr("lab_extra_risk")) +
      labs(x = NULL, y = tr("lab_cases_year"), caption = tr("scen_caption")) +
      expand_limits(y = 0)
  })

  output$t_scen <- renderTable({
    s <- scen(); s <- s[s$period == TARGET, ]
    w <- reshape(s[, c("method", "alt", "pct", "cases")], idvar = c("method", "pct"),
                 timevar = "alt", direction = "wide")
    out <- data.frame(c(constant = tr("m_constant"), drift = tr("m_drift"), apc = tr("m_apc"))[w$method],
                      sprintf("%+g %%", w$pct), fmt(w$cases.L), fmt(w$cases.M), fmt(w$cases.H))
    names(out) <- c(tr("in_method"), tr("lab_extra_risk"), tr("alt_L"), tr("alt_M"), tr("alt_H"))
    out
  })

  # ---- 7. Validation --------------------------------------------------------
  output$val_intro <- renderUI(HTML(tr("val_html")))
  output$h_val <- renderText(tr("h_val"))
  output$h_val_tab <- renderText(tr("h_val_tab"))
  bt <- reactive({ req(input$n_periods, input$cut); do.call(rbind, lapply(c("constant", "drift", "apc"), function(mm)
    backtest(AGG, mm, n_periods = input$n_periods, holdout = 2, cut = CUTS[[input$cut]]))) })

  output$p_val <- renderPlot({
    b <- bt()
    obs <- unique(b[, c("period", "observed")])
    ggplot(b, aes(factor(period_label(period)))) +
      geom_col(data = obs, aes(y = observed / 5), fill = "grey80", width = 0.6) +
      geom_point(aes(y = predicted / 5, colour = method), size = 4, position = position_dodge(width = 0.5)) +
      scale_colour_manual(values = METH_COLS, name = NULL,
                          labels = c(constant = tr("m_constant"), drift = tr("m_drift"), apc = tr("m_apc"))) +
      labs(x = NULL, y = tr("lab_cases_year"), caption = tr("val_caption"))
  })
  output$t_val <- renderTable({
    b <- bt()
    out <- data.frame(c(constant = tr("m_constant"), drift = tr("m_drift"), apc = tr("m_apc"))[b$method],
                      period_label(b$period), fmt(b$observed / 5), fmt(b$predicted / 5),
                      sprintf("%+.1f %%", b$pct_error))
    names(out) <- c(tr("in_method"), tr("col_period"), tr("col_obs"), tr("col_pred"), tr("col_err"))
    out
  })
  output$val_text <- renderUI(HTML(tr("val_text")))

  # ---- 8. About -------------------------------------------------------------
  output$about <- renderUI(HTML(tr("about_html")))
}

shinyApp(ui, server)
