#' Launch the robview Shiny app
#'
#' Opens the interactive robview web application in your default browser.
#' The app allows you to upload or enter risk-of-bias data, edit it inline,
#' generate publication-quality plots, and export figures or reports.
#'
#' @param launch.browser Logical. Open in the system browser? Default \code{TRUE}.
#'   Set to \code{FALSE} to open in the RStudio viewer pane.
#' @param port Integer. Port to run the app on. Default \code{NULL} (auto-assign).
#'
#' @return Invisibly launches the Shiny app. Does not return a value.
#' @export
#'
#' @examples
#' if (interactive()) {
#'   rob_app()
#' }
rob_app <- function(launch.browser = TRUE, port = NULL) {
  app_dir <- system.file("shiny", "robview", package = "robview")
  if (!nzchar(app_dir) || !dir.exists(app_dir)) {
    cli::cli_abort(c(
      "Could not find the robview Shiny app directory.",
      "i" = "Try reinstalling the package with {.code install.packages(\"robview\")}."
    ))
  }

  # Check required packages
  required <- c("shiny", "bslib", "DT", "shinycssloaders")
  missing  <- required[!vapply(required, requireNamespace, logical(1L), quietly = TRUE)]
  if (length(missing) > 0) {
    cli::cli_abort(c(
      "The following packages are required to run the app but are not installed:",
      "i" = paste(missing, collapse = ", "),
      "i" = "Install them with: {.code install.packages(c({paste(shQuote(missing), collapse = ', ')}))}."
    ))
  }

  shiny::runApp(
    appDir         = app_dir,
    launch.browser = launch.browser,
    port           = port
  )
}
