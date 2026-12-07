app_dir <- function() system.file("shiny", "robview", package = "robview")

skip_if_no_app_deps <- function() {
  skip_on_cran()
  for (pkg in c("shiny", "bslib", "DT", "shinycssloaders")) {
    skip_if_not_installed(pkg)
  }
  skip_if(!nzchar(app_dir()), "app directory not installed")
}

base_inputs <- function(session, tool = "ROB2", plot_type = "traffic") {
  session$setInputs(
    plot_type = plot_type, colour_palette = "cochrane",
    show_overall = TRUE, show_labels = FALSE,
    null_value = 0, log_scale = FALSE, x_lab = "Effect"
  )
  session$setInputs(tool = tool)
}

test_that("app: every tool's example (or template) loads and plots", {
  skip_if_no_app_deps()
  tools <- rob_tools()
  shiny::testServer(app_dir(), {
    base_inputs(session)
    click <- 0
    for (tl in tools) {
      nos <- grepl("^NOS-", tl)
      session$setInputs(tool = tl)
      click <- click + 1
      session$setInputs(load_example = click)
      expect_true(is.data.frame(rv$data) && nrow(rv$data) > 0, label = tl)
      for (pt in c("traffic", "summary", if (nos) "nos_star")) {
        session$setInputs(plot_type = pt)
        p <- rob_plot_obj()
        expect_null(rv$plot_err, label = paste(tl, pt, "error"))
        expect_false(is.null(p), label = paste(tl, pt, "plot"))
      }
    }
  })
})

test_that("app: adding a row and editing cells keeps numeric columns numeric", {
  skip_if_no_app_deps()
  shiny::testServer(app_dir(), {
    base_inputs(session)
    session$setInputs(load_example = 1)
    n <- nrow(rv$data)
    session$setInputs(add_study = 1)
    expect_equal(nrow(rv$data), n + 1)
    expect_true(is.numeric(rv$data$Weight))
    expect_equal(rv$data$D1[n + 1], "Low")

    w <- which(names(rv$data) == "Weight") - 1  # DT columns are 0-based
    session$setInputs(data_table_cell_edit = list(row = 1, col = w, value = "abc"))
    expect_true(is.numeric(rv$data$Weight))
    session$setInputs(data_table_cell_edit = list(row = 1, col = w, value = "25"))
    expect_equal(rv$data$Weight[1], 25)
    session$setInputs(data_table_cell_edit = list(row = 1, col = 1, value = "High"))
    expect_equal(rv$data[1, 2], "High")

    session$setInputs(plot_type = "summary")
    expect_false(is.null(rob_plot_obj()))
    expect_null(rv$plot_err)
  })
})

test_that("app: forest example loads and draws", {
  skip_if_no_app_deps()
  shiny::testServer(app_dir(), {
    base_inputs(session, tool = "ROB2")
    session$setInputs(load_forest_example = 1)
    expect_true(all(c("Effect", "CI_lower", "CI_upper") %in% names(rv$data)))
    session$setInputs(plot_type = "forest")
    p <- rob_plot_obj()
    expect_null(rv$plot_err)
    expect_s3_class(p, "patchwork")
  })
})

test_that("app: deleting the selected row works", {
  skip_if_no_app_deps()
  shiny::testServer(app_dir(), {
    base_inputs(session)
    session$setInputs(load_example = 1)
    n <- nrow(rv$data)
    session$setInputs(data_table_rows_selected = 2)
    session$setInputs(delete_study = 1)
    expect_equal(nrow(rv$data), n - 1)
  })
})
