## ----include = FALSE----------------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment  = "#>",
  fig.width  = 7,
  fig.height = 4.5,
  dpi        = 72
)

## ----setup, eval = TRUE, include = FALSE--------------------------------------
library(robview)

## ----tools--------------------------------------------------------------------
rob_tools()

## ----data-rob2----------------------------------------------------------------
data_rob2 <- rob_example_data("data_rob2")
head(data_rob2)

## ----summary-basic------------------------------------------------------------
rob_summary(data_rob2, tool = "ROB2")

## ----summary-options----------------------------------------------------------
rob_summary(
  data_rob2,
  tool    = "ROB2",
  overall = TRUE,
  colour  = "colourblind"
)

## ----summary-custom-colour----------------------------------------------------
rob_summary(
  data_rob2,
  tool   = "ROB2",
  colour = c("#1A9850", "#FEE08B", "#D73027")  # Low / Some concerns / High
)

## ----tfl-basic----------------------------------------------------------------
rob_traffic_light(data_rob2, tool = "ROB2")

## ----tfl-labels---------------------------------------------------------------
rob_traffic_light(data_rob2, tool = "ROB2", label = TRUE, psize = 9)

## ----robins-i-----------------------------------------------------------------
data_robins_i <- rob_example_data("data_robins_i")
rob_traffic_light(data_robins_i, tool = "ROBINS-I")

## ----quadas2------------------------------------------------------------------
data_quadas2 <- rob_example_data("data_quadas2")
rob_traffic_light(data_quadas2, tool = "QUADAS-2", overall = TRUE)

## ----nos-star-----------------------------------------------------------------
data_nos_cohort <- rob_example_data("data_nos_cohort")
rob_nos_star(data_nos_cohort, tool = "NOS-Cohort")

## ----nos-star-ci--------------------------------------------------------------
nos_ci <- data_nos_cohort
score  <- (nos_ci$Selection + nos_ci$Comparability + nos_ci$Outcome) / 9
nos_ci$CI_lower <- pmax(score - 0.1, 0)
nos_ci$CI_upper <- pmin(score + 0.1, 1)
rob_nos_star(nos_ci, tool = "NOS-Cohort", add_ci = TRUE)

## ----nos-cc-------------------------------------------------------------------
data_nos_cc <- rob_example_data("data_nos_cc")
rob_nos_star(data_nos_cc, tool = "NOS-CaseControl")

## ----forest-------------------------------------------------------------------
data_rob2_forest <- rob_example_data("data_rob2_forest")
rob_forest(data_rob2_forest, tool = "ROB2", null_value = 0)

## ----forest-or----------------------------------------------------------------
or_data <- data_rob2_forest
or_data[c("Effect", "CI_lower", "CI_upper")] <-
  exp(or_data[c("Effect", "CI_lower", "CI_upper")])
rob_forest(or_data, tool = "ROB2", null_value = 1, log_scale = TRUE,
           effect_label = "Odds ratio (95% CI)")

## ----robis--------------------------------------------------------------------
data_robis <- rob_example_data("data_robis")
rob_summary(data_robis, tool = "ROBIS", overall = TRUE)

## ----probast------------------------------------------------------------------
data_probast <- rob_example_data("data_probast")
rob_traffic_light(data_probast, tool = "PROBAST")

## ----grade--------------------------------------------------------------------
data_grade <- rob_example_data("data_grade")
rob_summary(data_grade, tool = "GRADE", overall = TRUE)

## ----interactive, eval = FALSE------------------------------------------------
# # install.packages("plotly")
# rob_summary_interactive(data_rob2, tool = "ROB2")
# rob_traffic_light_interactive(data_rob2, tool = "ROB2")

## ----save-png-----------------------------------------------------------------
p <- rob_summary(data_rob2, tool = "ROB2")
# Write to a temporary location here; use your own path in practice.
out_png <- tempfile(fileext = ".png")
out_jpg <- tempfile(fileext = ".jpg")
rob_save(p, out_png, width = 9, height = 5, dpi = 300)
rob_save(p, out_jpg, width = 9, height = 5, dpi = 300)

## ----report-docx, eval = FALSE------------------------------------------------
# rob_report(
#   data        = data_rob2,
#   tool        = "ROB2",
#   output_file = file.path(tempdir(), "rob_assessment.docx"),
#   title       = "Risk-of-Bias Assessment",
#   author      = "Reviewer Name",
#   overall     = TRUE
# )

## ----report-pdf, eval = FALSE-------------------------------------------------
# rob_report(
#   data        = data_rob2,
#   tool        = "ROB2",
#   output_file = file.path(tempdir(), "rob_assessment.pdf"),
#   title       = "Risk-of-Bias Assessment"
# )

## ----import, eval = FALSE-----------------------------------------------------
# # From Excel (requires readxl)
# library(readxl)
# my_data <- read_excel("rob_assessments.xlsx")
# rob_summary(my_data, tool = "ROB2")
# 
# # From CSV
# my_data <- read.csv("rob_assessments.csv", check.names = FALSE)
# rob_summary(my_data, tool = "ROBINS-I")

## ----generic------------------------------------------------------------------
custom <- data.frame(
  Study        = paste0("Study ", 1:5),
  Eligibility  = c("Low", "Low", "High", "Unclear", "Low"),
  Blinding     = c("Low", "Some concerns", "Low", "Low", "High"),
  Attrition    = c("Low", "Low", "Some concerns", "Low", "Low"),
  Overall      = c("Low", "Low", "High", "Unclear", "Low"),
  stringsAsFactors = FALSE
)
rob_traffic_light(custom, tool = "Generic", overall = TRUE)

## ----app, eval = FALSE--------------------------------------------------------
# # install.packages(c("shiny", "bslib", "DT", "shinycssloaders"))
# rob_app()

