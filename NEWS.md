# robview 0.1.0

## New package

robview is a ground-up redesign of the `robvis` package
(McGuinness & Higgins, 2021; doi:10.1002/jrsm.1411), fixing a number
of its reported issues and adding extensive new functionality.

## Interactive Shiny app

* `rob_app()` — launches a full-featured browser-based GUI
  * Upload CSV or Excel (.xlsx/.xls) data files
  * Inline cell editing with colour-coded judgement cells
  * All 4 plot types with live preview
  * Download figures (PNG/SVG/PDF, custom DPI and dimensions)
  * Generate formatted Word or PDF reports
  * Export data as CSV or Excel

## New assessment tools

* **ROBIS** — Risk Of Bias In Systematic reviews (Whiting et al., 2016)
* **PROBAST** — Prediction model Risk Of Bias ASsessment Tool (Wolff et al., 2019)
* **NOS-Cohort** — Newcastle-Ottawa Scale for cohort studies
* **NOS-CaseControl** — Newcastle-Ottawa Scale for case-control studies
* **NOS-CrossSectional** — Newcastle-Ottawa Scale adapted for cross-sectional studies
* **QUADAS-C** — QUADAS-2 extension for comparative diagnostic accuracy studies
* **GRADE** — Grading of Recommendations, Assessment, Development and Evaluation
* **ROB2-Cluster** — RoB 2 for cluster-randomised trials

## New plot types

* `rob_nos_star()` — three-panel Newcastle-Ottawa star plot
* `rob_forest()` — paired forest plot + ROB traffic-light symbols
* `rob_summary_interactive()` — plotly wrapper for summary bar chart
* `rob_traffic_light_interactive()` — plotly wrapper for traffic-light plot
* `rob_forest_interactive()` — plotly wrapper for forest plot

## New export functions

* `rob_save()` — save any plot to PNG, JPEG, SVG, PDF, TIFF, EPS
* `rob_report()` — one-call Word (.docx) or PDF report with summary +
  traffic-light + data table

## Bug fixes (inherited from robvis)

* **#131** — Summary chart no longer truncates inputs with >8 domains.
  Dynamic column slicing replaces the hard-coded limit.
* **#131** — Colour aesthetic mismatch error when custom palettes used
  in traffic-light plot fixed by adding `scale_colour_manual(guide = "none")`.
* **#151** — "Serious" judgement level now renders correctly in all plot types.
* **#164** — Single-study inputs no longer crash `rob_traffic_light()`.
* **#156** — ROBINS-I uses the Version 2 (November 2024) domain order
  (D2 = Classification of interventions; D3 = Selection of participants),
  and no longer lists "High", which is not a ROBINS-I judgement level.
* **ROBINS-E** — domains and judgement scale now follow Higgins et al.
  (2024): D2 = Measurement of the exposure, D4 = Post-exposure
  interventions, judgements Low / Some concerns / High / Very high (a new
  "Very high" colour is included in both palettes). The citation now
  points to doi:10.1016/j.envint.2024.108602.
* **#148** — Domain caption no longer overlaps the judgement legend.
* **#81** — Study labels are always horizontal in traffic-light plots.
* **QUADAS-2** — Full support for the three applicability domains (A1–A3).

## Other improvements

* Judgement labels are standardised automatically (case-insensitive;
  `"NI"`, `"no info"`, `"some concern"` etc. all accepted).
* `rob_tools()` lists all supported tools with full citations.
* `rob_example_data()` loads any bundled CSV dataset by name.
* `colour = "colourblind"` palette added to all plot functions.
* `label = TRUE` in `rob_traffic_light()` prints abbreviated judgement
  codes inside each symbol with automatic black/white contrast.
* Sharper figures: the Shiny app's plot preview now renders at 120 dpi
  (was the Shiny default of 72 dpi, which looked blurry), and images
  embedded in `rob_report()` Word/PDF output are generated at 300 dpi
  (was 200 dpi) to match `rob_save()`'s publication-quality default.
* `rob_report()` no longer has a default `output_file`; supply a path
  explicitly.
* `rob_nos_star(add_ci = TRUE)` now requires user-supplied `CI_lower` /
  `CI_upper` columns and no longer generates random intervals; the `seed`
  argument has been removed.
* Horizontal error bars use `geom_errorbar(orientation = "y")` instead of
  the deprecated `geom_errorbarh()` (ggplot2 >= 4.0).
* GRADE now follows the tool's two scales: domains are rated
  Not serious / Serious / Very serious and overall certainty
  High / Moderate / Low / Very low. "High" certainty is drawn in the
  favourable colour (previously the risk-of-bias colours were applied,
  which reversed their meaning). The example dataset was rebuilt to match.
* "Moderate" and "Serious" no longer share a colour, so ROBINS-I levels
  are distinguishable.
* The `"colourblind"` palette is now based on the Okabe-Ito colours (blue
  to vermillion) instead of a red-green scheme.
* `rob_report()` adds the star plot for Newcastle-Ottawa tools and passes
  Windows paths and quoted titles safely to the PDF renderer.
* `rob_save()` gives a clear error when 'svglite' is needed for SVG output.
* Shiny app: numeric columns stay numeric when cells are edited or rows
  are added; a forest-plot example can be loaded; the forest plot honours
  the axis label, log-scale and Overall options; reports honour the chosen
  palette; fonts fall back to system fonts when offline.
* **QUADAS-C** now has the four QUADAS-2 domains, as in the published tool
  (the non-existent "Comparative design" domain was removed), and cites
  Yang et al. (2021), doi:10.7326/M21-2234.
* Corrected the QUIPS reference to Hayden et al. (2013),
  doi:10.7326/0003-4819-158-4-201302190-00009, and the GRADE DOI to
  doi:10.1136/bmj.39489.470347.AD.
