#' Save a robview plot to file
#'
#' Saves any \pkg{ggplot2} or \pkg{patchwork} object produced by
#' \pkg{robview} to PNG, JPEG, TIFF, SVG, PDF, or EPS. For Word
#' (\code{.docx}) and PDF reports see \code{\link{rob_report}}.
#'
#' @param plot A \code{ggplot} or \code{patchwork} object.
#' @param filename Character. Output file path. The file extension determines
#'   the format: \code{.png}, \code{.jpg}/\code{.jpeg}, \code{.tiff},
#'   \code{.svg} (requires the \pkg{svglite} package), \code{.pdf}, or
#'   \code{.eps}.
#' @param width  Numeric. Width in inches. Default \code{9}.
#' @param height Numeric. Height in inches. Default \code{6}.
#' @param dpi    Integer. Resolution for raster formats. Default \code{300}.
#' @param bg     Character. Background colour. Default \code{"white"}.
#' @param ...    Additional arguments passed to \code{ggplot2::ggsave}.
#'
#' @return Invisibly returns \code{filename}.
#' @export
#' @examples
#' p <- rob_summary(data_rob2, tool = "ROB2", quiet = TRUE)
#' out_png <- tempfile(fileext = ".png")
#' rob_save(p, out_png, width = 6, height = 4, dpi = 72)
#' unlink(out_png)
rob_save <- function(plot,
                     filename,
                     width  = 9,
                     height = 6,
                     dpi    = 300L,
                     bg     = "white",
                     ...) {

  ext <- tolower(tools::file_ext(filename))
  allowed <- c("png", "jpg", "jpeg", "svg", "pdf", "eps", "tiff")
  if (!ext %in% allowed) {
    cli::cli_abort(c(
      "Unsupported file extension {.val .{ext}}.",
      "i" = "Use one of: {.val {allowed}}."
    ))
  }

  if (ext == "svg" && !requireNamespace("svglite", quietly = TRUE)) {
    cli::cli_abort(c(
      "Package {.pkg svglite} is required to save SVG files.",
      "i" = "Install it with {.code install.packages(\"svglite\")}."
    ))
  }

  ggplot2::ggsave(
    filename = filename,
    plot     = plot,
    width    = width,
    height   = height,
    dpi      = dpi,
    bg       = bg,
    ...
  )
  cli::cli_inform(c("v" = "Saved: {.file {filename}}"))
  invisible(filename)
}

#' Generate a Word or PDF risk-of-bias report
#'
#' Creates a formatted multi-section report containing a summary bar chart
#' and a traffic-light plot, plus a star plot for Newcastle-Ottawa Scale
#' tools. Word output requires the \pkg{officer} and \pkg{flextable}
#' packages; PDF output requires \pkg{rmarkdown} and a LaTeX installation.
#'
#' @param data        Data frame (see \code{\link{rob_summary}}).
#' @param tool        Assessment tool name.
#' @param output_file Character. Output path (required; there is no
#'   default). Extension determines format: \code{.docx} for Word,
#'   \code{.pdf} for PDF.
#' @param title       Character. Report title.
#' @param author      Character. Author name.
#' @param date        Character. Date string. Defaults to today.
#' @param overall     Logical. Include Overall domain. Default \code{FALSE}.
#' @param weighted    Logical. Use weighted summary chart. Default \code{TRUE}.
#' @param output_format Character. Override format detection: \code{"docx"} or
#'   \code{"pdf"}. If \code{NULL} (default) the format is inferred from the
#'   extension of \code{output_file}.
#' @param colour      Colour palette. Default \code{"cochrane"}.
#' @param quiet       Logical. Suppress messages. Default \code{FALSE}.
#'
#' @return Invisibly returns \code{output_file}.
#' @export
#' @examples
#' \donttest{
#' if (requireNamespace("officer", quietly = TRUE) &&
#'     requireNamespace("flextable", quietly = TRUE)) {
#'   out_docx <- tempfile(fileext = ".docx")
#'   rob_report(data_rob2, tool = "ROB2", output_file = out_docx,
#'              title = "RoB Assessment", author = "Me")
#'   unlink(out_docx)
#' }
#' }
rob_report <- function(data,
                       tool          = "ROB2",
                       output_file,
                       output_format = NULL,
                       title         = "Risk-of-Bias Assessment Report",
                       author        = "",
                       date          = format(Sys.Date(), "%d %B %Y"),
                       overall       = FALSE,
                       weighted      = TRUE,
                       colour        = "cochrane",
                       quiet         = FALSE) {

  # output_format overrides extension detection (needed for Shiny temp files)
  ext <- if (!is.null(output_format)) {
    tolower(output_format)
  } else {
    tolower(tools::file_ext(output_file))
  }
  if (!ext %in% c("docx", "pdf")) {
    cli::cli_abort(
      "{.arg output_file} must end in {.val .docx} or {.val .pdf}, or supply {.arg output_format}."
    )
  }

  # Check dependencies
  pkgs <- if (ext == "docx") c("officer", "flextable") else c("rmarkdown")
  for (pkg in pkgs) {
    if (!requireNamespace(pkg, quietly = TRUE)) {
      cli::cli_abort(c(
        "Package {.pkg {pkg}} is required for report export.",
        "i" = "Install with {.code install.packages(\"{pkg}\")}."
      ))
    }
  }

  if (!tool %in% names(.rv_tools)) {
    cli::cli_abort(c(
      "Unknown tool {.val {tool}}.",
      "i" = "Run {.fn rob_tools} to see available options."
    ))
  }
  tmpl <- .rv_tools[[tool]]

  # Generate plots
  p_sum <- rob_summary(data, tool = tool, overall = overall,
                       weighted = weighted, colour = colour, quiet = TRUE)
  p_tfl <- rob_traffic_light(data, tool = tool, overall = overall,
                              colour = colour, quiet = TRUE)

  # Temp PNG files
  tmp_sum <- tempfile(fileext = ".png")
  tmp_tfl <- tempfile(fileext = ".png")
  tmp_nos <- NULL
  on.exit({ unlink(c(tmp_sum, tmp_tfl, tmp_nos)) }, add = TRUE)

  n_studies <- nrow(data)
  tfl_h     <- max(4, n_studies * 0.35 + 2)

  ggplot2::ggsave(tmp_sum, p_sum, width = 9, height = 5, dpi = 300, bg = "white")
  ggplot2::ggsave(tmp_tfl, p_tfl, width = 9, height = tfl_h, dpi = 300, bg = "white")

  # Newcastle-Ottawa tools also get the star plot
  if (isTRUE(tmpl$score_based)) {
    p_nos   <- rob_nos_star(data, tool = tool, quiet = TRUE)
    tmp_nos <- tempfile(fileext = ".png")
    ggplot2::ggsave(tmp_nos, p_nos, width = 9, height = tfl_h, dpi = 300,
                    bg = "white")
  }

  if (ext == "docx") {
    .write_docx(
      output_file = output_file,
      title       = title,
      author      = author,
      date        = date,
      tool        = tool,
      tmpl        = tmpl,
      data        = data,
      tmp_sum     = tmp_sum,
      tmp_tfl     = tmp_tfl,
      tmp_nos     = tmp_nos,
      n_studies   = n_studies,
      quiet       = quiet
    )
  } else {
    .write_pdf(
      output_file = output_file,
      title       = title,
      author      = author,
      date        = date,
      tool        = tool,
      tmpl        = tmpl,
      tmp_sum     = tmp_sum,
      tmp_tfl     = tmp_tfl,
      tmp_nos     = tmp_nos,
      n_studies   = n_studies,
      quiet       = quiet
    )
  }

  if (!quiet) cli::cli_inform(c("v" = "Report saved: {.file {output_file}}"))
  invisible(output_file)
}

# -- Internal Word writer -------------------------------------------------------
#' @keywords internal
.write_docx <- function(output_file, title, author, date, tool, tmpl, data,
                        tmp_sum, tmp_tfl, tmp_nos = NULL, n_studies, quiet) {

  doc <- officer::read_docx()

  # Title
  doc <- officer::body_add_par(doc, title,  style = "heading 1")
  doc <- officer::body_add_par(doc, author, style = "Normal")
  doc <- officer::body_add_par(doc, date,   style = "Normal")
  doc <- officer::body_add_par(doc, "",     style = "Normal")

  # Tool information
  doc <- officer::body_add_par(doc, "Assessment Tool", style = "heading 2")
  tool_txt <- if (is.na(tmpl$citation)) tmpl$full_name else
    paste0(tmpl$full_name, ". ", tmpl$citation)
  doc <- officer::body_add_par(doc, tool_txt, style = "Normal")
  doc <- officer::body_add_par(doc,
    paste0("Number of studies: ", n_studies), style = "Normal")
  doc <- officer::body_add_par(doc, "", style = "Normal")

  # Summary chart
  doc <- officer::body_add_par(doc, "Summary Bar Chart", style = "heading 2")
  doc <- officer::body_add_img(doc, src = tmp_sum, width = 6, height = 3.5)
  doc <- officer::body_add_par(doc, "", style = "Normal")

  # Traffic light
  doc <- officer::body_add_par(doc, "Traffic-Light Plot", style = "heading 2")
  tfl_h_in <- max(3.5, n_studies * 0.28 + 1.5)
  doc <- officer::body_add_img(doc, src = tmp_tfl, width = 6, height = tfl_h_in)
  doc <- officer::body_add_par(doc, "", style = "Normal")

  # Newcastle-Ottawa star plot
  if (!is.null(tmp_nos)) {
    doc <- officer::body_add_par(doc, "Newcastle-Ottawa Star Plot",
                                 style = "heading 2")
    doc <- officer::body_add_img(doc, src = tmp_nos, width = 6,
                                 height = tfl_h_in)
    doc <- officer::body_add_par(doc, "", style = "Normal")
  }

  # Data table
  doc <- officer::body_add_par(doc, "Data Table", style = "heading 2")
  ft  <- flextable::flextable(data) |>
    flextable::autofit() |>
    flextable::theme_booktabs()
  doc <- flextable::body_add_flextable(doc, ft)

  print(doc, target = output_file)
}

# -- Internal PDF writer --------------------------------------------------------
#' @keywords internal
.write_pdf <- function(output_file, title, author, date, tool, tmpl,
                       tmp_sum, tmp_tfl, tmp_nos = NULL, n_studies, quiet) {

  # Forward slashes: backslashes in Windows paths are escapes in Markdown
  img <- function(x) normalizePath(x, winslash = "/", mustWork = FALSE)
  # Keep user text from breaking the double-quoted YAML header
  yaml_q <- function(x) gsub('"', '\\"', gsub("\\", "\\\\", x, fixed = TRUE),
                             fixed = TRUE)
  title  <- yaml_q(title)
  author <- yaml_q(author)
  date   <- yaml_q(date)

  # Build a minimal Rmd in a temp dir and render
  rmd_dir  <- tempfile()
  dir.create(rmd_dir)
  on.exit(unlink(rmd_dir, recursive = TRUE), add = TRUE)

  rmd_file <- file.path(rmd_dir, "report.Rmd")
  rmd_text <- paste0(
'---
title: "', title, '"
author: "', author, '"
date: "', date, '"
output:
  pdf_document:
    toc: false
---

## Assessment Tool

**', tmpl$full_name, '**

', if (!is.na(tmpl$citation)) paste0("*", tmpl$citation, "*\n") else "", '

Number of studies: ', n_studies, '

## Summary Bar Chart

![](', img(tmp_sum), '){width=100%}

## Traffic-Light Plot

![](', img(tmp_tfl), '){width=100%}
',
    if (!is.null(tmp_nos)) paste0(
      "\n## Newcastle-Ottawa Star Plot\n\n![](", img(tmp_nos),
      "){width=100%}\n"
    ) else ""
  )

  writeLines(rmd_text, rmd_file)
  rmarkdown::render(
    input       = rmd_file,
    output_file = basename(output_file),
    output_dir  = normalizePath(dirname(output_file), mustWork = FALSE),
    quiet       = quiet
  )
}
