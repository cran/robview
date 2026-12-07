#' Interactive risk-of-bias summary bar chart
#'
#' Wraps \code{\link{rob_summary}} in \code{plotly::ggplotly()} to produce
#' an interactive version with hover tooltips and zoom. Requires the
#' \pkg{plotly} package.
#'
#' @param data A data frame of risk-of-bias assessments (see \code{\link{rob_summary}}).
#' @param tool Character. Assessment tool name (see \code{\link{rob_tools}}).
#' @param ... Additional arguments passed to \code{\link{rob_summary}}.
#'
#' @return A \code{plotly} object.
#' @export
#' @examples
#' if (requireNamespace("plotly", quietly = TRUE)) {
#'   rob_summary_interactive(data_rob2, tool = "ROB2", quiet = TRUE)
#' }
rob_summary_interactive <- function(data, tool = "ROB2", ...) {
  .check_plotly()
  p <- rob_summary(data = data, tool = tool, ...)
  plotly::ggplotly(p) |>
    plotly::layout(legend = list(orientation = "h", y = -0.2))
}

#' Interactive risk-of-bias traffic-light plot
#'
#' Wraps \code{\link{rob_traffic_light}} in \code{plotly::ggplotly()}.
#'
#' @param data A data frame of risk-of-bias assessments (see \code{\link{rob_traffic_light}}).
#' @param tool Character. Assessment tool name (see \code{\link{rob_tools}}).
#' @param ... Additional arguments passed to \code{\link{rob_traffic_light}}.
#'
#' @return A \code{plotly} object.
#' @export
#' @examples
#' if (requireNamespace("plotly", quietly = TRUE)) {
#'   rob_traffic_light_interactive(data_rob2, tool = "ROB2", quiet = TRUE)
#' }
rob_traffic_light_interactive <- function(data, tool = "ROB2", ...) {
  .check_plotly()
  p <- rob_traffic_light(data = data, tool = tool, ...)
  plotly::ggplotly(p) |>
    plotly::layout(legend = list(orientation = "h", y = -0.15))
}

#' Interactive paired forest + ROB plot
#'
#' Wraps \code{\link{rob_forest}} in \code{plotly::ggplotly()}.
#'
#' @param data A data frame with Study, Effect, CI_lower, CI_upper and domain columns (see \code{\link{rob_forest}}).
#' @param tool Character. Assessment tool name (see \code{\link{rob_tools}}).
#' @param ... Additional arguments passed to \code{\link{rob_forest}}.
#'
#' @return A \code{plotly} object.
#' @export
#' @examples
#' if (requireNamespace("plotly", quietly = TRUE)) {
#'   rob_forest_interactive(data_rob2_forest, tool = "ROB2", quiet = TRUE)
#' }
rob_forest_interactive <- function(data, tool = "ROB2", ...) {
  .check_plotly()
  # patchwork -> plotly: use subplot approach
  p <- rob_forest(data = data, tool = tool, ...)
  # patchwork objects cannot be passed directly to ggplotly.
  # Re-generate the two component plots individually and combine via subplot.
  rob_data <- data[, !names(data) %in% c("Effect", "CI_lower", "CI_upper")]
  p_rob <- rob_traffic_light(rob_data, tool = tool, quiet = TRUE)
  p_forest <- ggplot2::ggplot(
    data,
    ggplot2::aes(
      x = .data[["Effect"]],
      y = .data[["Study"]],
      xmin = .data[["CI_lower"]],
      xmax = .data[["CI_upper"]]
    )
  ) +
    ggplot2::geom_point() +
    ggplot2::geom_errorbar(orientation = "y", width = 0.2) +
    ggplot2::geom_vline(xintercept = 0, linetype = "dashed") +
    ggplot2::theme_bw()
  plotly::subplot(
    plotly::ggplotly(p_forest),
    plotly::ggplotly(p_rob),
    nrows = 1, shareY = TRUE, widths = c(0.55, 0.45)
  )
}

# -- Internal helper ------------------------------------------------------------
#' @keywords internal
.check_plotly <- function() {
  if (!requireNamespace("plotly", quietly = TRUE)) {
    cli::cli_abort(c(
      "Package {.pkg plotly} is required for interactive plots.",
      "i" = "Install it with {.code install.packages(\"plotly\")}."
    ))
  }
}
