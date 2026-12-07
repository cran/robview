# robview

<!-- badges: start -->
[![R-CMD-check](https://github.com/abuawwadmhmd-art/robview/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/abuawwadmhmd-art/robview/actions/workflows/R-CMD-check.yaml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
<!-- badges: end -->

**robview** produces publication-quality risk-of-bias visualizations for a
comprehensive range of systematic review assessment tools. It is a
ground-up redesign of the
[robvis](https://github.com/mcguinlu/robvis) package
(McGuinness & Higgins, 2021,
[doi:10.1002/jrsm.1411](https://doi.org/10.1002/jrsm.1411)),
fixing a number of its reported issues and adding seven new tools,
interactive plots, NOS star plots, paired forest + ROB plots, Word/PDF
report export, and a point-and-click Shiny app.

Documentation: <https://abuawwadmhmd-art.github.io/robview/>

---

## Supported tools

| Tool | Reference |
|---|---|
| **RoB 2** | Sterne et al. (2019) |
| **RoB 2 (Cluster)** | Eldridge et al. (2016) |
| **ROBINS-I** | Sterne et al. (2016); Version 2 (Nov 2024) domain order |
| **ROBINS-E** | Higgins et al. (2024); Low / Some concerns / High / Very high |
| **QUADAS-2** | Whiting et al. (2011); includes applicability domains |
| **QUADAS-C** | Yang et al. (2021) |
| **QUIPS** | Hayden et al. (2013) |
| **ROBIS** new | Whiting et al. (2016) |
| **PROBAST** new | Wolff et al. (2019) |
| **NOS-Cohort** new | Wells et al. (2000) |
| **NOS-CaseControl** new | Wells et al. (2000) |
| **NOS-CrossSectional** new | Herzog et al. (2013) |
| **GRADE** new | Guyatt et al. (2008) |
| **Generic** | User-defined domains |

---

## Installation

```r
# Development version from GitHub
# install.packages("remotes")
remotes::install_github("abuawwadmhmd-art/robview")
```

---

## Quick start

```r
library(robview)

# List all supported tools
rob_tools()

# Load a bundled example dataset
d <- rob_example_data("data_rob2")

# Summary bar chart
rob_summary(d, tool = "ROB2")

# Traffic-light plot
rob_traffic_light(d, tool = "ROB2")

# NOS star plot
d_nos <- rob_example_data("data_nos_cohort")
rob_nos_star(d_nos, tool = "NOS-Cohort")

# Paired forest + ROB plot
d_forest <- rob_example_data("data_rob2_forest")
rob_forest(d_forest, tool = "ROB2", null_value = 0)

# Interactive versions (requires plotly)
rob_summary_interactive(d, tool = "ROB2")

# Save to file
p <- rob_summary(d, tool = "ROB2")
rob_save(p, "rob_summary.png", width = 9, height = 5)

# Word or PDF report
rob_report(d, tool = "ROB2", output_file = "report.docx",
           title = "My ROB Assessment")
```

---

## Shiny app

No code needed: upload a CSV or Excel file (or load an example), edit the
table in the browser, preview every plot type, and download figures or a
Word/PDF report.

```r
# install.packages(c("shiny", "bslib", "DT", "shinycssloaders"))
robview::rob_app()
```

---

## Bug fixes relative to robvis

| # | Issue | Status in robvis | Fix in robview |
|---|---|---|---|
| #131 | >8 domains truncated silently | Open | Dynamic column slicing |
| #131 | Colour aesthetic mismatch with custom palettes | Open | `scale_colour_manual` added |
| #151 | "Serious" judgement not rendered | Open | Retained in all palettes |
| #164 | Single-study crash | Open | Factor levels handled for n=1 |
| #156 | ROBINS-I domain order (Version 2, Nov 2024) | Open | D2 Classification, D3 Selection |
| #148 | Caption overlaps legend | Open | `margin(t=8)` on caption |
| #81  | Study labels rendered vertically | Closed | `angle=0` enforced |
| -- | QUADAS-2 applicability domains missing | Open | Full A1-A3 support |

---

## Citation

```r
citation("robview")
```

If you use robview, please also cite the original robvis paper:

> McGuinness LA, Higgins JPT. Risk-of-bias VISualization (robvis): An R
> package and Shiny web app for visualizing risk-of-bias assessments.
> *Research Synthesis Methods*. 2021;12(1):55-61.
> [doi:10.1002/jrsm.1411](https://doi.org/10.1002/jrsm.1411)

---

## Author

**Mohammad T. Abuawwad**  
Data Science Department, Princess Sumaya University of Technology (PSUT)  
ORCID: [0000-0002-2703-0942](https://orcid.org/0000-0002-2703-0942)

---

## License

MIT © Mohammad T. Abuawwad
