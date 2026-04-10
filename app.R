# app.R — MutaMap: DNA Sequence Mutation Analyzer
# Run with: shiny::runApp("MutaMap")
#
# Required packages:
#   install.packages(c("shiny","shinydashboard","shinycssloaders","shinyFeedback",
#                      "ggplot2","plotly","dplyr"))

library(shiny)
library(shinydashboard)
library(shinycssloaders)
library(shinyFeedback)
library(ggplot2)
library(plotly)
library(dplyr)

source("mutation_engine.R")   # simulation logic
source("codon_table.R")       # codon table (already sourced inside engine too)

# ── Sample sequence ────────────────────────────────────────────────────────────
EXAMPLE_SEQ <- paste0(
  "ATGCGTAACGTAGCTAGCTAGCGTAGCTAATGCGTAACGTAGCTAGCTAGCGTAGCTA",
  "ATGCGTAACGTAGCTAGCTAGCGTAGCTAATGCGTAACGTAGCTAGCTAGCGTAGCTA"
)

# ══════════════════════════════════════════════════════════════════════════════
#  UI
# ══════════════════════════════════════════════════════════════════════════════

ui <- dashboardPage(
  skin = "blue",

  # ── Header ─────────────────────────────────────────────────────────────────
  dashboardHeader(
    title = HTML('&#x1F9EC; MutaMap'),
    titleWidth = 220
  ),

  # ── Sidebar ─────────────────────────────────────────────────────────────────
  dashboardSidebar(
    width = 220,
    sidebarMenu(
      menuItem("Analyzer",    tabName = "analyzer", icon = icon("dna")),
      menuItem("About",       tabName = "about",    icon = icon("circle-info"))
    )
  ),

  # ── Body ─────────────────────────────────────────────────────────────────────
  dashboardBody(
    useShinyFeedback(),
    tags$head(
      tags$link(rel = "stylesheet", type = "text/css", href = "custom.css")
    ),

    tabItems(

      # ════════════════════════════════════════════════════════════════════════
      #  TAB 1 — ANALYZER
      # ════════════════════════════════════════════════════════════════════════
      tabItem(tabName = "analyzer",

        # Tagline
        fluidRow(
          column(12,
            p(class = "tagline", "Visualize mutation pressure on any DNA sequence"),
            hr(style = "border-color:#2a2d3a;")
          )
        ),

        fluidRow(

          # ── Left column: inputs ───────────────────────────────────────────
          column(4,
            box(width = 12, title = "Sequence Input", solidHeader = FALSE,

              textAreaInput("seq_input",
                label    = "Paste DNA sequence (A, T, G, C only)",
                value    = "",
                rows     = 7,
                width    = "100%",
                placeholder = "e.g. ATGCGTAACGTAGCT..."
              ),

              fluidRow(
                column(6,
                  actionButton("load_example", "Load Example",
                               class = "btn-default", width = "100%")
                ),
                column(6,
                  actionButton("clear_seq", "Clear",
                               class = "btn-default", width = "100%")
                )
              ),

              br(),

              sliderInput("mutation_rate",
                label   = "Mutation Rate (%)",
                min     = 1, max = 30, value = 10, step = 1,
                width   = "100%"
              ),

              sliderInput("n_runs",
                label   = "Simulation Runs",
                min     = 10, max = 100, value = 50, step = 10,
                width   = "100%"
              ),

              br(),

              actionButton("run_sim", "⚡  Analyze Mutations",
                           class = "btn-primary", width = "100%")
            )
          ),

          # ── Right column: lollipop chart ──────────────────────────────────
          column(8,
            box(width = 12, title = "Mutation Hotspot Map", solidHeader = FALSE,
              withSpinner(
                plotlyOutput("lollipop_chart", height = "380px"),
                color = "#00f5a0", type = 4
              )
            )
          )
        ),

        # ── Stats row ──────────────────────────────────────────────────────
        fluidRow(
          column(12,
            box(width = 12, title = "Sequence Statistics", solidHeader = FALSE,

              fluidRow(
                column(2, uiOutput("stat_length")),
                column(2, uiOutput("stat_gc")),
                column(2, uiOutput("stat_mutated")),
                column(2, uiOutput("stat_hotspot")),
                column(4,
                  div(style = "padding: 8px 0 4px; color: #8892a4; font-size:0.8rem;
                               text-transform:uppercase; letter-spacing:1px;",
                    "GC Content"
                  ),
                  div(class = "progress",
                    div(id = "gc_bar", class = "progress-bar",
                        role = "progressbar", style = "width:0%",
                        "0%")
                  ),
                  br(),
                  div(style = "padding: 4px 0; color: #8892a4; font-size:0.8rem;
                               text-transform:uppercase; letter-spacing:1px;",
                    "Syn / Non-syn ratio"
                  ),
                  withSpinner(
                    plotlyOutput("donut_chart", height = "140px"),
                    color = "#00f5a0", type = 4
                  )
                )
              )
            )
          )
        ),

        # ── Sequence viewer row ────────────────────────────────────────────
        fluidRow(
          column(12,
            box(width = 12, title = "Mutated Sequence Viewer", solidHeader = FALSE,

              p(style = "color:#8892a4; font-size:0.82rem;",
                HTML("<span style='color:#ff6b6b;'>&#9632;</span> Non-synonymous &nbsp;
                      <span style='color:#ffd93d;'>&#9632;</span> Synonymous &nbsp;
                      <span style='color:#8892a4;'>&#9632;</span> Unchanged")),

              htmlOutput("seq_viewer"),

              br(),

              fluidRow(
                column(3,
                  downloadButton("download_csv", "Download Report CSV",
                                 class = "btn-default")
                ),
                column(3,
                  actionButton("copy_seq", "Copy Mutated Sequence",
                               class = "btn-default")
                )
              )
            )
          )
        )
      ), # end analyzer tab

      # ════════════════════════════════════════════════════════════════════════
      #  TAB 2 — ABOUT
      # ════════════════════════════════════════════════════════════════════════
      tabItem(tabName = "about",
        box(width = 8, title = "About MutaMap",
          HTML("
            <p style='color:#e2e8f0;'>
              <strong style='color:#00f5a0;'>MutaMap</strong> is a DNA Sequence Mutation
              Analyzer built entirely in R + Shiny.
            </p>
            <p style='color:#8892a4;'>
              It simulates random point mutations (SNPs) across a user-provided DNA sequence,
              runs the simulation multiple times, and aggregates mutation frequency per position
              to reveal <em>hotspots</em> — positions under higher mutation pressure.
            </p>
            <hr style='border-color:#2a2d3a;'/>
            <h4 style='color:#00f5a0;'>How it works</h4>
            <ol style='color:#8892a4;'>
              <li>Each base in the sequence is independently tested against the mutation rate.</li>
              <li>If a base mutates, a random alternative base is selected.</li>
              <li>The codon containing that base is looked up in the standard genetic code table.</li>
              <li>If the amino acid changes → <span style='color:#ff6b6b;'>Non-synonymous</span>.
                  If it stays the same → <span style='color:#ffd93d;'>Synonymous</span>.</li>
              <li>This is repeated for N simulation runs; frequency is aggregated per position.</li>
            </ol>
            <hr style='border-color:#2a2d3a;'/>
            <p style='color:#8892a4; font-size:0.85rem;'>
              Built with: <code>shiny</code>, <code>shinydashboard</code>,
              <code>ggplot2</code>, <code>plotly</code>
            </p>
          ")
        )
      )

    ) # end tabItems
  ) # end dashboardBody
) # end dashboardPage


# ══════════════════════════════════════════════════════════════════════════════
#  SERVER
# ══════════════════════════════════════════════════════════════════════════════

server <- function(input, output, session) {

  # ── Reactive values ─────────────────────────────────────────────────────────
  sim_result   <- reactiveVal(NULL)
  sim_stats    <- reactiveVal(NULL)
  valid_seq    <- reactiveVal(NULL)

  # ── Load example ────────────────────────────────────────────────────────────
  observeEvent(input$load_example, {
    updateTextAreaInput(session, "seq_input", value = EXAMPLE_SEQ)
  })

  # ── Clear ───────────────────────────────────────────────────────────────────
  observeEvent(input$clear_seq, {
    updateTextAreaInput(session, "seq_input", value = "")
    sim_result(NULL)
    sim_stats(NULL)
    valid_seq(NULL)
  })

  # ── Run simulation ───────────────────────────────────────────────────────────
  observeEvent(input$run_sim, {
    req(input$seq_input)
    hideFeedback("seq_input")

    seq_clean <- tryCatch(
      clean_sequence(input$seq_input),
      error = function(e) {
        showFeedbackDanger("seq_input", text = as.character(e$message))
        NULL
      }
    )
    req(seq_clean)
    showFeedbackSuccess("seq_input", text = paste0(nchar(seq_clean), " bases loaded"))
    valid_seq(seq_clean)

    rate <- input$mutation_rate / 100

    withProgress(message = "Running simulation...", value = 0, {
      result <- run_simulation(seq_clean, rate, n_runs = input$n_runs)
      incProgress(0.7, detail = "Computing statistics...")
      stats  <- compute_stats(result, seq_clean)
      incProgress(0.3, detail = "Done.")
    })

    sim_result(result)
    sim_stats(stats)

    # Update GC progress bar via JS
    session$sendCustomMessage("update_gc_bar",
      list(pct = stats$gc_content)
    )
  })

  # ── JS handler for GC bar ────────────────────────────────────────────────────
  observe({
    insertUI(
      selector = "head",
      where    = "beforeEnd",
      ui       = tags$script(HTML("
        Shiny.addCustomMessageHandler('update_gc_bar', function(msg) {
          var bar = document.getElementById('gc_bar');
          if (bar) {
            bar.style.width = msg.pct + '%';
            bar.innerText   = msg.pct + '%';
          }
        });
      ")),
      immediate = TRUE
    )
  })

  # ── Lollipop chart ───────────────────────────────────────────────────────────
  output$lollipop_chart <- renderPlotly({
    req(sim_result())
    freq_df <- sim_result()$freq_df

    # Color mapping
    freq_df$color <- dplyr::case_when(
      freq_df$mutation_type == "non-synonymous" ~ "#ff6b6b",
      freq_df$mutation_type == "synonymous"     ~ "#ffd93d",
      TRUE                                       ~ "#3a3d4a"
    )

    freq_df$tooltip <- paste0(
      "Position: ",      freq_df$position,      "<br>",
      "Original: ",      freq_df$original_base,  "<br>",
      "Top Mutant: ",    ifelse(is.na(freq_df$top_mutant), "–", freq_df$top_mutant), "<br>",
      "Type: ",          freq_df$mutation_type,  "<br>",
      "Frequency: ",     freq_df$frequency, "/", sim_result()$n_runs
    )

    p <- ggplot(freq_df, aes(x = position, y = frequency, text = tooltip)) +
      geom_segment(aes(xend = position, yend = 0),
                   color = freq_df$color, linewidth = 0.6, alpha = 0.7) +
      geom_point(color  = freq_df$color, size = 2.5, alpha = 0.9) +
      scale_y_continuous(limits = c(0, sim_result()$n_runs)) +
      labs(x = "Sequence Position", y = "Mutation Frequency") +
      theme_minimal(base_family = "sans") +
      theme(
        plot.background  = element_rect(fill = "#1a1d27", color = NA),
        panel.background = element_rect(fill = "#1a1d27", color = NA),
        panel.grid.major = element_line(color = "#2a2d3a", linewidth = 0.4),
        panel.grid.minor = element_blank(),
        axis.text        = element_text(color = "#8892a4", size = 8),
        axis.title       = element_text(color = "#8892a4", size = 9)
      )

    ggplotly(p, tooltip = "text") |>
      layout(
        paper_bgcolor = "#1a1d27",
        plot_bgcolor  = "#1a1d27",
        font          = list(color = "#8892a4")
      ) |>
      config(displayModeBar = FALSE)
  })

  # ── Stats cards ───────────────────────────────────────────────────────────────
  stat_card_ui <- function(value, label) {
    div(class = "stat-card",
      div(class = "stat-number", value),
      div(class = "stat-label",  label)
    )
  }

  output$stat_length   <- renderUI({
    req(sim_stats())
    stat_card_ui(sim_stats()$seq_length, "Sequence Length")
  })
  output$stat_gc       <- renderUI({
    req(sim_stats())
    stat_card_ui(paste0(sim_stats()$gc_content, "%"), "GC Content")
  })
  output$stat_mutated  <- renderUI({
    req(sim_stats())
    stat_card_ui(sim_stats()$n_mutated, "Positions Mutated")
  })
  output$stat_hotspot  <- renderUI({
    req(sim_stats())
    hs <- sim_stats()$hotspot_pos
    stat_card_ui(ifelse(is.na(hs), "–", hs), "Hotspot Position")
  })

  # ── Donut chart ──────────────────────────────────────────────────────────────
  output$donut_chart <- renderPlotly({
    req(sim_stats())
    s <- sim_stats()

    total <- s$n_syn + s$n_nonsyn
    if (total == 0) {
      return(plotly_empty() |>
        layout(paper_bgcolor = "#1a1d27",
               annotations = list(text = "No mutations yet",
                                  showarrow = FALSE,
                                  font = list(color = "#8892a4"))))
    }

    plot_ly(
      labels = c("Synonymous", "Non-synonymous"),
      values = c(s$n_syn, s$n_nonsyn),
      type   = "pie",
      hole   = 0.55,
      marker = list(colors = c("#ffd93d", "#ff6b6b"),
                    line   = list(color = "#1a1d27", width = 2)),
      textinfo     = "percent",
      hoverinfo    = "label+value",
      showlegend   = FALSE
    ) |>
      layout(
        paper_bgcolor = "#1a1d27",
        plot_bgcolor  = "#1a1d27",
        margin        = list(t = 0, b = 0, l = 0, r = 0),
        font          = list(color = "#8892a4", size = 10)
      ) |>
      config(displayModeBar = FALSE)
  })

  # ── Sequence viewer (color-coded HTML) ───────────────────────────────────────
  output$seq_viewer <- renderUI({
    req(sim_result())
    res         <- sim_result()
    orig        <- res$original_vec
    mut         <- res$mutated_vec
    freq_df     <- res$freq_df
    n           <- length(orig)

    # Build color-coded HTML for mutated sequence
    mut_html <- sapply(seq_len(n), function(i) {
      base <- mut[i]
      if (base == orig[i]) {
        sprintf("<span style='color:#8892a4;'>%s</span>", base)
      } else {
        type  <- freq_df$mutation_type[i]
        color <- if (type == "non-synonymous") "#ff6b6b" else "#ffd93d"
        sprintf("<span style='color:%s; font-weight:bold;'>%s</span>", color, base)
      }
    })

    orig_html <- sapply(orig, function(b) {
      sprintf("<span style='color:#4a5568;'>%s</span>", b)
    })

    div(id = "seq_viewer",
      HTML(paste0(
        "<div style='margin-bottom:6px; color:#8892a4; font-size:0.75rem;'>MUTATED</div>",
        paste(mut_html,  collapse = ""), "<br/>",
        "<div style='margin-top:8px; margin-bottom:6px; color:#8892a4; font-size:0.75rem;'>ORIGINAL</div>",
        paste(orig_html, collapse = "")
      ))
    )
  })

  # ── Download CSV ─────────────────────────────────────────────────────────────
  output$download_csv <- downloadHandler(
    filename = function() paste0("mutamap_report_", Sys.Date(), ".csv"),
    content  = function(file) {
      req(sim_result())
      df <- build_export_df(sim_result())
      write.csv(df, file, row.names = FALSE)
    }
  )

  # ── Copy sequence button (JS fallback) ───────────────────────────────────────
  observeEvent(input$copy_seq, {
    req(sim_result())
    mutated_str <- paste(sim_result()$mutated_vec, collapse = "")
    session$sendCustomMessage("copy_to_clipboard", list(text = mutated_str))
    showNotification("Mutated sequence copied to clipboard!", type = "message", duration = 3)
  })

  observe({
    insertUI(
      selector = "head",
      where    = "beforeEnd",
      ui       = tags$script(HTML("
        Shiny.addCustomMessageHandler('copy_to_clipboard', function(msg) {
          if (navigator.clipboard && window.isSecureContext) {
            navigator.clipboard.writeText(msg.text);
          } else {
            var el = document.createElement('textarea');
            el.value = msg.text;
            document.body.appendChild(el);
            el.select();
            document.execCommand('copy');
            document.body.removeChild(el);
          }
        });
      ")),
      immediate = TRUE
    )
  })

} # end server

# ── Launch ─────────────────────────────────────────────────────────────────────
shinyApp(ui, server)
