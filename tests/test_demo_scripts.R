# The demonstration scripts define nothing to test, but each should at least run.
# Two of them stopped on their first plot or pipe and nothing said so.

library(testthat)

demos <- c(
  file.path("evaluation", c("cost_effectiveness.R", "evaluation_summary_table.R",
                            "multi_year_sroi.R", "qual_to_quant.R", "sroi_calc.R")),
  file.path("custom_viz", c("bullet_chart.R", "waterfall_chart.R")),
  file.path("regression", c("interaction_model.R", "logistic_model.R")),
  file.path("visualisation", c("facet_plot.R", "ggplot_dashboard.R")))

# In a process of its own, so that a missing library() call is not hidden by a
# package another test has loaded.
run_alone <- function(path) {
  dir <- tempfile("demo")
  dir.create(dir)
  old <- setwd(dir)
  on.exit({ setwd(old); unlink(dir, recursive = TRUE) })
  out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), shQuote(path),
                                  stdout = TRUE, stderr = TRUE))
  list(status = if (is.null(attr(out, "status"))) 0L else attr(out, "status"), out = out)
}

for (path in demos) {
  test_that(paste(path, "runs from top to bottom"), {
    skip_if_not_installed("ggplot2")
    got <- run_alone(fs_path(path))
    expect_equal(got$status, 0L, info = paste(got$out, collapse = "\n"))
  })
}

test_that("discounting equal streams leaves the ratio alone", {
  env <- new.env()
  capture.output(sys.source(fs_path("evaluation", "multi_year_sroi.R"), env))
  expect_equal(env$present_value(rep(100, 5), 0.08, 1:5), 100 * (1 - 1.08^-5) / 0.08)
  expect_equal(env$sroi, sum(env$benefits / 1.08^(1:5)) / (100000 * (1 - 1.08^-5) / 0.08))
})

test_that("the notebooks point at files that exist", {
  for (nb in list.files(fs_path("notebooks"), "[.]qmd$", full.names = TRUE)) {
    text <- readLines(nb)
    expect_equal(text[1], "---", info = nb)
    used <- regmatches(text, regexpr('"[^"]+[.](R|csv)"', text))
    for (p in gsub('"', "", used)) {
      expect_true(file.exists(file.path(dirname(nb), p)), info = paste(basename(nb), p))
    }
  }
})

test_that("the report summary counts successes and failures", {
  source(fs_path("automated_reporting", "render_reports.R"), local = TRUE)
  got <- report_summary(data.frame(file = c("a", "b", "c"),
                                   status = c("success", "success", "failed: x")))
  expect_equal(unlist(got[c("total", "rendered", "failed")]), c(total = 3, rendered = 2, failed = 1))
})
