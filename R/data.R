#' Example ROB 2 dataset
#'
#' Risk-of-bias assessments for 9 hypothetical randomised trials using the
#' RoB 2 tool (Sterne et al., 2019).
#'
#' @format A data frame with 9 rows and 8 columns:
#' \describe{
#'   \item{Study}{Study identifier}
#'   \item{D1}{Randomisation process}
#'   \item{D2}{Deviations from intended interventions}
#'   \item{D3}{Missing outcome data}
#'   \item{D4}{Measurement of the outcome}
#'   \item{D5}{Selection of the reported result}
#'   \item{Overall}{Overall judgement}
#'   \item{Weight}{Meta-analysis weight (\%)}
#' }
#' @usage data(data_rob2)
"data_rob2"

#' Example ROBINS-I dataset
#'
#' Risk-of-bias assessments for 7 hypothetical non-randomised studies using
#' the ROBINS-I Version 2 (November 2024) domain order.
#'
#' @format A data frame with 7 rows and 10 columns (Study + 7 domains +
#'   Overall + Weight).
#' @usage data(data_robins_i)
"data_robins_i"

#' Example ROBINS-E dataset
#'
#' Risk-of-bias assessments for 7 hypothetical cohort studies using the
#' ROBINS-E tool (Higgins et al., 2024), with its seven domains and its
#' judgement scale (Low, Some concerns, High, Very high).
#'
#' @format A data frame with 7 rows and 10 columns (Study + 7 domains +
#'   Overall + Weight).
#' @usage data(data_robins_e)
"data_robins_e"

#' Example QUADAS-2 dataset
#'
#' Quality assessments for 6 diagnostic accuracy studies using QUADAS-2.
#' Includes both risk-of-bias (D1-D4) and applicability (A1-A3) columns.
#'
#' @format A data frame with 6 rows and 10 columns (Study + D1-D4 + A1-A3 +
#'   Overall).
#' @usage data(data_quadas2)
"data_quadas2"

#' Example QUADAS-C dataset
#'
#' Quality assessments for 5 hypothetical comparative diagnostic accuracy
#' studies using QUADAS-C (Yang et al., 2021), which keeps the four
#' QUADAS-2 domains.
#'
#' @format A data frame with 5 rows and 8 columns.
#' @usage data(data_quadas_c)
"data_quadas_c"

#' Example QUIPS dataset
#'
#' Risk-of-bias assessments for 8 prognosis studies using QUIPS.
#'
#' @format A data frame with 8 rows and 9 columns.
#' @usage data(data_quips)
"data_quips"

#' Example ROBIS dataset
#'
#' Risk-of-bias assessments for 6 systematic reviews using ROBIS.
#'
#' @format A data frame with 6 rows and 7 columns.
#' @usage data(data_robis)
"data_robis"

#' Example PROBAST dataset
#'
#' Risk-of-bias assessments for 6 prediction models using PROBAST.
#'
#' @format A data frame with 6 rows and 7 columns.
#' @usage data(data_probast)
"data_probast"

#' Example NOS Cohort dataset (star counts)
#'
#' Newcastle-Ottawa Scale assessments for 9 cohort studies, with integer
#' star counts per domain. Use with \code{\link{rob_nos_star}}.
#'
#' @format A data frame with 9 rows and 4 columns:
#' \describe{
#'   \item{Study}{Study identifier}
#'   \item{Selection}{Stars earned in Selection domain (0-4)}
#'   \item{Comparability}{Stars earned in Comparability domain (0-2)}
#'   \item{Outcome}{Stars earned in Outcome domain (0-3)}
#' }
#' @usage data(data_nos_cohort)
"data_nos_cohort"

#' Example NOS Case-Control dataset (star counts)
#'
#' Newcastle-Ottawa Scale assessments for 9 case-control studies.
#'
#' @format A data frame with 9 rows and 4 columns:
#' \describe{
#'   \item{Study}{Study identifier}
#'   \item{Selection}{Stars (0-4)}
#'   \item{Comparability}{Stars (0-2)}
#'   \item{Exposure}{Stars (0-3)}
#' }
#' @usage data(data_nos_cc)
"data_nos_cc"

#' Example NOS Cross-Sectional dataset (star counts)
#'
#' Newcastle-Ottawa Scale assessments for 9 cross-sectional studies.
#'
#' @format A data frame with 9 rows and 4 columns:
#' \describe{
#'   \item{Study}{Study identifier}
#'   \item{Sample}{Stars (0-5)}
#'   \item{Comparability}{Stars (0-2)}
#'   \item{Outcome}{Stars (0-2)}
#' }
#' @usage data(data_nos_cs)
"data_nos_cs"

#' Example GRADE dataset
#'
#' Certainty-of-evidence assessments for 6 hypothetical outcomes using
#' GRADE. The five domain columns rate the seriousness of the concern
#' (\code{"Not serious"}, \code{"Serious"}, \code{"Very serious"}); the
#' \code{Overall} column gives the resulting certainty (\code{"High"},
#' \code{"Moderate"}, \code{"Low"}, \code{"Very low"}).
#'
#' @format A data frame with 6 rows and 8 columns (Outcome + 5 domains +
#'   Overall + Weight).
#' @usage data(data_grade)
"data_grade"

#' Example forest plot dataset (ROB2)
#'
#' Effect estimates and 95\% CIs for 9 hypothetical studies, with
#' RoB 2 domain assessments. Designed for use with \code{\link{rob_forest}}.
#'
#' @format A data frame with 9 rows and 12 columns: Study, Effect, CI_lower,
#'   CI_upper, Weight, D1-D5, Overall.
#' @usage data(data_rob2_forest)
"data_rob2_forest"
