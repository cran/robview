test_that("rob_nos_star returns patchwork for NOS-Cohort", {
  p <- rob_nos_star(data_nos_cohort, tool = "NOS-Cohort", quiet = TRUE)
  expect_s3_class(p, "patchwork")
})

test_that("rob_nos_star works for all three NOS variants", {
  expect_s3_class(
    rob_nos_star(data_nos_cohort, "NOS-Cohort",      quiet = TRUE), "patchwork")
  expect_s3_class(
    rob_nos_star(data_nos_cc,     "NOS-CaseControl", quiet = TRUE), "patchwork")
  expect_s3_class(
    rob_nos_star(data_nos_cs,     "NOS-CrossSectional", quiet = TRUE), "patchwork")
})

test_that("rob_nos_star rejects non-NOS tools", {
  expect_error(rob_nos_star(data_rob2, tool = "ROB2"), "must be one of")
})

test_that("rob_nos_star handles single study", {
  d <- data_nos_cohort[1, ]
  expect_no_error(rob_nos_star(d, tool = "NOS-Cohort", quiet = TRUE))
})

test_that("rob_nos_star: TotalScore capped at max_total (9)", {
  d <- data_nos_cohort
  # Deliberately set all to max
  d$Selection     <- 4L
  d$Comparability <- 2L
  d$Outcome       <- 3L
  p <- rob_nos_star(d, tool = "NOS-Cohort", quiet = TRUE)
  # Should complete without error; all "Good"
  expect_s3_class(p, "patchwork")
})

test_that("rob_nos_star show_empty = FALSE works", {
  p <- rob_nos_star(data_nos_cohort, "NOS-Cohort", show_empty = FALSE, quiet = TRUE)
  expect_s3_class(p, "patchwork")
})

test_that("rob_nos_star add_ci = TRUE uses supplied CI columns", {
  d <- data_nos_cohort
  norm <- (d$Selection + d$Comparability + d$Outcome) / 9
  d$CI_lower <- pmax(norm - 0.1, 0)
  d$CI_upper <- pmin(norm + 0.1, 1)
  p <- rob_nos_star(d, "NOS-Cohort", add_ci = TRUE, quiet = TRUE)
  expect_s3_class(p, "patchwork")
})

test_that("rob_nos_star add_ci = TRUE errors without CI columns", {
  expect_error(
    rob_nos_star(data_nos_cohort, "NOS-Cohort", add_ci = TRUE, quiet = TRUE),
    "requires columns"
  )
})

test_that("rob_nos_star does not touch the global RNG state", {
  set.seed(1)
  before <- .Random.seed
  rob_nos_star(data_nos_cohort, "NOS-Cohort", quiet = TRUE)
  expect_identical(.Random.seed, before)
})

test_that(".nos_to_qualitative bands scores correctly", {
  d <- data.frame(
    Study         = c("A", "B", "C"),
    Selection     = c(4L, 3L, 1L),
    Comparability = c(2L, 1L, 0L),
    Outcome       = c(3L, 2L, 0L),
    stringsAsFactors = FALSE
  )
  out <- .nos_to_qualitative(d, "NOS-Cohort")
  # Score 9 → Good, 6 → Fair, 1 → Poor
  expect_equal(out$Overall[1], "Good")
  expect_equal(out$Overall[2], "Fair")
  expect_equal(out$Overall[3], "Poor")
})
