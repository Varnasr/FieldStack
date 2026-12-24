# Sample size, weights and design objects, against formulas worked out by hand and
# against the survey package.

library(testthat)
source(fs_path("survey_tools", "sample_size_calculator.R"))
source(fs_path("survey_tools", "sampling_weights.R"))
source(fs_path("survey_tools", "survey_summary.R"))

test_that("simple random sampling gives the textbook figures", {
  expect_equal(sample_size_simple(), 385)              # 1.96^2 * 0.25 / 0.05^2 = 384.1
  expect_equal(sample_size_simple(p = 0.3, margin = 0.03), 897)
  expect_equal(sample_size_simple(population = 10000), 370)
})

test_that("a stratified sample meets its margin and is no larger than needed", {
  sizes <- c(5000, 3000, 2000)
  p <- c(0.1, 0.5, 0.8)
  margin_of <- function(n) {
    W <- sizes / sum(sizes)
    qnorm(0.975) * sqrt(sum(W^2 * p * (1 - p) / n * (1 - n / sizes)))
  }
  for (how in c("proportional", "equal")) {
    n <- sample_size_stratified(sizes, p, allocation = how)$sample_size
    expect_lte(margin_of(n), 0.05)
    expect_gt(margin_of(n - 1), 0.05)
  }
})

test_that("a stratified sample with one stratum is a simple random sample", {
  expect_equal(sample_size_stratified(1e9)$sample_size, sample_size_simple())
  expect_error(sample_size_stratified(c(10, 20), 0.5), "one proportion")
})

test_that("a cluster sample is the simple sample times the design effect", {
  got <- sample_size_cluster(icc = 0.05, cluster_size = 30)
  expect_equal(got$design_effect, 2.45)
  expect_equal(got$required_sample_size, ceiling(385 * 2.45))
  expect_equal(got$clusters_needed, 32)
  expect_equal(sample_size_cluster(icc = 0)$required_sample_size, 385)
})

test_that("base weights add to the population and an unknown stratum is refused", {
  df <- data.frame(stratum = rep(c("u", "r"), c(4, 6)), y = 1:10)
  w <- calculate_base_weights(df, "stratum", c(u = 100, r = 900))
  expect_equal(unname(w$base_weight), rep(c(25, 150), c(4, 6)))
  expect_equal(sum(w$base_weight), 1000)
  expect_error(calculate_base_weights(df, "stratum", c(u = 100)), "stratum r")
})

test_that("the weighted standard error matches the survey package", {
  skip_if_not_installed("survey")
  set.seed(7)
  df <- data.frame(y = c(rnorm(40), NA), w = runif(41, 1, 9), g = rep(c("a", "b"), length.out = 41))
  got <- weighted_summary(df, "y", "w")
  des <- survey::svydesign(ids = ~1, weights = ~w, data = df[!is.na(df$y), ])
  ref <- survey::svymean(~y, des)
  expect_equal(got$n, 40)
  expect_equal(got$weighted_mean, as.numeric(coef(ref)))
  expect_equal(got$se, as.numeric(survey::SE(ref)))
  # Equal weights: the ordinary standard error of a mean
  df$w <- 3
  expect_equal(weighted_summary(df, "y", "w")$se, sd(df$y, na.rm = TRUE) / sqrt(40))
  expect_equal(nrow(weighted_summary(df, "y", "w", "g")), 2)
})

test_that("cluster numbers may restart in each stratum", {
  skip_if_not_installed("survey")
  set.seed(1)
  df <- data.frame(w = 1, s = rep(1:2, each = 20), p = rep(rep(1:4, each = 5), 2), y = rnorm(40))
  restarted <- create_survey_design(df, "w", "s", "p")
  df$p <- df$s * 10 + df$p
  distinct <- create_survey_design(df, "w", "s", "p")
  expect_equal(survey_descriptives(restarted, "y"), survey_descriptives(distinct, "y"))
})

test_that("intervals use t on clusters minus strata", {
  skip_if_not_installed("survey")
  set.seed(1)
  df <- data.frame(w = 1, s = rep(1:2, each = 20), p = rep(1:8, each = 5), y = rnorm(40))
  got <- survey_descriptives(create_survey_design(df, "w", "s", "p"), "y")
  expect_equal((got$ci_upper - got$mean) / got$se, qt(0.975, 8 - 2))
})
