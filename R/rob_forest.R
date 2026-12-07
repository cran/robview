#' Paired forest plot with risk-of-bias symbols
#'
#' Produces a side-by-side figure combining a standard meta-analysis forest
#' plot (effect estimates with confidence intervals) and a traffic-light
#' risk-of-bias column. This directly addresses the long-standing feature
#' request in the original \pkg{robvis} package.
#'
#' @param data A data frame with the following columns:
#'   \describe{
#'     \item{Study}{Study identifier (character).}
#'     \item{Effect}{Point estimate (numeric).}
#'     \item{CI_lower}{Lower bound of the confidence interval (numeric).}
#'     \item{CI_upper}{Upper bound of the confidence interval (numeric).}
#'     \item{Weight}{Optional. Relative weight (numeric). Used to scale the
#'       forest plot diamond if provided.}
#'     \item{...}{One or more ROB domain columns (character judgement labels).}
#'   }
#' @param tool Character. Assessment tool name (see \code{\link{rob_tools}}).
#' @param overall Logical. Include Overall ROB column. Default \code{FALSE}.
#' @param colour Colour palette for ROB symbols. Default \code{"cochrane"}.
#' @param effect_label Character. x-axis label for the effect panel.
#'   Default \code{"Effect Estimate (95\% CI)"}.
#' @param null_value Numeric. Value of the null effect (vertical reference
#'   line). Default \code{0} (for MD/SMD). Use \code{1} for OR/RR.
#' @param log_scale Logical. Plot x-axis on log scale (for OR/RR/HR).
#'   Default \code{FALSE}.
#' @param rob_cols Integer. Number of ROB domain columns to show on the right.
#'   \code{NULL} (default) shows all.
#' @param psize Numeric. ROB symbol size. Default \code{8}.
#' @param quiet Logical. Suppress messages. Default \code{FALSE}.
#'
#' @return A \pkg{patchwork} object.
#'
#' @export
#' @examples
#' rob_forest(data_rob2_forest, tool = "ROB2", null_value = 0)
rob_forest <- function(data,
                       tool          = "ROB2",
                       overall       = FALSE,
                       colour        = "cochrane",
                       effect_label  = "Effect Estimate (95% CI)",
                       null_value    = 0,
                       log_scale     = FALSE,
                       rob_cols      = NULL,
                       psize         = 8,
                       quiet         = FALSE) {

  req_cols <- c("Study", "Effect", "CI_lower", "CI_upper")
  miss     <- setdiff(req_cols, names(data))
  if (length(miss)) cli::cli_abort("Missing required columns: {.field {miss}}.")

  forest_cols <- c("Effect", "CI_lower", "CI_upper")
  rob_input   <- data[, !names(data) %in% forest_cols, drop = FALSE]
  rob_data    <- .validate_data(rob_input, tool, overall = overall)
  tmpl        <- .rv_tools[[tool]]
  if (isTRUE(tmpl$score_based)) rob_data <- .nos_to_qualitative(rob_data, tool)

  dom_cols <- .domain_cols(rob_data, tool, overall = overall)
  if (!is.null(rob_cols)) dom_cols <- dom_cols[seq_len(min(rob_cols, length(dom_cols)))]

  n_studies    <- nrow(data)
  study_levels <- rev(data$Study)
  data$Study   <- factor(data$Study, levels = study_levels)
  rob_data$Study <- factor(rob_data[[names(rob_data)[1L]]], levels = study_levels)

  has_weight <- "Weight" %in% names(data)
  pt_size    <- if (has_weight) {
    w <- data$Weight
    pmax(w / max(w, na.rm = TRUE) * 5 + 1, 0.5)
  } else rep(3, n_studies)

  xscale <- if (log_scale) ggplot2::scale_x_log10() else ggplot2::scale_x_continuous()

  p_forest <- ggplot2::ggplot(data,
    ggplot2::aes(y = .data$Study, x = .data$Effect)) +
    ggplot2::geom_vline(xintercept = null_value, linetype = "dashed",
      colour = "grey40", linewidth = 0.5) +
    ggplot2::geom_errorbar(
      ggplot2::aes(xmin = .data$CI_lower, xmax = .data$CI_upper),
      orientation = "y", width = 0.25, colour = "black", linewidth = 0.5) +
    ggplot2::geom_point(size = pt_size, shape = 18, colour = "black") +
    xscale +
    ggplot2::labs(x = effect_label, y = NULL) +
    ggplot2::theme_minimal(base_size = 10) +
    ggplot2::theme(
      axis.text.y      = ggplot2::element_text(size = 9),
      axis.text.x      = ggplot2::element_text(size = 8),
      panel.grid.minor = ggplot2::element_blank(),
      plot.margin      = ggplot2::margin(6, 4, 6, 6))

  rob_subset <- rob_data[, c(names(rob_data)[1L], dom_cols), drop = FALSE]
  names(rob_subset)[1L] <- "Study"
  rob_subset$Study <- factor(rob_subset$Study, levels = study_levels)

  df_long <- tidyr::pivot_longer(rob_subset,
    cols = dplyr::all_of(dom_cols), names_to = "Domain", values_to = "Judgement")
  df_long$Judgement[is.na(df_long$Judgement)] <- "No information"
  df_long$Judgement <- .standardise_judgement(df_long$Judgement)

  all_j   <- unique(df_long$Judgement)
  j_order <- c(tmpl$judgements, setdiff(all_j, tmpl$judgements))
  j_order <- j_order[j_order %in% all_j]
  df_long$Judgement <- factor(df_long$Judgement, levels = j_order)
  df_long$Domain    <- factor(df_long$Domain,    levels = dom_cols)

  colours   <- .resolve_colours(colour, all_j, tool = tool)
  fill_cols <- colours[j_order]
  fill_cols[is.na(fill_cols)] <- "#A8A8A8"
  names(fill_cols) <- j_order

  p_rob <- ggplot2::ggplot(df_long,
    ggplot2::aes(x = .data$Domain, y = .data$Study,
                 fill = .data$Judgement, colour = .data$Judgement)) +
    ggplot2::geom_point(shape = 21, size = psize, stroke = 0.4) +
    ggplot2::scale_fill_manual(values = fill_cols, drop = FALSE, name = "Judgement") +
    ggplot2::scale_colour_manual(values = fill_cols, drop = FALSE, guide = "none") +
    ggplot2::scale_x_discrete(position = "top", labels = .wrap_labels) +
    ggplot2::labs(x = NULL, y = NULL) +
    ggplot2::theme_minimal(base_size = 10) +
    ggplot2::theme(
      axis.text.y     = ggplot2::element_blank(),
      axis.text.x.top = ggplot2::element_text(angle = 45, hjust = 0, vjust = 0,
                                              size = 8, face = "bold"),
      panel.grid      = ggplot2::element_line(colour = "grey92"),
      legend.position = "bottom",
      plot.margin     = ggplot2::margin(6, .label_overhang(dom_cols, 8), 6, 4)) +
    ggplot2::guides(fill = ggplot2::guide_legend(
      nrow = .legend_rows(j_order), byrow = TRUE, override.aes = list(size = 4, stroke = 0.3)))

  rob_width <- 0.18 * length(dom_cols)
  combined  <- patchwork::wrap_plots(p_forest, p_rob, ncol = 2,
                 widths = c(1, rob_width)) +
    patchwork::plot_annotation(
      caption = .tool_caption(tool),
      theme   = ggplot2::theme(
        plot.caption = ggplot2::element_text(size = 7, colour = "grey50"))) &
    ggplot2::theme(legend.position = "bottom")

  if (!quiet) cli::cli_inform(c("v" = "rob_forest: {tool} \u00b7 {n_studies} stud{?y/ies} \u00b7 {length(dom_cols)} ROB domain{?s}."))
  combined
}
