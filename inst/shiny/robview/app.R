# robview Shiny application
# This file is intentionally structured so that shiny functions are only
# evaluated at runtime (inside shinyApp()), never at parse/install time.

shiny::shinyApp(

  ui = local({
    custom_css <- "
  body, h1, h2, h3, h4, h5, h6 {
    font-family: 'Inter', system-ui, -apple-system, 'Segoe UI', Roboto,
                 'Helvetica Neue', Arial, sans-serif;
  }

  /* Force navbar to always show items horizontally, never collapse */
  .navbar-collapse { display: flex !important; }
  .navbar-toggler  { display: none !important; }
  .navbar-nav { flex-direction: row !important; }
  .navbar-nav .nav-link { padding: 0.5rem 0.9rem !important; white-space: nowrap; }

  /* Brand */
  .navbar-brand { font-size: 1.2rem; letter-spacing: -0.5px; padding-right: 1rem; }

  /* Hero */
  .hero-section {
    background: linear-gradient(135deg,#1a2a3a 0%,#2C3E50 50%,#34495e 100%);
    border-radius:12px; padding:3.5rem 2rem; color:white; margin-bottom:1.5rem;
  }
  .hero-section h1 { font-size:3rem; font-weight:800; letter-spacing:-1px; }
  .hero-section p  { font-size:1.15rem; opacity:0.85; }

  /* Feature cards */
  .feature-card {
    border:none !important; border-radius:10px;
    box-shadow:0 2px 12px rgba(0,0,0,.08);
    padding:1.8rem 1.2rem; text-align:center; height:100%;
    transition:transform .15s,box-shadow .15s; background:white;
  }
  .feature-card:hover { transform:translateY(-3px); box-shadow:0 6px 20px rgba(0,0,0,.12); }
  .feature-icon { font-size:2.4rem; margin-bottom:.75rem; }

  /* Sidebar control cards */
  .ctrl-card {
    border:none !important; border-radius:10px;
    box-shadow:0 2px 10px rgba(0,0,0,.07);
    padding:1rem; margin-bottom:.85rem; background:white;
  }
  .ctrl-card .section-label {
    font-size:.7rem; font-weight:700; letter-spacing:.08em;
    text-transform:uppercase; color:#7f8c8d; margin-bottom:.5rem; display:block;
  }

  /* Main content card */
  .main-card {
    border:none !important; border-radius:10px;
    box-shadow:0 2px 12px rgba(0,0,0,.07); overflow:hidden; background:white;
  }
  .main-card .card-header {
    background:white; border-bottom:1px solid #ecf0f1;
    padding:.75rem 1rem; display:flex; align-items:center;
    justify-content:space-between;
  }

  /* Step badge */
  .step-badge {
    display:inline-flex; align-items:center; justify-content:center;
    width:22px; height:22px; background:#2C3E50; color:white;
    border-radius:50%; font-size:.72rem; font-weight:700;
    margin-right:.35rem; flex-shrink:0;
  }

  /* Empty state */
  .no-data-placeholder { padding:3rem 1rem; text-align:center; color:#bdc3c7; }
  .no-data-placeholder i { font-size:3rem; display:block; margin-bottom:1rem; }

  /* About page */
  .about-card {
    border:none !important; border-radius:10px;
    box-shadow:0 2px 12px rgba(0,0,0,.07); padding:1.5rem; margin-bottom:1rem;
    background:white;
  }
  .citation-box {
    background:#f8f9fa; border-left:4px solid #2C3E50;
    padding:.75rem 1rem; font-family:monospace; font-size:.82rem;
    border-radius:0 6px 6px 0; margin:.5rem 0 1rem;
  }

  /* DT table */
  table.dataTable { font-size:.85rem; }
  table.dataTable td { vertical-align:middle !important; }
  .dataTables_wrapper .dataTables_info { font-size:.8rem; color:#95a5a6; }

  /* File input full width */
  .shiny-input-container { width:100% !important; }
  .form-group { margin-bottom:.5rem; }
"

    tool_choices <- c(
      "RoB 2"                 = "ROB2",
      "RoB 2 (Cluster)"       = "ROB2-Cluster",
      "ROBINS-I"              = "ROBINS-I",
      "ROBINS-E"              = "ROBINS-E",
      "QUADAS-2"              = "QUADAS-2",
      "QUADAS-C"              = "QUADAS-C",
      "QUIPS"                 = "QUIPS",
      "ROBIS"                 = "ROBIS",
      "PROBAST"               = "PROBAST",
      "NOS - Cohort"          = "NOS-Cohort",
      "NOS - Case-Control"    = "NOS-CaseControl",
      "NOS - Cross-Sectional" = "NOS-CrossSectional",
      "GRADE"                 = "GRADE",
      "Generic"               = "Generic"
    )

    shiny::navbarPage(
      title = shiny::tags$span(
        shiny::tags$strong("robview"),
        shiny::tags$span(
          " \u2014 Risk-of-Bias Visualization",
          style = "font-weight:300; font-size:.85em; color:rgba(255,255,255,.65); margin-left:4px;"
        )
      ),
      id        = "navbar",
      collapsible = FALSE,
      fluid     = TRUE,
      header    = shiny::tags$head(
        shiny::tags$link(
          href = "https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700;800&display=swap",
          rel  = "stylesheet"
        ),
        shiny::tags$style(shiny::HTML(custom_css))
      ),
      theme = bslib::bs_theme(
        bootswatch   = "flatly",
        primary      = "#2C3E50",
        "navbar-bg"  = "#2C3E50"
      ),

      # HOME
      shiny::tabPanel("Home", icon = shiny::icon("house"),
        shiny::div(class = "container-fluid py-4 px-4",
          shiny::div(class = "hero-section text-center",
            shiny::h1(shiny::tags$strong("robview")),
            shiny::p("Publication-quality risk-of-bias visualizations for systematic reviews"),
            shiny::tags$br(),
            shiny::actionButton("go_data", "Start visualizing",
              class = "btn btn-light btn-lg px-5 me-2",
              icon  = shiny::icon("chart-bar"), style = "font-weight:600;"
            ),
            shiny::tags$a(href="https://github.com/abuawwadmhmd-art/robview", target="_blank",
              class="btn btn-outline-light btn-lg px-4",
              shiny::icon("github"), " GitHub"
            )
          ),
          shiny::fluidRow(class="g-3 my-3",
            shiny::column(3, shiny::div(class="feature-card",
              shiny::div(class="feature-icon", style="color:#2C3E50;", shiny::icon("layer-group")),
              shiny::h6(shiny::tags$strong("14 Assessment Tools")),
              shiny::p(class="text-muted small mb-0",
                "RoB 2, ROBINS-I/E, QUADAS-2/C, QUIPS, ROBIS, PROBAST, NOS, GRADE, Generic")
            )),
            shiny::column(3, shiny::div(class="feature-card",
              shiny::div(class="feature-icon", style="color:#27AE60;", shiny::icon("circle-half-stroke")),
              shiny::h6(shiny::tags$strong("4 Plot Types")),
              shiny::p(class="text-muted small mb-0",
                "Traffic-light, summary bar, NOS star, forest + ROB")
            )),
            shiny::column(3, shiny::div(class="feature-card",
              shiny::div(class="feature-icon", style="color:#E67E22;", shiny::icon("pen-to-square")),
              shiny::h6(shiny::tags$strong("Inline Editing")),
              shiny::p(class="text-muted small mb-0",
                "Edit study names, judgements and weights directly in the browser")
            )),
            shiny::column(3, shiny::div(class="feature-card",
              shiny::div(class="feature-icon", style="color:#8E44AD;", shiny::icon("file-export")),
              shiny::h6(shiny::tags$strong("Export & Reports")),
              shiny::p(class="text-muted small mb-0",
                "PNG / SVG / PDF figures, plus formatted Word or PDF reports")
            ))
          ),
          shiny::div(class="about-card",
            shiny::h5(shiny::tags$strong("Quick start")),
            shiny::tags$hr(style="margin:.5rem 0 1rem;"),
            shiny::fluidRow(
              shiny::column(6,
                shiny::div(class="d-flex align-items-start mb-2",
                  shiny::span(class="step-badge","A"),
                  shiny::tags$strong("Upload your own data")
                ),
                shiny::tags$ol(class="small text-muted ps-4",
                  shiny::tags$li("Open the ", shiny::tags$strong("Data"), " tab, select your tool"),
                  shiny::tags$li("Upload a CSV or Excel file: col 1 = Study, remaining cols = domains"),
                  shiny::tags$li("Optional: add an ", shiny::tags$code("Overall"), " and/or ", shiny::tags$code("Weight"), " column"),
                  shiny::tags$li("Open the ", shiny::tags$strong("Plots"), " tab")
                ),
                shiny::div(class="alert alert-info small p-2 mt-2 mb-0",
                  shiny::icon("circle-info"), " Download a pre-formatted CSV template from the Data tab."
                )
              ),
              shiny::column(6,
                shiny::div(class="d-flex align-items-start mb-2",
                  shiny::span(class="step-badge","B"),
                  shiny::tags$strong("Use example data")
                ),
                shiny::tags$ol(class="small text-muted ps-4",
                  shiny::tags$li("Open the ", shiny::tags$strong("Data"), " tab"),
                  shiny::tags$li("Select any assessment tool"),
                  shiny::tags$li("Click ", shiny::tags$strong("Load example data")),
                  shiny::tags$li("Click any cell to edit values or add/remove rows"),
                  shiny::tags$li("Open the ", shiny::tags$strong("Plots"), " tab")
                )
              )
            )
          )
        )
      ),

      # DATA
      shiny::tabPanel("Data", icon = shiny::icon("table"),
        shiny::div(class="container-fluid py-4 px-4",
          shiny::fluidRow(
            shiny::column(3,
              shiny::div(class="ctrl-card",
                shiny::span(class="section-label", shiny::span(class="step-badge","1"), " Select tool"),
                shiny::selectInput("tool", NULL, choices=tool_choices, selected="ROB2", width="100%"),
                shiny::uiOutput("tool_citation_ui")
              ),
              shiny::div(class="ctrl-card",
                shiny::span(class="section-label", shiny::span(class="step-badge","2"), " Load data"),
                shiny::fileInput("upload_file", NULL,
                  accept      = c(".csv","text/csv",".xlsx",".xls",
                                  "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                                  "application/vnd.ms-excel"),
                  buttonLabel = list(shiny::icon("upload"), " Browse"),
                  placeholder = "CSV or Excel file",
                  width       = "100%"
                ),
                shiny::p(class="text-muted", style="font-size:.75rem; margin-top:-.25rem;",
                  shiny::icon("info-circle"), " Accepts .csv, .xlsx, .xls"),
                shiny::div(class="text-center text-muted small my-1", "\u2014 or \u2014"),
                shiny::actionButton("load_example", "Load example data",
                  class="btn btn-outline-secondary btn-sm w-100",
                  icon=shiny::icon("database")
                ),
                shiny::actionButton("load_forest_example", "Load forest-plot example",
                  class="btn btn-outline-secondary btn-sm w-100 mt-2",
                  icon=shiny::icon("chart-line")
                ),
                shiny::tags$hr(style="margin:.75rem 0;"),
                shiny::downloadButton("dl_template", "Download CSV template",
                  class="btn btn-outline-secondary btn-sm w-100",
                  icon=shiny::icon("file-csv")
                )
              ),
              shiny::div(class="ctrl-card",
                shiny::span(class="section-label", shiny::span(class="step-badge","3"), " Edit data"),
                shiny::p(class="text-muted small mb-2",
                  "Double-click any cell to edit it. Click a row to select it."),
                shiny::actionButton("add_study", "Add new row",
                  class="btn btn-outline-primary btn-sm w-100 mb-2",
                  icon=shiny::icon("plus")
                ),
                shiny::actionButton("delete_study", "Delete selected row",
                  class="btn btn-outline-danger btn-sm w-100",
                  icon=shiny::icon("trash")
                )
              ),
              shiny::div(class="ctrl-card",
                shiny::span(class="section-label", shiny::span(class="step-badge","4"), " Export data"),
                shiny::downloadButton("dl_data", "Export as CSV",
                  class="btn btn-outline-secondary btn-sm w-100 mb-2",
                  icon=shiny::icon("download")
                ),
                shiny::downloadButton("dl_data_xlsx", "Export as Excel",
                  class="btn btn-outline-secondary btn-sm w-100",
                  icon=shiny::icon("file-excel")
                )
              )
            ),
            shiny::column(9,
              shiny::div(class="main-card",
                shiny::div(class="card-header",
                  shiny::div(shiny::tags$strong("Data table"), shiny::uiOutput("tool_info_inline")),
                  shiny::uiOutput("data_header_badge")
                ),
                shiny::div(class="card-body p-0",
                  shiny::uiOutput("data_empty_state"),
                  shiny::conditionalPanel(
                    condition="output.has_data",
                    shiny::div(class="p-2", DT::DTOutput("data_table", width="100%"))
                  )
                )
              )
            )
          )
        )
      ),

      # PLOTS
      shiny::tabPanel("Plots", icon = shiny::icon("chart-bar"),
        shiny::div(class="container-fluid py-4 px-4",
          shiny::uiOutput("plots_no_data_ui"),
          shiny::conditionalPanel(
            condition="output.has_data",
            shiny::fluidRow(
              shiny::column(3,
                shiny::div(class="ctrl-card",
                  shiny::span(class="section-label", "Plot type"),
                  shiny::radioButtons("plot_type", NULL,
                    choices=c(
                      "Traffic light" = "traffic",
                      "Summary bar"   = "summary",
                      "NOS star"      = "nos_star",
                      "Forest + ROB"  = "forest"
                    ),
                    selected="traffic"
                  )
                ),
                shiny::div(class="ctrl-card",
                  shiny::span(class="section-label", "Appearance"),
                  shiny::selectInput("colour_palette", "Colour palette",
                    choices=c("Cochrane"="cochrane","Colourblind-safe"="colourblind"),
                    selected="cochrane", width="100%"
                  ),
                  shiny::conditionalPanel(
                    condition="input.plot_type !== 'nos_star'",
                    shiny::checkboxInput("show_overall","Include Overall domain",value=TRUE)
                  ),
                  shiny::conditionalPanel(
                    condition="input.plot_type === 'traffic'",
                    shiny::checkboxInput("show_labels","Show judgement labels in symbols",value=FALSE)
                  ),
                  shiny::conditionalPanel(
                    condition="input.plot_type === 'forest'",
                    shiny::numericInput("null_value","Null value (x-intercept)",value=0,step=.1,width="100%"),
                    shiny::checkboxInput("log_scale","Log scale (ratio measures)",value=FALSE),
                    shiny::textInput("x_lab","X-axis label",value="Effect estimate (95% CI)",width="100%")
                  )
                ),
                shiny::div(class="ctrl-card",
                  shiny::span(class="section-label", "Download figure"),
                  shiny::selectInput("dl_format","Format",
                    choices=c("PNG"="png",
                      if (requireNamespace("svglite", quietly=TRUE)) c("SVG"="svg"),
                      "PDF"="pdf"),
                    selected="png", width="100%"
                  ),
                  shiny::fluidRow(
                    shiny::column(6, shiny::numericInput("dl_width","Width (in)",value=10,min=3,max=40,step=.5)),
                    shiny::column(6, shiny::numericInput("dl_height","Height (in)",value=6,min=2,max=40,step=.5))
                  ),
                  shiny::numericInput("dl_dpi","DPI",value=300,min=72,max=600,step=50,width="100%"),
                  shiny::downloadButton("dl_plot","Download figure",
                    class="btn btn-primary btn-sm w-100 mt-1",icon=shiny::icon("download")
                  )
                ),
                shiny::div(class="ctrl-card",
                  shiny::span(class="section-label", "Export report"),
                  shiny::selectInput("report_format","Format",
                    choices=c("Word (.docx)"="docx","PDF (.pdf)"="pdf"),
                    selected="docx", width="100%"
                  ),
                  shiny::textInput("report_title","Title",value="Risk-of-Bias Assessment",width="100%"),
                  shiny::textInput("report_author","Author (optional)",value="",width="100%"),
                  shiny::downloadButton("dl_report","Generate report",
                    class="btn btn-success btn-sm w-100 mt-1",icon=shiny::icon("file-word")
                  )
                )
              ),
              shiny::column(9,
                shiny::div(class="main-card",
                  shiny::div(class="card-header",
                    shiny::tags$strong("Plot preview"),
                    shiny::uiOutput("plot_subtitle_ui")
                  ),
                  shiny::div(class="card-body p-3",
                    shinycssloaders::withSpinner(
                      shiny::plotOutput("rob_plot", width="100%", height="auto"),
                      type=4, color="#2C3E50", size=.8
                    ),
                    shiny::uiOutput("plot_error_ui")
                  )
                )
              )
            )
          )
        )
      ),

      # ABOUT
      shiny::tabPanel("About", icon = shiny::icon("circle-info"),
        shiny::div(class="container py-4",
          shiny::fluidRow(
            shiny::column(8,
              shiny::div(class="about-card",
                shiny::h5(shiny::tags$strong("About robview")),
                shiny::tags$hr(style="margin:.5rem 0 1rem;"),
                shiny::p("robview is a ground-up redesign of the ",
                  shiny::tags$a("robvis",href="https://github.com/mcguinlu/robvis",target="_blank"),
                  " R package, fixing a number of its reported issues and extending support to 14 assessment tools."),
                shiny::h6(shiny::tags$strong("Bug fixes vs. robvis")),
                shiny::tags$ul(class="small",
                  lapply(c(
                    "Fixes >8-domain truncation (issue #131)",
                    "Fixes colour aesthetic mismatch (issue #131)",
                    "Adds 'Serious' judgement level (issue #151)",
                    "Fixes single-study crash (issue #164)",
                    "Uses ROBINS-I Version 2 domain order - Nov 2024 (issue #156)",
                    "Adds QUADAS-2 applicability domains (A1-A3)",
                    "Enforces horizontal study labels (issue #81)"
                  ), function(txt) shiny::tags$li(shiny::icon("check-circle",class="text-success")," ",txt))
                )
              ),
              shiny::div(class="about-card",
                shiny::h5(shiny::tags$strong("Citation")),
                shiny::tags$hr(style="margin:.5rem 0 1rem;"),
                shiny::p(class="small",shiny::tags$strong("Cite robview:")),
                shiny::div(class="citation-box",
                  "Abuawwad MT (2026). robview: Comprehensive Visualization of Risk-of-Bias Assessments.",
                  shiny::tags$br(),
                  paste0("R package version ", utils::packageVersion("robview"), ". "),
                  shiny::tags$a("https://github.com/abuawwadmhmd-art/robview",
                    href="https://github.com/abuawwadmhmd-art/robview",target="_blank")
                ),
                shiny::p(class="small",shiny::tags$strong("Also cite the original robvis paper:")),
                shiny::div(class="citation-box",
                  "McGuinness LA, Higgins JPT (2021). Risk-of-bias VISualization (robvis).",
                  shiny::tags$br(),"Research Synthesis Methods, 12(1), 55-61. ",
                  shiny::tags$a("doi:10.1002/jrsm.1411",
                    href="https://doi.org/10.1002/jrsm.1411",target="_blank")
                )
              )
            ),
            shiny::column(4,
              shiny::div(class="about-card",
                shiny::h6(shiny::tags$strong("Author")),
                shiny::div(class="d-flex align-items-center mb-3",
                  shiny::div(class="d-flex align-items-center justify-content-center me-3 rounded-circle",
                    style="width:44px;height:44px;background:#2C3E50;color:white;font-size:1.1rem;flex-shrink:0;",
                    shiny::icon("user")
                  ),
                  shiny::div(
                    shiny::div(shiny::tags$strong("Mohammad T. Abuawwad")),
                    shiny::div(class="text-muted small","Data Science Dept., PSUT")
                  )
                ),
                shiny::div(class="d-grid gap-2",
                  shiny::tags$a(href="https://orcid.org/0000-0002-2703-0942",target="_blank",
                    class="btn btn-outline-success btn-sm",
                    shiny::icon("orcid")," ORCID: 0000-0002-2703-0942"
                  ),
                  shiny::tags$a(href="https://github.com/abuawwadmhmd-art/robview",target="_blank",
                    class="btn btn-outline-dark btn-sm",
                    shiny::icon("github")," GitHub Repository"
                  )
                )
              ),
              shiny::div(class="about-card",
                shiny::h6(shiny::tags$strong("Package info")),
                shiny::p(class="small text-muted mb-1",
                  paste0("robview ", utils::packageVersion("robview"), "  |  License: MIT")),
                shiny::tags$a("Report issues on GitHub",
                  href="https://github.com/abuawwadmhmd-art/robview/issues",
                  class="small",target="_blank"
                )
              )
            )
          )
        )
      )
    )
  }),

  server = function(input, output, session) {

    .is_nos <- function(tool) {
      tool %in% c("NOS-Cohort","NOS-CaseControl","NOS-CrossSectional")
    }

    .tool_label <- function(tool) {
      lbl <- c(ROB2="RoB 2", `ROB2-Cluster`="RoB 2 (Cluster)",
        `ROBINS-I`="ROBINS-I", `ROBINS-E`="ROBINS-E",
        `QUADAS-2`="QUADAS-2", `QUADAS-C`="QUADAS-C",
        QUIPS="QUIPS", ROBIS="ROBIS", PROBAST="PROBAST",
        `NOS-Cohort`="NOS - Cohort", `NOS-CaseControl`="NOS - Case-Control",
        `NOS-CrossSectional`="NOS - Cross-Sectional",
        GRADE="GRADE", Generic="Generic")[[tool]]
      if (is.null(lbl)) tool else lbl
    }

    .example_key <- function(tool) {
      switch(tool,
        ROB2="data_rob2",
        `ROBINS-I`="data_robins_i", `ROBINS-E`="data_robins_e",
        `QUADAS-2`="data_quadas2", `QUADAS-C`="data_quadas_c",
        QUIPS="data_quips", ROBIS="data_robis", PROBAST="data_probast",
        `NOS-Cohort`="data_nos_cohort", `NOS-CaseControl`="data_nos_cc",
        `NOS-CrossSectional`="data_nos_cs",
        GRADE="data_grade", Generic="data_rob2", NULL
      )
    }

    .make_template <- function(tool) {
      rv_tools <- tryCatch(
        utils::getFromNamespace(".rv_tools", "robview"),
        error = function(e) NULL
      )
      if (is.null(rv_tools) || is.null(rv_tools[[tool]])) return(NULL)
      domains <- rv_tools[[tool]]$domains
      domains <- domains[domains != "Overall"]
      df <- as.data.frame(
        matrix(NA_character_, nrow=3, ncol=length(domains)+1),
        stringsAsFactors=FALSE
      )
      colnames(df) <- c("Study", domains)
      df$Study <- paste0("Study ", seq_len(nrow(df)))
      default <- if (.is_nos(tool)) "0" else if (identical(tool, "GRADE")) "Not serious" else "Low"
      for (j in seq_along(domains)) df[[j+1]] <- default
      if (identical(tool, "GRADE")) df$Overall <- "High"
      df
    }

    .read_file <- function(path, ext) {
      ext <- tolower(ext)
      if (ext == "csv") {
        utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE)
      } else if (ext %in% c("xlsx","xls")) {
        if (!requireNamespace("readxl", quietly=TRUE))
          stop("Package 'readxl' is required to read Excel files.")
        as.data.frame(readxl::read_excel(path), stringsAsFactors=FALSE)
      } else {
        stop("Unsupported file type: ", ext)
      }
    }

    .write_xlsx <- function(df, path) {
      if (!requireNamespace("openxlsx", quietly=TRUE)) {
        if (!requireNamespace("writexl", quietly=TRUE))
          stop("Install 'writexl' or 'openxlsx' to export Excel files.")
        writexl::write_xlsx(df, path)
      } else {
        openxlsx::write.xlsx(df, path)
      }
    }

    rv <- shiny::reactiveValues(
      data     = NULL,
      tool     = "ROB2",
      selected = NULL,
      plot_err = NULL,
      keep_data = FALSE
    )

    # Value used when a new row is added: the tool's first judgement level
    .default_judgement <- function(tool) {
      rv_tools <- tryCatch(utils::getFromNamespace(".rv_tools","robview"), error=function(e) NULL)
      j <- if (!is.null(rv_tools)) rv_tools[[tool]]$judgements else NULL
      if (identical(tool, "GRADE")) return("Not serious")
      if (is.null(j) || .is_nos(tool)) "Low" else j[[1]]
    }

    shiny::observeEvent(input$tool, {
      rv$tool     <- input$tool
      rv$plot_err <- NULL
      # A tool change requested by "Load forest-plot example" keeps its data
      if (isTRUE(rv$keep_data)) { rv$keep_data <- FALSE; return() }
      rv$data     <- NULL
      rv$selected <- NULL
      nos <- .is_nos(input$tool)
      if (nos) {
        shiny::updateRadioButtons(session, "plot_type", selected="nos_star")
      } else if (input$plot_type == "nos_star") {
        shiny::updateRadioButtons(session, "plot_type", selected="traffic")
      }
    }, ignoreInit=TRUE)

    shiny::observeEvent(input$go_data, {
      shiny::updateTabsetPanel(session, "navbar", selected="Data")
    })

    shiny::observeEvent(input$load_forest_example, {
      df <- tryCatch(
        as.data.frame(robview::rob_example_data("data_rob2_forest"), stringsAsFactors=FALSE),
        error=function(e) { shiny::showNotification(e$message, type="error"); NULL }
      )
      if (is.null(df)) return()
      if (!identical(input$tool, "ROB2")) {
        rv$keep_data <- TRUE
        shiny::updateSelectInput(session, "tool", selected="ROB2")
      }
      rv$data     <- df
      rv$selected <- NULL
      shiny::updateRadioButtons(session, "plot_type", selected="forest")
      shiny::showNotification(
        "Loaded RoB 2 example with effect estimates. Open the Plots tab.",
        type="message", duration=4)
    })

    shiny::observeEvent(input$load_example, {
      key <- .example_key(input$tool)
      if (is.null(key)) {
        df <- .make_template(input$tool)
        if (is.null(df)) {
          shiny::showNotification("No example data for this tool.", type="warning"); return()
        }
        rv$data     <- df
        rv$selected <- NULL
        shiny::showNotification(
          "No bundled example for this tool; loaded a blank template to edit.",
          type="warning", duration=5)
        return()
      }
      df <- tryCatch(
        as.data.frame(robview::rob_example_data(key), stringsAsFactors=FALSE),
        error=function(e) { shiny::showNotification(e$message, type="error"); NULL }
      )
      if (!is.null(df)) {
        rv$data     <- df
        rv$selected <- NULL
        shiny::showNotification(
          paste0("Loaded ", nrow(df), " stud", ifelse(nrow(df)==1,"y","ies"),
                 " for ", .tool_label(input$tool)),
          type="message", duration=3
        )
      }
    })

    shiny::observeEvent(input$upload_file, {
      shiny::req(input$upload_file)
      path <- input$upload_file$datapath
      name <- input$upload_file$name
      ext  <- tools::file_ext(name)
      df   <- tryCatch(
        .read_file(path, ext),
        error=function(e) { shiny::showNotification(paste("Read error:", e$message), type="error"); NULL }
      )
      if (!is.null(df)) {
        rv$data     <- df
        rv$selected <- NULL
        shiny::showNotification(paste0("Loaded ", nrow(df), " rows from ", name),
          type="message", duration=3)
      }
    })

    shiny::observeEvent(input$add_study, {
      shiny::req(rv$data)
      new_row <- rv$data[1, , drop=FALSE]
      default <- .default_judgement(rv$tool)
      for (j in seq_along(new_row)[-1]) {
        nm <- names(new_row)[j]
        new_row[[j]] <- if (is.numeric(new_row[[j]])) {
          # star counts start at 0; weights at 1; effects are left blank
          if (.is_nos(rv$tool) && !nm %in% c("Weight","Effect","CI_lower","CI_upper")) 0
          else if (identical(nm, "Weight")) 1
          else NA_real_
        } else if (identical(rv$tool, "GRADE") && tolower(nm) == "overall") {
          "High"   # certainty scale, not the domain concern scale
        } else default
      }
      new_row[[1]] <- paste0("Study ", nrow(rv$data)+1)
      rv$data      <- rbind(rv$data, new_row)
      rownames(rv$data) <- NULL
    })

    shiny::observeEvent(input$delete_study, {
      shiny::req(rv$data)
      sel <- rv$selected
      if (length(sel)==0 || is.null(sel)) {
        shiny::showNotification("Click a row to select it first.", type="warning"); return()
      }
      idx <- sel[sel>=1 & sel<=nrow(rv$data)]
      if (length(idx)>0) {
        rv$data <- rv$data[-idx, , drop=FALSE]
        rownames(rv$data) <- NULL
        rv$selected <- NULL
      }
    })

    shiny::observeEvent(input$data_table_rows_selected, {
      rv$selected <- input$data_table_rows_selected
    })

    shiny::observeEvent(input$data_table_cell_edit, {
      info <- input$data_table_cell_edit
      row  <- info$row
      col  <- info$col + 1
      val  <- trimws(as.character(info$value))
      if (row>=1 && row<=nrow(rv$data) && col>=1 && col<=ncol(rv$data)) {
        if (is.numeric(rv$data[[col]])) {
          num <- suppressWarnings(as.numeric(val))
          if (is.na(num) && nzchar(val)) {
            shiny::showNotification(
              paste0("'", val, "' is not a number; column '",
                     names(rv$data)[col], "' is numeric. Edit ignored."),
              type="warning", duration=5)
            # redraw so the table shows the stored value again
            rv$data <- rv$data
          } else {
            rv$data[row, col] <- num
          }
        } else {
          rv$data[row, col] <- val
        }
      }
    })

    output$has_data <- shiny::reactive({ !is.null(rv$data) && nrow(rv$data)>0 })
    shiny::outputOptions(output, "has_data", suspendWhenHidden=FALSE)

    output$tool_citation_ui <- shiny::renderUI({
      rv_tools <- tryCatch(utils::getFromNamespace(".rv_tools","robview"), error=function(e) NULL)
      info <- if (!is.null(rv_tools)) rv_tools[[input$tool]] else NULL
      if (is.null(info)) return(NULL)
      shiny::div(class="small text-muted mt-1", style="font-size:.75rem; line-height:1.3;",
        info$citation)
    })

    output$tool_info_inline <- shiny::renderUI({
      n <- if (!is.null(rv$data)) nrow(rv$data) else 0
      shiny::span(class="text-muted small ms-2",
        shiny::tags$span(class="badge bg-secondary", .tool_label(input$tool)),
        if (n>0) shiny::tags$span(class="ms-1", paste0(n," stud",ifelse(n==1,"y","ies")))
      )
    })

    output$data_header_badge <- shiny::renderUI({
      if (!is.null(rv$data) && nrow(rv$data)>0)
        shiny::span(class="badge bg-success", shiny::icon("circle-check")," Data loaded")
      else
        shiny::span(class="badge bg-warning text-dark","No data")
    })

    output$data_empty_state <- shiny::renderUI({
      if (is.null(rv$data) || nrow(rv$data)==0) {
        shiny::div(class="no-data-placeholder",
          shiny::icon("table"),
          shiny::p(shiny::tags$strong("No data loaded yet.")),
          shiny::p(class="small","Upload a CSV/Excel file or click 'Load example data'.")
        )
      }
    })

    output$plots_no_data_ui <- shiny::renderUI({
      if (is.null(rv$data) || nrow(rv$data)==0) {
        shiny::div(class="alert alert-warning text-center mt-2",
          shiny::icon("triangle-exclamation")," ",
          shiny::tags$strong("No data loaded."),
          " Go to the ", shiny::tags$strong("Data"), " tab first."
        )
      }
    })

    output$data_table <- DT::renderDT({
      shiny::req(rv$data)
      df <- rv$data
      judge_cols <- setdiff(names(df), c(names(df)[1],"Weight","Effect","CI_lower","CI_upper"))
      lv  <- c("Low","Some concerns","Moderate","Serious","High","Critical",
               "Very high","Unclear","No information","NI","Very low","Poor",
               "Fair","Good","Not serious","Very serious")
      bg  <- c("#d4f0ec","#fef9c3","#fef9c3","#fde8d8","#fad7d9","#e8c0c1",
               "#e8c0c1","#e8e0f5","#e8e8e8","#e8e8e8","#fad7d9","#fad7d9",
               "#fef9c3","#d4f0ec","#d4f0ec","#fad7d9")
      if (identical(shiny::isolate(input$tool), "GRADE")) {
        bg[lv == "High"]     <- "#d4f0ec"
        bg[lv == "Moderate"] <- "#fef9c3"
        bg[lv == "Low"]      <- "#fde8d8"
        bg[lv == "Very low"] <- "#fad7d9"
      }
      DT::datatable(
        df,
        selection = "single",
        editable  = list(target="cell"),
        rownames  = FALSE,
        class     = "table table-hover table-sm table-bordered",
        options   = list(
          pageLength = 25, scrollX = TRUE, dom = "tip",
          columnDefs = list(
            list(className="dt-center", targets="_all"),
            list(width="140px", targets=0)
          )
        )
      ) |>
      DT::formatStyle(
        columns         = judge_cols,
        backgroundColor = DT::styleEqual(lv, bg)
      ) |>
      DT::formatStyle(names(df)[1], fontWeight="600")
    })

    rob_plot_obj <- shiny::reactive({
      shiny::req(rv$data, nrow(rv$data)>0)
      rv$plot_err <- NULL
      tool    <- input$tool
      ptype   <- input$plot_type
      palette <- input$colour_palette
      overall <- isTRUE(input$show_overall)
      withCallingHandlers(
        tryCatch({
          switch(ptype,
            traffic  = robview::rob_traffic_light(rv$data, tool=tool,
                         colour=palette, overall=overall,
                         label=isTRUE(input$show_labels), quiet=TRUE),
            summary  = robview::rob_summary(rv$data, tool=tool,
                         colour=palette, overall=overall, quiet=TRUE),
            nos_star = {
              if (!.is_nos(tool)) stop("NOS star plot is only available for NOS tools.")
              robview::rob_nos_star(rv$data, tool=tool, quiet=TRUE)
            },
            forest = {
              if (!"Effect" %in% names(rv$data))
                stop("Forest + ROB requires an 'Effect' column.")
              nv <- input$null_value
              if (is.null(nv) || is.na(nv)) nv <- 0
              robview::rob_forest(rv$data, tool=tool, overall=overall,
                         null_value=nv, log_scale=isTRUE(input$log_scale),
                         effect_label=input$x_lab, colour=palette, quiet=TRUE)
            },
            stop("Unknown plot type.")
          )
        }, error=function(e) { rv$plot_err <- conditionMessage(e); NULL }),
        warning=function(w) invokeRestart("muffleWarning")
      )
    })

    plot_height <- shiny::reactive({
      if (is.null(rv$data)) return(400)
      n <- nrow(rv$data)
      switch(input$plot_type,
        traffic  = max(320, n*46+130),
        summary  = max(320, n*28+160),
        nos_star = max(320, n*44+100),
        forest   = max(380, n*44+160),
        400
      )
    })

    output$rob_plot <- shiny::renderPlot({
      p <- rob_plot_obj(); shiny::req(p); print(p)
    }, height=function() plot_height(), res=120)

    output$plot_subtitle_ui <- shiny::renderUI({
      shiny::span(class="text-muted small",
        shiny::tags$span(class="badge bg-secondary me-1", .tool_label(input$tool)),
        switch(input$plot_type,
          traffic="Traffic-light plot", summary="Summary bar chart",
          nos_star="NOS star plot", forest="Forest + ROB plot", "")
      )
    })

    output$plot_error_ui <- shiny::renderUI({
      shiny::req(rv$plot_err)
      shiny::div(class="alert alert-warning mt-3 small",
        shiny::icon("triangle-exclamation")," ",
        shiny::tags$strong("Plot error: "), rv$plot_err
      )
    })

    output$dl_plot <- shiny::downloadHandler(
      filename = function() paste0("robview_", input$plot_type, "_", Sys.Date(), ".", input$dl_format),
      content  = function(file) {
        p <- rob_plot_obj()
        if (is.null(p)) {
          shiny::showNotification("No plot to download.", type = "error"); return()
        }
        tryCatch({
          ggplot2::ggsave(
            filename = file,
            plot     = p,
            width    = input$dl_width,
            height   = input$dl_height,
            dpi      = input$dl_dpi,
            bg       = "white",
            device   = input$dl_format
          )
        }, error = function(e) shiny::showNotification(paste("Download error:", e$message), type = "error", duration = 15))
      }
    )

    output$dl_data <- shiny::downloadHandler(
      filename = function() paste0("robview_data_",Sys.Date(),".csv"),
      content  = function(file) { shiny::req(rv$data); utils::write.csv(rv$data, file, row.names=FALSE) }
    )

    output$dl_data_xlsx <- shiny::downloadHandler(
      filename = function() paste0("robview_data_",Sys.Date(),".xlsx"),
      content  = function(file) {
        shiny::req(rv$data)
        tryCatch(.write_xlsx(rv$data, file),
          error=function(e) shiny::showNotification(e$message, type="error"))
      }
    )

    output$dl_template <- shiny::downloadHandler(
      filename = function() paste0("robview_template_",input$tool,".csv"),
      content  = function(file) {
        df <- tryCatch(.make_template(input$tool), error=function(e) NULL)
        if (!is.null(df)) utils::write.csv(df, file, row.names=FALSE)
      }
    )

    output$dl_report <- shiny::downloadHandler(
      filename = function() paste0("rob_report_", Sys.Date(), ".", input$report_format),
      content  = function(file) {
        shiny::req(rv$data)
        tmp <- tempfile(fileext = paste0(".", input$report_format))
        tryCatch({
          robview::rob_report(rv$data,
            tool          = input$tool,
            output_file   = tmp,
            output_format = input$report_format,
            title         = input$report_title,
            author        = if (nzchar(input$report_author)) input$report_author else "",
            overall       = isTRUE(input$show_overall),
            colour        = input$colour_palette,
            quiet         = TRUE)
          if (!file.exists(tmp) || file.size(tmp) == 0)
            stop("Report file was not created. Check that officer/rmarkdown are installed.")
          file.copy(tmp, file, overwrite = TRUE)
        }, error = function(e) shiny::showNotification(paste("Report error:", e$message), type = "error", duration = 20))
      }
    )
  }
)
