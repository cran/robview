test_that("rob_forest returns patchwork for ROB2", {
  p <- rob_forest(data_rob2_forest, tool = "ROB2", quiet = TRUE)
  expect_s3_class(p, "patchwork")
})

test_that("rob_forest errors on missing required columns", {
  d <- data_rob2_forest[, !names(data_rob2_forest) %in% "Effect"]
  expect_error(rob_forest(d, tool = "ROB2"), "Missing required columns")
})

test_that("rob_forest handles log_scale = TRUE", {
  d <- data_rob2_forest
  d$Effect   <- exp(d$Effect)
  d$CI_lower <- exp(d$CI_lower)
  d$CI_upper <- exp(d$CI_upper)
  expect_no_error(rob_forest(d, tool = "ROB2", null_value = 1,
                              log_scale = TRUE, quiet = TRUE))
})

test_that("rob_forest handles single study", {
  d <- data_rob2_forest[1, ]
  expect_no_error(rob_forest(d, tool = "ROB2", quiet = TRUE))
})

test_that("rob_forest rob_cols limits domain columns", {
  p <- rob_forest(data_rob2_forest, tool = "ROB2", rob_cols = 2, quiet = TRUE)
  expect_s3_class(p, "patchwork")
})
