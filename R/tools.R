#' @keywords internal
"_PACKAGE"

# Suppress R CMD check NOTE for rlang .data pronoun used in aes()
utils::globalVariables(".data")

# -- Colour palettes -----------------------------------------------------------
# Every level that can appear together in one tool has its own colour.
# "Some concerns"/"Moderate" (second level) and "Critical"/"Very high" (top
# level) are synonyms across tools and deliberately share a colour.

#' @keywords internal
.rv_colours <- list(
  cochrane = c(
    "Low"            = "#02A696",
    "Some concerns"  = "#E2DF07",
    "Moderate"       = "#E2DF07",
    "Serious"        = "#E07B39",
    "High"           = "#D61C27",
    "Critical"       = "#820000",
    "Very high"      = "#820000",   # ROBINS-E top level
    "Unclear"        = "#8B5CF6",
    "No information" = "#A8A8A8",
    "NI"             = "#A8A8A8",
    "Very low"       = "#D61C27",
    # NOS qualitative
    "Poor"           = "#D61C27",
    "Fair"           = "#E2DF07",
    "Good"           = "#02A696"
  ),
  # Okabe-Ito based: blue (good) to vermillion/brown (bad), no red-green pair
  colourblind = c(
    "Low"            = "#0072B2",
    "Some concerns"  = "#F0E442",
    "Moderate"       = "#F0E442",
    "Serious"        = "#E69F00",
    "High"           = "#D55E00",
    "Critical"       = "#662506",
    "Very high"      = "#662506",
    "Unclear"        = "#CC79A7",
    "No information" = "#B8B8B8",
    "NI"             = "#B8B8B8",
    "Very low"       = "#D55E00",
    "Poor"           = "#D55E00",
    "Fair"           = "#F0E442",
    "Good"           = "#0072B2"
  )
)

# GRADE uses two scales. Overall certainty runs High > Moderate > Low >
# Very low, where "High" is the BEST level, so the risk-of-bias colours
# must be reversed. Each domain is rated by how serious the concern is
# (Not serious / Serious / Very serious); these get lighter tints so the
# two scales stay distinguishable in one legend.
#' @keywords internal
.rv_colours_grade <- list(
  cochrane = c(
    "High" = "#02A696", "Moderate" = "#E2DF07",
    "Low"  = "#E07B39", "Very low" = "#D61C27",
    "Not serious" = "#9ADBD3", "Serious" = "#F5C9A8",
    "Very serious" = "#EE9CA1"
  ),
  colourblind = c(
    "High" = "#0072B2", "Moderate" = "#F0E442",
    "Low"  = "#E69F00", "Very low" = "#D55E00",
    "Not serious" = "#99C7E0", "Serious" = "#F7D58F",
    "Very serious" = "#E8A77A"
  )
)

# -- Tool registry --------------------------------------------------------------

#' @keywords internal
.rv_tools <- list(

  ROB2 = list(
    full_name   = "RoB 2: Revised tool for assessing risk of bias in randomised trials",
    citation    = "Sterne et al. (2019) <doi:10.1136/bmj.l4898>",
    domains     = c(
      "D1: Randomisation process",
      "D2: Deviations from intended interventions",
      "D3: Missing outcome data",
      "D4: Measurement of the outcome",
      "D5: Selection of the reported result",
      "Overall"
    ),
    judgements  = c("Low", "Some concerns", "High", "No information"),
    has_overall = TRUE,
    score_based = FALSE
  ),

  `ROB2-Cluster` = list(
    full_name   = "RoB 2 for cluster-randomised trials",
    citation    = "Eldridge et al. (2016)",
    domains     = c(
      "D1: Randomisation process",
      "D2: Identification and recruitment of participants",
      "D3: Deviations from intended interventions",
      "D4: Missing outcome data",
      "D5: Measurement of the outcome",
      "D6: Selection of the reported result",
      "Overall"
    ),
    judgements  = c("Low", "Some concerns", "High", "No information"),
    has_overall = TRUE,
    score_based = FALSE
  ),

  # ROBINS-I Version 2 (November 2024) domain order (issue #156). V2 moved
  # "Classification of interventions" up to D2 and "Selection of
  # participants" down to D3 (they were D3 and D2 in the 2016 tool).
  # A draft revision posted on 20 November 2025 drops the "Deviations"
  # domain; it is not adopted here while it remains a draft.
  `ROBINS-I` = list(
    full_name   = "ROBINS-I: Risk Of Bias In Non-randomised Studies of Interventions",
    citation    = "Sterne et al. (2016) <doi:10.1136/bmj.i4919>; Version 2 domain order (Nov 2024)",
    domains     = c(
      "D1: Confounding",
      "D2: Classification of interventions",
      "D3: Selection of participants",
      "D4: Deviations from intended interventions",
      "D5: Missing data",
      "D6: Measurement of outcomes",
      "D7: Selection of reported results",
      "Overall"
    ),
    # ROBINS-I has no "High" level: Low < Moderate < Serious < Critical
    judgements  = c("Low", "Moderate", "Serious", "Critical", "No information"),
    has_overall = TRUE,
    score_based = FALSE
  ),

  # ROBINS-E (version 24 March 2024): domains and judgement scale from
  # Table 1 and the text of Higgins et al. (2024), Environment International.
  # Note the scale differs from ROBINS-I: Low / Some concerns / High / Very high.
  `ROBINS-E` = list(
    full_name   = "ROBINS-E: Risk Of Bias In Non-randomized Studies - of Exposures",
    citation    = "Higgins et al. (2024) <doi:10.1016/j.envint.2024.108602>",
    domains     = c(
      "D1: Confounding",
      "D2: Measurement of the exposure",
      "D3: Selection of participants",
      "D4: Post-exposure interventions",
      "D5: Missing data",
      "D6: Measurement of the outcome",
      "D7: Selection of the reported result",
      "Overall"
    ),
    judgements  = c("Low", "Some concerns", "High", "Very high", "No information"),
    has_overall = TRUE,
    score_based = FALSE
  ),

  # QUADAS-2: risk of bias domains only (D1-D4) -- applicability handled separately
  `QUADAS-2` = list(
    full_name   = "QUADAS-2: Quality Assessment of Diagnostic Accuracy Studies",
    citation    = "Whiting et al. (2011) <doi:10.7326/0003-4819-155-8-201110180-00009>",
    domains     = c(
      "D1: Patient selection",
      "D2: Index test",
      "D3: Reference standard",
      "D4: Flow and timing",
      "Overall"
    ),
    judgements  = c("Low", "Unclear", "High", "No information"),
    has_overall = TRUE,
    score_based = FALSE,
    # applicability domains -- separate section, visualised as second plot if present
    applicability_domains = c(
      "A1: Patient selection",
      "A2: Index test",
      "A3: Reference standard"
    )
  ),

  # QUADAS-C: extension of QUADAS-2 for comparative accuracy studies. It
  # retains the same four domains as QUADAS-2 (Yang et al. 2021); there is
  # no separate "comparative" domain.
  `QUADAS-C` = list(
    full_name   = "QUADAS-C: Quality Assessment of Diagnostic Accuracy Studies - Comparative",
    citation    = "Yang et al. (2021) <doi:10.7326/M21-2234>",
    domains     = c(
      "D1: Patient selection",
      "D2: Index test(s)",
      "D3: Reference standard",
      "D4: Flow and timing",
      "Overall"
    ),
    judgements  = c("Low", "Unclear", "High", "No information"),
    has_overall = TRUE,
    score_based = FALSE
  ),

  QUIPS = list(
    full_name   = "QUIPS: Quality In Prognosis Studies",
    citation    = "Hayden et al. (2013) <doi:10.7326/0003-4819-158-4-201302190-00009>",
    domains     = c(
      "D1: Study participation",
      "D2: Study attrition",
      "D3: Prognostic factor measurement",
      "D4: Outcome measurement",
      "D5: Study confounding",
      "D6: Statistical analysis and reporting",
      "Overall"
    ),
    judgements  = c("Low", "Moderate", "High", "No information"),
    has_overall = TRUE,
    score_based = FALSE
  ),

  ROBIS = list(
    full_name   = "ROBIS: Risk Of Bias In Systematic reviews",
    citation    = "Whiting et al. (2016) <doi:10.1016/j.jclinepi.2015.06.005>",
    domains     = c(
      "D1: Study eligibility criteria",
      "D2: Identification and selection of studies",
      "D3: Data collection and study appraisal",
      "D4: Synthesis and findings",
      "Overall"
    ),
    judgements  = c("Low", "Unclear", "High", "No information"),
    has_overall = TRUE,
    score_based = FALSE
  ),

  PROBAST = list(
    full_name   = "PROBAST: Prediction model Risk Of Bias ASsessment Tool",
    citation    = "Wolff et al. (2019) <doi:10.7326/M18-1376>",
    domains     = c(
      "D1: Participants",
      "D2: Predictors",
      "D3: Outcome",
      "D4: Analysis",
      "Overall"
    ),
    judgements  = c("Low", "Unclear", "High", "No information"),
    has_overall = TRUE,
    score_based = FALSE
  ),

  # NOS tools: score-based, 3 domains, max 9 stars each
  `NOS-Cohort` = list(
    full_name   = "Newcastle-Ottawa Scale for cohort studies",
    citation    = "Wells et al. (2000)",
    domains     = c("Selection", "Comparability", "Outcome"),
    max_scores  = c(Selection = 4L, Comparability = 2L, Outcome = 3L),
    max_total   = 9L,
    judgements  = c("Good", "Fair", "Poor"),     # used for overall banding
    has_overall = TRUE,
    score_based = TRUE,
    # score -> qualitative band
    bands       = list(Good = 7:9, Fair = 5:6, Poor = 0:4)
  ),

  `NOS-CaseControl` = list(
    full_name   = "Newcastle-Ottawa Scale for case-control studies",
    citation    = "Wells et al. (2000)",
    domains     = c("Selection", "Comparability", "Exposure"),
    max_scores  = c(Selection = 4L, Comparability = 2L, Exposure = 3L),
    max_total   = 9L,
    judgements  = c("Good", "Fair", "Poor"),
    has_overall = TRUE,
    score_based = TRUE,
    bands       = list(Good = 7:9, Fair = 5:6, Poor = 0:4)
  ),

  `NOS-CrossSectional` = list(
    full_name   = "Newcastle-Ottawa Scale adapted for cross-sectional studies",
    citation    = "Herzog et al. (2013)",
    domains     = c("Sample", "Comparability", "Outcome"),
    max_scores  = c(Sample = 5L, Comparability = 2L, Outcome = 2L),
    max_total   = 9L,
    judgements  = c("Good", "Fair", "Poor"),
    has_overall = TRUE,
    score_based = TRUE,
    bands       = list(Good = 7:9, Fair = 5:6, Poor = 0:4)
  ),

  # GRADE: certainty of evidence (new)
  GRADE = list(
    full_name   = "GRADE: Grading of Recommendations, Assessment, Development and Evaluation",
    citation    = "Guyatt et al. (2008) <doi:10.1136/bmj.39489.470347.AD>",
    domains     = c(
      "Risk of bias",
      "Inconsistency",
      "Indirectness",
      "Imprecision",
      "Publication bias",
      "Overall"
    ),
    # overall certainty levels, then domain-level concern ratings
    judgements  = c("High", "Moderate", "Low", "Very low",
                    "Not serious", "Serious", "Very serious"),
    has_overall = TRUE,
    score_based = FALSE
  ),

  Generic = list(
    full_name   = "Generic template (user-defined domains)",
    citation    = NA_character_,
    domains     = NULL,   # taken from column names at runtime
    judgements  = c("Low", "Some concerns", "Moderate", "Serious",
                    "High", "Very high", "Critical", "Unclear",
                    "No information"),
    has_overall = TRUE,
    score_based = FALSE
  )
)

# -- Public helpers -------------------------------------------------------------

#' List all supported risk-of-bias assessment tools
#'
#' Returns a character vector of tool names recognised by \pkg{robview}.
#' Pass any of these strings as the \code{tool} argument to
#' \code{\link{rob_summary}}, \code{\link{rob_traffic_light}},
#' \code{\link{rob_forest}}, or \code{\link{rob_nos_star}}.
#'
#' @return A named character vector of tool identifiers (invisibly), with
#'   a formatted message printed to the console.
#' @export
#' @examples
#' rob_tools()
rob_tools <- function() {
  nms  <- names(.rv_tools)
  cats <- vapply(nms, function(n) .rv_tools[[n]]$full_name, character(1L))
  cli::cli_h2("Supported tools in {.pkg robview}")
  cli::cli_ul()
  for (i in seq_along(nms)) {
    cli::cli_li("{.strong {nms[i]}}: {cats[i]}")
  }
  cli::cli_end()
  invisible(nms)
}

# -- Internal helpers -----------------------------------------------------------

#' Resolve colour palette to a named vector
#' @param colour "cochrane", "colourblind", or user hex vector
#' @param judgements character vector of unique judgement levels in data
#' @param tool optional tool name; \code{"GRADE"} uses certainty colours
#'   (High = best) instead of risk-of-bias colours (High = worst)
#' @return named character vector of colours
#' @keywords internal
.resolve_colours <- function(colour, judgements, tool = NULL) {
  all_j  <- unique(judgements)
  ni_j   <- all_j[all_j %in% c("No information", "NI")]
  core_j <- all_j[!all_j %in% c("No information", "NI")]

  if (is.character(colour) && length(colour) == 1L &&
      colour %in% names(.rv_colours)) {
    pal     <- .rv_colours[[colour]]
    if (identical(tool, "GRADE")) {
      grade <- .rv_colours_grade[[colour]]
      pal   <- c(grade, pal[!names(pal) %in% names(grade)])
    }
    matched <- pal[names(pal) %in% all_j]
    # ensure NI always gets grey even if not in palette list
    if (length(ni_j)) {
      matched <- c(matched,
                   stats::setNames(rep("#A8A8A8", length(ni_j)), ni_j))
      matched <- matched[!duplicated(names(matched))]
    }
    return(matched)
  }

  # User-supplied vector -- must match core (non-NI) judgement levels
  if (!is.character(colour)) {
    cli::cli_abort(
      "{.arg colour} must be {.val cochrane}, {.val colourblind}, \\
       or a character vector of hex codes."
    )
  }
  if (length(colour) != length(core_j)) {
    cli::cli_abort(c(
      "Colour vector length mismatch.",
      "i" = "You supplied {length(colour)} colour(s) but there are \\
             {length(core_j)} non-NI judgement level(s): \\
             {.val {core_j}}."
    ))
  }
  named <- stats::setNames(colour, core_j)
  if (length(ni_j)) {
    named <- c(named, stats::setNames(rep("#A8A8A8", length(ni_j)), ni_j))
  }
  named
}

#' Standardise judgement strings (case-insensitive, trimmed)
#' @keywords internal
.standardise_judgement <- function(x) {
  x <- trimws(as.character(x))
  # map common abbreviations / alternate spellings
  lookup <- c(
    "low"              = "Low",
    "some concern"     = "Some concerns",
    "some concerns"    = "Some concerns",
    "moderate"         = "Moderate",
    "serious"          = "Serious",
    "high"             = "High",
    "critical"         = "Critical",
    "unclear"          = "Unclear",
    "no information"   = "No information",
    "no info"          = "No information",
    "ni"               = "No information",
    "n/a"              = "No information",
    "na"               = "No information",
    "good"             = "Good",
    "fair"             = "Fair",
    "poor"             = "Poor",
    "very low"         = "Very low",
    "very high"        = "Very high",
    "not serious"      = "Not serious",
    "very serious"     = "Very serious"
  )
  key   <- tolower(x)
  out   <- lookup[key]
  # for anything not matched, return as-is
  unmatched <- is.na(out)
  out[unmatched] <- x[unmatched]
  unname(out)
}

#' Validate and pre-process input data for robview functions
#'
#' @param data     A data frame.
#' @param tool     Tool name string.
#' @param overall  Logical; whether an Overall column is expected.
#' @param weighted Logical; whether a Weight column is expected.
#' @return Invisibly returns the validated, standardised data frame.
#' @keywords internal
.validate_data <- function(data, tool, overall = FALSE, weighted = FALSE) {

  if (!is.data.frame(data) || nrow(data) == 0L) {
    cli::cli_abort("{.arg data} must be a non-empty data frame.")
  }
  if (!tool %in% names(.rv_tools)) {
    cli::cli_abort(c(
      "Unknown tool {.val {tool}}.",
      "i" = "Run {.fn rob_tools} to see available options."
    ))
  }
  if (ncol(data) < 2L) {
    cli::cli_abort(
      "{.arg data} must have at least 2 columns (Study + at least one domain)."
    )
  }

  # Standardise all character / factor columns (except Study, Weight)
  study_col  <- names(data)[1L]
  weight_col <- if ("Weight" %in% names(data)) "Weight" else NULL

  skip_cols <- c(study_col, weight_col)
  for (col in setdiff(names(data), skip_cols)) {
    if (is.character(data[[col]]) || is.factor(data[[col]])) {
      data[[col]] <- .standardise_judgement(as.character(data[[col]]))
    }
  }

  invisible(data)
}

#' Extract domain columns from a validated data frame
#'
#' @param data      Validated data frame.
#' @param tool      Tool name string.
#' @param overall   Logical; include Overall column?
#' @return Character vector of domain column names.
#' @keywords internal
.domain_cols <- function(data, tool, overall = FALSE) {
  tmpl      <- .rv_tools[[tool]]
  study_col <- names(data)[1L]
  skip      <- c(study_col, "Weight")

  # All candidate columns in data order, excluding Study and Weight
  all_cols <- setdiff(names(data), skip)

  # Helper: is a column name the Overall column?
  is_overall <- function(x) tolower(trimws(x)) == "overall"

  if (tool == "Generic") {
    cols <- if (overall) all_cols else all_cols[!is_overall(all_cols)]
    return(cols)
  }

  # For named tools: domain columns are everything except Overall (and skip).
  # We keep columns in the order they appear in data, not the template order,
  # because users may supply short names (D1, D2) or full names
  # (D1: Randomisation process) or positional columns.
  domain_cols  <- all_cols[!is_overall(all_cols)]
  overall_cols <- all_cols[ is_overall(all_cols)]

  if (overall) {
    c(domain_cols, overall_cols)   # domains first, Overall last
  } else {
    domain_cols
  }
}
