#' Newcastle-Ottawa Scale star plot
#'
#' Produces a three-panel publication figure for NOS assessments:
#' \enumerate{
#'   \item \strong{Study panel} -- study labels with percentage score.
#'   \item \strong{Forest panel} -- score bar, optionally with
#'         user-supplied interval bars (see \code{add_ci}).
#'   \item \strong{Star grid panel} -- filled * stars (earned) and hollow *
#'         stars (unearned) per domain, coloured by domain maximum.
#' }
#'
#' @param data A data frame. The first column must be study identifiers.
#'   Domain columns must contain \strong{integer star counts}
#'   (not Low/Fair/Good labels). For \code{NOS-Cohort}: columns named
#'   \code{Selection}, \code{Comparability}, \code{Outcome};
#'   for \code{NOS-CaseControl}: \code{Selection}, \code{Comparability},
#'   \code{Exposure};
#'   for \code{NOS-CrossSectional}: \code{Sample}, \code{Comparability},
#'   \code{Outcome}.
#' @param tool One of \code{"NOS-Cohort"}, \code{"NOS-CaseControl"},
#'   \code{"NOS-CrossSectional"}.
#' @param show_empty Logical. Show hollow * for unearned stars. Default
#'   \code{TRUE}.
#' @param add_ci Logical. Draw interval bars on the score panel. Default
#'   \code{FALSE}. If \code{TRUE}, \code{data} must contain numeric columns
#'   \code{CI_lower} and \code{CI_upper} giving the interval on the
#'   normalised 0-1 scale (total score divided by the maximum score). No
#'   intervals are invented when these columns are absent; an error is
#'   raised instead.
#' @param star_colour Colour of filled stars. Default \code{"goldenrod"}.
#' @param empty_colour Colour of empty stars. Default \code{"#d0d0d0"}.
#' @param bar_colour  Colour of forest plot bars. Default \code{"steelblue"}.
#' @param quiet Logical. Suppress messages. Default \code{FALSE}.
#'
#' @return A \pkg{patchwork} object combining the three panels.
#'
#' @export
#' @examples
#' rob_nos_star(data_nos_cohort, tool = "NOS-Cohort")
#' rob_nos_star(data_nos_cohort, tool = "NOS-Cohort", show_empty = FALSE)
rob_nos_star <- function(data,
                         tool        = "NOS-Cohort",
                         show_empty  = TRUE,
                         add_ci      = FALSE,
                         star_colour = "goldenrod",
                         empty_colour = "#d0d0d0",
                         bar_colour  = "steelblue",
                         quiet       = FALSE) {

  nos_tools <- c("NOS-Cohort", "NOS-CaseControl", "NOS-CrossSectional")
  if (!tool %in% nos_tools) {
    cli::cli_abort(
      "{.arg tool} must be one of {.val {nos_tools}}."
    )
  }
  if (!is.data.frame(data) || nrow(data) == 0L) {
    cli::cli_abort("{.arg data} must be a non-empty data frame.")
  }

  tmpl      <- .rv_tools[[tool]]
  doms      <- tmpl$domains
  max_sc    <- tmpl$max_scores
  max_total <- tmpl$max_total
  study_col <- names(data)[1L]

  # -- Coerce domain columns to integer --------------------------------------
  for (d in doms) {
    if (!d %in% names(data)) {
      if (!quiet) cli::cli_warn(
        "Column {.field {d}} not found; treated as 0."
      )
      data[[d]] <- 0L
    } else {
      v <- suppressWarnings(as.integer(round(as.numeric(data[[d]]))))
      v[is.na(v)] <- 0L
      data[[d]] <- pmin(pmax(v, 0L), max_sc[[d]])
    }
  }

  # -- Compute scores ---------------------------------------------------------
  data$TotalScore <- rowSums(data[, doms, drop = FALSE], na.rm = TRUE)
  data$NormScore  <- data$TotalScore / max_total
  data$PctScore   <- round(data$NormScore * 100L)
  data$Label      <- paste0(data[[study_col]], " (", data$PctScore, "%)")

  # Sort ascending
  data <- data[order(data$NormScore), ]
  data$Label <- factor(data$Label, levels = data$Label)

  # -- Optional CI (user-supplied only) -------------------------------------
  has_ci_cols <- all(c("CI_lower", "CI_upper") %in% names(data))
  if (add_ci) {
    if (!has_ci_cols) {
      cli::cli_abort(c(
        "{.code add_ci = TRUE} requires columns {.field CI_lower} and {.field CI_upper}.",
        "i" = "Supply intervals on the normalised 0-1 scale (score / {max_total})."
      ))
    }
    if (!is.numeric(data$CI_lower) || !is.numeric(data$CI_upper)) {
      cli::cli_abort("{.field CI_lower} and {.field CI_upper} must be numeric.")
    }
  }

  # -- Long format for star grid ----------------------------------------------
  nos_long <- tidyr::pivot_longer(
    data[, c("Label", doms), drop = FALSE],
    cols      = dplyr::all_of(doms),
    names_to  = "Domain",
    values_to = "Score"
  )
  nos_long$Domain <- factor(nos_long$Domain, levels = doms)
  nos_long$Label  <- factor(nos_long$Label,  levels = levels(data$Label))

  # Expand to one row per star position (filled + empty)
  nos_long$Score   <- as.integer(nos_long$Score)
  nos_long$MaxStar <- as.integer(max_sc[as.character(nos_long$Domain)])

  # Build per-star data frame: one row per star slot per study+domain
  star_rows <- do.call(rbind, lapply(seq_len(nrow(nos_long)), function(i) {
    row     <- nos_long[i, ]
    n_fill  <- max(row$Score,   0L)
    n_empty <- if (show_empty) max(row$MaxStar - row$Score, 0L) else 0L
    n_total <- n_fill + n_empty
    if (n_total == 0L) return(NULL)
    data.frame(
      Domain  = row$Domain,
      Label   = row$Label,
      StarPos = seq_len(n_total),
      Filled  = c(rep(TRUE, n_fill), rep(FALSE, n_empty)),
      stringsAsFactors = FALSE
    )
  }))
  star_rows$Domain <- factor(star_rows$Domain, levels = doms)
  star_rows$Label  <- factor(star_rows$Label,  levels = levels(data$Label))

  # -- Panel 1: study labels --------------------------------------------------
  p_label <- ggplot2::ggplot(data,
    ggplot2::aes(y = .data$Label, x = 1)) +
    ggplot2::geom_text(
      ggplot2::aes(label = .data$Label),
      hjust  = 0,
      size   = 3.2,
      colour = "#222222"
    ) +
    ggplot2::scale_x_continuous(limits = c(1, 1.01)) +
    ggplot2::theme_void() +
    ggplot2::theme(plot.margin = ggplot2::margin(8, 4, 8, 8))

  # -- Panel 2: forest / score bar -------------------------------------------
  max_bar <- max_total
  p_forest <- ggplot2::ggplot(data, ggplot2::aes(y = .data$Label))

  if (add_ci && has_ci_cols) {
    p_forest <- p_forest +
      ggplot2::geom_errorbar(
        ggplot2::aes(xmin = .data$CI_lower * max_bar,
                     xmax = .data$CI_upper * max_bar),
        orientation = "y",
        width   = 0.25,
        colour  = "grey50"
      )
  }

  p_forest <- p_forest +
    ggplot2::geom_col(
      ggplot2::aes(x = .data$NormScore * max_bar),
      fill   = bar_colour,
      alpha  = 0.85,
      width  = 0.55
    ) +
    ggplot2::geom_vline(
      xintercept = max_bar,
      linetype   = "dashed",
      colour     = "forestgreen",
      linewidth  = 0.7
    ) +
    ggplot2::scale_x_continuous(
      limits = c(0, max_bar * 1.12),
      breaks = seq(0, max_bar, by = 3L),
      labels = function(x) as.character(as.integer(x))
    ) +
    ggplot2::labs(x = paste0("Score (max ", max_bar, ")"), y = NULL) +
    ggplot2::theme_minimal(base_size = 10) +
    ggplot2::theme(
      axis.text.y  = ggplot2::element_blank(),
      axis.title.x = ggplot2::element_text(size = 9),
      axis.text.x  = ggplot2::element_text(size = 8),
      plot.margin  = ggplot2::margin(8, 4, 8, 4)
    )

  # -- Panel 3: star grid (geom_point, device-independent) --------------------
  max_per_domain <- max(unlist(max_sc))
  # Use levels() to get character domain names from factor safely
  star_rows$MaxStar  <- as.integer(max_sc[levels(star_rows$Domain)[as.integer(star_rows$Domain)]])
  star_rows$x_jitter <- (star_rows$StarPos - (star_rows$MaxStar + 1L) / 2L) *
    (0.7 / max(max_per_domain, 1L))

  p_stars <- ggplot2::ggplot(star_rows,
    ggplot2::aes(
      x      = as.numeric(.data$Domain) + .data$x_jitter,
      y      = .data$Label,
      colour = .data$Filled,
      shape  = .data$Filled
    )) +
    ggplot2::geom_point(size = 3.5, stroke = 1.2) +
    ggplot2::scale_colour_manual(
      values = c(`TRUE` = star_colour, `FALSE` = empty_colour),
      guide  = "none"
    ) +
    ggplot2::scale_shape_manual(
      values = c(`TRUE` = 8L, `FALSE` = 1L),
      guide  = "none"
    ) +
    ggplot2::scale_x_continuous(
      breaks = seq_along(doms),
      labels = doms,
      limits = c(0.4, length(doms) + 0.6)
    ) +
    ggplot2::theme_minimal(base_size = 10) +
    ggplot2::labs(x = NULL, y = NULL) +
    ggplot2::theme(
      axis.text.y  = ggplot2::element_blank(),
      axis.text.x  = ggplot2::element_text(size = 9, face = "bold",
                                            colour = "#333333"),
      panel.grid   = ggplot2::element_blank(),
      plot.margin  = ggplot2::margin(8, 8, 8, 4)
    )

  # -- Combine with patchwork -------------------------------------------------
  # -- Combine with patchwork ---------------------------------------------------------
  combined <- patchwork::wrap_plots(p_label, p_forest, p_stars,
                                    ncol = 3, widths = c(1.8, 1.4, 3)) +
    patchwork::plot_annotation(
      title    = paste0(tmpl$full_name),
      subtitle = paste0(
        nrow(data), " stud", if (nrow(data) == 1) "y" else "ies",
        " \u00b7 max score = ", max_total, " stars"
      ),
      caption  = tmpl$citation,
      theme    = ggplot2::theme(
        plot.title    = ggplot2::element_text(size = 12, face = "bold"),
        plot.subtitle = ggplot2::element_text(size = 9, colour = "grey40"),
        plot.caption  = ggplot2::element_text(size = 7, colour = "grey50")
      )
    )

  if (!quiet) cli::cli_inform(c(
    "v" = "rob_nos_star: {tool} \u00b7 {nrow(data)} stud{?y/ies} \u00b7 \\
           mean score {round(mean(data$NormScore)*100, 1)}%."
  ))
  combined
}
