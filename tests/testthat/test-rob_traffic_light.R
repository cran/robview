test_that("rob_traffic_light returns a ggplot for ROB2", {
  p <- rob_traffic_light(data_rob2, tool = "ROB2", quiet = TRUE)
  expect_s3_class(p, "gg")
})

test_that("rob_traffic_light handles single study without crash (issue #164)", {
  d <- data_rob2[1, ]
  expect_no_error(rob_traffic_light(d, tool = "ROB2", quiet = TRUE))
})

test_that("rob_traffic_light renders 'Serious' judgement (issue #151)", {
  d <- data.frame(
    Study = c("S1", "S2"),
    D1    = c("Serious", "Low"),
    Overall = c("Serious", "Low"),
    stringsAsFactors = FALSE
  )
  p <- rob_traffic_light(d, tool = "Generic", overall = TRUE, quiet = TRUE)
  pb <- ggplot2::ggplot_build(p)
  fills <- unique(pb$data[[1]]$fill)
  # Serious colour from cochrane palette
  expect_true(any(grepl("#E07B39", fills, ignore.case = TRUE)))
})

test_that("rob_traffic_light: study labels are horizontal (issue #81)", {
  p  <- rob_traffic_light(data_rob2, tool = "ROB2", quiet = TRUE)
  pb <- ggplot2::ggplot_build(p)
  y_angle <- p$theme$axis.text.y$angle
  expect_equal(y_angle, 0)
})

test_that("rob_traffic_light: no colour aesthetic error with custom palette (issue #131)", {
  # Supply one colour per non-NI level: Low, Some concerns, High = 3 colours
  d <- data.frame(
    Study = paste0("S", 1:4),
    D1 = c("Low", "Some concerns", "High", "No information"),
    stringsAsFactors = FALSE
  )
  expect_no_error(
    rob_traffic_light(d, tool = "Generic",
                      colour = c("#00AA00", "#FFCC00", "#DD0000"), quiet = TRUE)
  )
})

test_that("rob_traffic_light label=TRUE adds text layer", {
  p <- rob_traffic_light(data_rob2, tool = "ROB2", label = TRUE, quiet = TRUE)
  expect_gte(length(p$layers), 2L)
})

test_that("rob_traffic_light works for ROBINS-I, ROBINS-E, QUADAS-2", {
  for (tl in list(
    list(data_robins_i, "ROBINS-I"),
    list(data_robins_e, "ROBINS-E"),
    list(data_quadas2,  "QUADAS-2")
  )) {
    p <- rob_traffic_light(tl[[1]], tool = tl[[2]], quiet = TRUE)
    expect_s3_class(p, "gg")
  }
})

test_that("rob_traffic_light works for ROBIS and PROBAST", {
  expect_s3_class(rob_traffic_light(data_robis,  tool = "ROBIS",  quiet = TRUE), "gg")
  expect_s3_class(rob_traffic_light(data_probast, tool = "PROBAST", quiet = TRUE), "gg")
})
