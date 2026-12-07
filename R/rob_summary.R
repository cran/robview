#' Risk-of-bias summary bar chart
#'
#' Produces a weighted (or unweighted) stacked horizontal bar chart
#' summarising the proportion of studies at each judgement level, for each
#' domain of the specified assessment tool.
#'
#' @param data A data frame. The first column must be the study identifier.
#'   Domain columns follow, and an optional \code{Weight} column may appear
#'   as the last column. For NOS tools the domain columns must contain
#'   \emph{integer star counts}; for all other tools they must contain
#'   judgement labels (e.g. \code{"Low"}, \code{"High"}).
#' @param tool Character string identifying the assessment tool.
#'   Run \code{\link{rob_tools}()} for valid options.
#' @param overall Logical. If \code{TRUE}, an "Overall" bar is included.
#'   Default \code{FALSE}.
#' @param weighted Logical. If \code{TRUE} (default) the bar lengths reflect
#'   study weights from a \code{Weight} column; if \code{FALSE} each study
#'   counts equally.
#' @param colour Colour palette: \code{"cochrane"} (default),
#'   \code{"colourblind"}, or a character vector of hex codes (one per
#'   non-NI judgement level).
#' @param quiet Logical. Suppress informational messages. Default \code{FALSE}.
#'
#' @return A \code{ggplot} object. Add further \pkg{ggplot2} layers as needed.
#'
#' @references
#' McGuinness & Higgins (2021) \doi{10.1002/jrsm.1411}
#'
#' @export
#' @examples
#' rob_summary(data_rob2, tool = "ROB2")
#' rob_summary(data_rob2, tool = "ROB2", overall = TRUE, colour = "colourblind")
rob_summary <- function(data,
                        tool     = "ROB2",
                        overall  = FALSE,
                        weighted = TRUE,
                        colour   = "cochrane",
                        quiet    = FALSE) {

  # -- 1. Validate -------------------------------------------------------------
  data <- .validate_data(data, tool, overall = overall, weighted = weighted)

  # NOS score-based tools: convert stars -> qualitative band first
  tmpl <- .rv_tools[[tool]]
  if (isTRUE(tmpl$score_based)) {
    data <- .nos_to_qualitative(data, tool)
  }

  # -- 2. Identify columns -----------------------------------------------------
  study_col  <- names(data)[1L]
  dom_cols   <- .domain_cols(data, tool, overall = overall)

  if (length(dom_cols) == 0L) {
    cli::cli_abort("No domain columns found in {.arg data}.")
  }

  has_weight <- "Weight" %in% names(data)
  if (weighted && !has_weight) {
    if (!quiet) cli::cli_inform(c(
      "!" = "No {.field Weight} column found; using equal weights."
    ))
    weighted <- FALSE
  }

  # -- 3. Build long data frame -------------------------------------------------
  # Fix for issue #131: no hard column limit -- handles any number of domains
  n_studies <- nrow(data)
  wts <- if (weighted) as.numeric(data[["Weight"]]) else rep(1, n_studies)
  wts[is.na(wts) | wts <= 0] <- 1

  all_j <- unique(unlist(lapply(dom_cols, function(d) data[[d]])))
  all_j <- all_j[!is.na(all_j)]
  colours <- .resolve_colours(colour, all_j, tool = tool)

  # determine judgement order from tool template
  j_order <- tmpl$judgements
  # add any extra levels found in data (e.g. user custom)
  extra_j <- setdiff(all_j, j_order)
  j_order <- c(j_order, extra_j)
  j_order <- j_order[j_order %in% all_j]

  rows <- lapply(dom_cols, function(d) {
    tot <- sum(wts)
    tbl <- vapply(j_order, function(j) {
      idx <- data[[d]] == j & !is.na(data[[d]])
      if (!any(idx)) return(0)
      sum(wts[idx]) / tot * 100
    }, numeric(1L))
    data.frame(
      Domain = d,
      Judgement = j_order,
      Pct = tbl,
      stringsAsFactors = FALSE
    )
  })
  df_long <- do.call(rbind, rows)
  df_long <- df_long[df_long$Pct > 0, ]

  df_long$Domain    <- factor(df_long$Domain, levels = rev(dom_cols))
  df_long$Judgement <- factor(df_long$Judgement, levels = j_order)

  # -- 4. Build plot ------------------------------------------------------------
  fill_cols <- colours[levels(df_long$Judgement)]
  fill_cols <- fill_cols[!is.na(fill_cols)]

  p <- ggplot2::ggplot(
    df_long,
    ggplot2::aes(
      x    = .data$Pct,
      y    = .data$Domain,
      fill = .data$Judgement
    )
  ) +
    ggplot2::geom_col(
      position = ggplot2::position_stack(reverse = FALSE),
      width    = 0.7,
      colour   = "white",
      linewidth = 0.3
    ) +
    ggplot2::scale_fill_manual(
      values = fill_cols,
      drop   = FALSE,
      name   = "Judgement"
    ) +
    ggplot2::scale_x_continuous(
      labels = function(x) paste0(x, "%"),
      expand = ggplot2::expansion(mult = c(0, 0.02)),
      limits = c(0, 100)
    ) +
    ggplot2::labs(
      x = "Studies (%)",
      y = NULL,
      caption = .tool_caption(tool)
    ) +
    ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(
      legend.position  = "bottom",
      legend.title     = ggplot2::element_text(face = "bold"),
      panel.grid.major.y = ggplot2::element_blank(),
      panel.grid.minor   = ggplot2::element_blank(),
      axis.text.y      = ggplot2::element_text(size = 9),
      plot.caption     = ggplot2::element_text(colour = "grey50", size = 7),
      plot.margin      = ggplot2::margin(6, 12, 6, 6)
    ) +
    ggplot2::guides(
      fill = ggplot2::guide_legend(nrow = .legend_rows(j_order), byrow = TRUE,
                                   override.aes = list(size = 4))
    )

  if (!quiet) cli::cli_inform(c(
    "v" = "rob_summary: {tool} \u00b7 {n_studies} stud{?y/ies} \u00b7 \\
           {length(dom_cols)} domain{?s}."
  ))

  p
}

# -- NOS helper: convert star counts to qualitative bands ----------------------
#' @keywords internal
.nos_to_qualitative <- function(data, tool) {
  tmpl   <- .rv_tools[[tool]]
  doms   <- tmpl$domains
  bands  <- tmpl$bands
  maxsc  <- tmpl$max_scores

  study_col <- names(data)[1L]

  # Coerce domain cols to numeric
  for (d in doms) {
    if (d %in% names(data)) {
      data[[d]] <- suppressWarnings(as.integer(round(as.numeric(data[[d]]))))
      data[[d]] <- pmin(pmax(data[[d]], 0L), maxsc[[d]])
    }
  }

  # Compute total and map to band
  tot_col <- rowSums(
    data[, doms[doms %in% names(data)], drop = FALSE],
    na.rm = TRUE
  )

  qualify <- function(score) {
    for (band in names(bands)) {
      if (score %in% bands[[band]]) return(band)
    }
    "Poor"
  }

  data[["Overall"]] <- vapply(tot_col, qualify, character(1L))

  # Also replace numeric domain cols with banded labels for plotting
  for (d in doms) {
    if (!d %in% names(data)) next
    mx <- maxsc[[d]]
    data[[d]] <- vapply(data[[d]], function(s) {
      if (is.na(s)) return("No information")
      if (s >= mx)                     "Good"
      else if (s >= ceiling(mx * 0.5)) "Fair"
      else                             "Poor"
    }, character(1L))
  }
  data
}
