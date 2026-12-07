test_that("rob_tools() returns all 14 expected tools", {
  nms <- rob_tools()
  expect_true(all(c(
    "ROB2", "ROB2-Cluster", "ROBINS-I", "ROBINS-E",
    "QUADAS-2", "QUADAS-C", "QUIPS", "ROBIS", "PROBAST",
    "NOS-Cohort", "NOS-CaseControl", "NOS-CrossSectional",
    "GRADE", "Generic"
  ) %in% nms))
})

test_that(".standardise_judgement handles case, whitespace, abbreviations", {
  expect_equal(.standardise_judgement("low"),           "Low")
  expect_equal(.standardise_judgement("HIGH"),          "High")
  expect_equal(.standardise_judgement("some concern"),  "Some concerns")
  expect_equal(.standardise_judgement("ni"),            "No information")
  expect_equal(.standardise_judgement("NI"),            "No information")
  expect_equal(.standardise_judgement("  Low  "),       "Low")
  expect_equal(.standardise_judgement("serious"),       "Serious")
  expect_equal(.standardise_judgement("critical"),      "Critical")
  expect_equal(.standardise_judgement("very low"),      "Very low")
})

test_that(".resolve_colours returns named vector for cochrane palette", {
  cols <- .resolve_colours("cochrane", c("Low", "High", "No information"))
  expect_named(cols)
  expect_true("Low" %in% names(cols))
  expect_true("High" %in% names(cols))
  # NI always gets grey
  expect_true("No information" %in% names(cols))
  expect_match(cols[["No information"]], "^#[0-9A-Fa-f]{6}$")
})

test_that(".resolve_colours works for colourblind palette", {
  cols <- .resolve_colours("colourblind", c("Low", "Some concerns", "High"))
  expect_named(cols)
  expect_equal(length(cols), 3)
})

test_that(".resolve_colours accepts user hex vector", {
  cols <- .resolve_colours(c("#aabbcc", "#ddee00"), c("Low", "High"))
  expect_equal(cols[["Low"]],  "#aabbcc")
  expect_equal(cols[["High"]], "#ddee00")
})

test_that(".resolve_colours errors on mismatched user vector", {
  expect_error(
    .resolve_colours(c("#aabbcc"), c("Low", "High")),
    "Colour vector length mismatch"
  )
})

test_that(".validate_data errors on unknown tool", {
  df <- data.frame(Study = "S1", D1 = "Low")
  expect_error(.validate_data(df, "NOTREAL"), "Unknown tool")
})

test_that(".validate_data errors on empty data", {
  df <- data.frame(Study = character(0))
  expect_error(.validate_data(df, "ROB2"), "non-empty data frame")
})

test_that("ROBINS-I follows the Version 2 (Nov 2024) domain order", {
  tmpl <- .rv_tools[["ROBINS-I"]]
  expect_equal(tmpl$domains[2], "D2: Classification of interventions")
  expect_equal(tmpl$domains[3], "D3: Selection of participants")
  expect_false("High" %in% tmpl$judgements)
})

test_that("ROBINS-E uses its own domains and judgement scale", {
  tmpl <- .rv_tools[["ROBINS-E"]]
  expect_equal(tmpl$domains[2], "D2: Measurement of the exposure")
  expect_equal(tmpl$domains[4], "D4: Post-exposure interventions")
  expect_equal(
    tmpl$judgements,
    c("Low", "Some concerns", "High", "Very high", "No information")
  )
  expect_equal(names(data_robins_e)[2:9], tmpl$domains)
  vals <- unique(unlist(data_robins_e[2:9]))
  expect_true(all(vals %in% tmpl$judgements))
})

test_that("'Very high' has a colour and an abbreviation", {
  expect_equal(.standardise_judgement("very high"), "Very high")
  for (pal in c("cochrane", "colourblind")) {
    cols <- .resolve_colours(pal, c("Low", "Very high"))
    expect_true("Very high" %in% names(cols), label = pal)
  }
  expect_equal(.judgement_abbrev("Very high"), "VH")
})

test_that("ROBINS-I example data matches the template domain order", {
  tmpl <- .rv_tools[["ROBINS-I"]]
  expect_equal(names(data_robins_i)[2:9], tmpl$domains)
})

test_that("QUADAS-2 has applicability_domains field", {
  tmpl <- .rv_tools[["QUADAS-2"]]
  expect_true(!is.null(tmpl$applicability_domains))
  expect_equal(length(tmpl$applicability_domains), 3L)
})

test_that("NOS tools are score_based = TRUE", {
  for (t in c("NOS-Cohort", "NOS-CaseControl", "NOS-CrossSectional")) {
    expect_true(.rv_tools[[t]]$score_based, label = paste(t, "score_based"))
    expect_equal(.rv_tools[[t]]$max_total, 9L)
  }
})

test_that("levels that can co-occur in one tool get distinct colours", {
  for (pal in c("cochrane", "colourblind")) {
    for (tl in setdiff(names(.rv_tools), "Generic")) {
      lv   <- setdiff(.rv_tools[[tl]]$judgements, "No information")
      cols <- .resolve_colours(pal, lv, tool = tl)
      expect_equal(anyDuplicated(unname(cols[lv])), 0L,
                   label = paste(pal, tl, "duplicate colours"))
    }
  }
})

test_that("GRADE uses certainty colours: High is best, Very low is worst", {
  rob   <- .resolve_colours("cochrane", c("Low", "High"), tool = "ROB2")
  grade <- .resolve_colours("cochrane",
                            c("High", "Moderate", "Low", "Very low"),
                            tool = "GRADE")
  expect_equal(grade[["High"]], rob[["Low"]])       # both are the "good" colour
  expect_equal(grade[["Very low"]], rob[["High"]])  # both are the "bad" colour
  p  <- rob_traffic_light(data_grade, tool = "GRADE", quiet = TRUE)
  pb <- ggplot2::ggplot_build(p)
  d  <- pb$data[[1]]
  expect_false(any(d$fill == rob[["High"]] &
                   pb$plot$data$Judgement == "High"))
})

test_that("GRADE example uses the two GRADE scales", {
  dom <- unique(unlist(data_grade[2:6]))
  expect_true(all(dom %in% c("Not serious", "Serious", "Very serious")))
  expect_true(all(data_grade$Overall %in%
                    c("High", "Moderate", "Low", "Very low")))
  expect_equal(.standardise_judgement("not serious"), "Not serious")
  expect_equal(.judgement_abbrev("Very serious"), "VS")
})

test_that("long domain labels are wrapped and legends split into rows", {
  expect_equal(.wrap_labels("D1"), "D1")
  expect_match(.wrap_labels("D4: Deviations from intended interventions"), "\n")
  expect_equal(.legend_rows(letters[1:5]), 1L)
  expect_equal(.legend_rows(letters[1:7]), 2L)
  expect_gt(.label_overhang("D7: Selection of reported results"),
            .label_overhang("D5"))
})

test_that("QUADAS-C keeps the four QUADAS-2 domains", {
  qc <- .rv_tools[["QUADAS-C"]]
  expect_equal(length(setdiff(qc$domains, "Overall")), 4L)
  expect_false(any(grepl("Comparative", qc$domains)))
  expect_equal(names(data_quadas_c)[-1], qc$domains)
  expect_match(qc$citation, "Yang et al. (2021)", fixed = TRUE)
})

test_that("every bundled example matches its tool's domain count", {
  pairs <- list(
    ROB2 = data_rob2, `ROBINS-I` = data_robins_i, `ROBINS-E` = data_robins_e,
    `QUADAS-C` = data_quadas_c, QUIPS = data_quips, ROBIS = data_robis,
    PROBAST = data_probast, GRADE = data_grade
  )
  for (tl in names(pairs)) {
    doms <- setdiff(.rv_tools[[tl]]$domains, "Overall")
    cols <- setdiff(names(pairs[[tl]]), c("Study", "Overall", "Weight"))
    expect_equal(length(cols), length(doms), label = tl)
  }
})
