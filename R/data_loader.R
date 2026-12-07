# This file is sourced during package build (via data-raw/generate_data.R)
# to convert the inst/extdata CSV files into proper .rda objects in data/.
# Users do not call anything here directly.
#
# At runtime, data() loads the pre-built .rda files.
# The CSV files in inst/extdata serve as a transparent, diff-friendly source
# of truth and as a fallback for users who want to inspect raw data.

#' Load a robview example dataset from the bundled CSV files
#'
#' Convenience function that reads one of the CSV files shipped in
#' \code{inst/extdata} and returns it as a data frame. Useful when you want
#' to inspect or export the raw example data.
#'
#' @param name Character. Dataset name, e.g. \code{"data_rob2"}.
#'   Run the function with no argument to see available names.
#' @return A data frame, or (invisibly) a character vector of available
#'   names when called with no argument.
#' @export
#' @examples
#' rob_example_data()           # list available datasets
#' rob_example_data("data_rob2")
rob_example_data <- function(name = NULL) {
  ext_dir <- system.file("extdata", package = "robview")
  files   <- list.files(ext_dir, pattern = "\\.csv$", full.names = FALSE)
  names_  <- sub("\\.csv$", "", files)

  if (is.null(name)) {
    cli::cli_h2("Available example datasets in {.pkg robview}")
    cli::cli_ul(names_)
    return(invisible(names_))
  }

  if (!name %in% names_) {
    cli::cli_abort(c(
      "Dataset {.val {name}} not found.",
      "i" = "Run {.fn rob_example_data} with no argument to list available datasets."
    ))
  }

  path <- file.path(ext_dir, paste0(name, ".csv"))
  utils::read.csv(path, check.names = FALSE, stringsAsFactors = FALSE)
}
