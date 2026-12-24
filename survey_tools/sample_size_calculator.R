# Sample Size Calculator for Survey Design
# Covers simple random, stratified, and cluster sampling designs

#' Calculate sample size for simple random sampling
#' @param p Expected proportion (default 0.5 for maximum variance)
#' @param margin Margin of error (default 0.05)
#' @param confidence Confidence level (default 0.95)
#' @param population Population size (NULL for infinite)
#' @return Required sample size
sample_size_simple <- function(p = 0.5, margin = 0.05, confidence = 0.95, population = NULL) {
  z <- qnorm(1 - (1 - confidence) / 2)
  n <- (z^2 * p * (1 - p)) / margin^2

  # Finite population correction
  if (!is.null(population)) {
    n <- n / (1 + (n - 1) / population)
  }
  ceiling(n)
}

#' Calculate sample size for stratified sampling
#' @param strata_sizes Vector of stratum population sizes
#' @param strata_proportions Expected proportion per stratum, default 0.5
#' @param margin Margin of error
#' @param confidence Confidence level
#' @param allocation Allocation method: "proportional" or "equal"
#' @return Data frame with stratum-wise sample sizes
sample_size_stratified <- function(strata_sizes, strata_proportions = NULL,
                                     margin = 0.05, confidence = 0.95,
                                     allocation = "proportional") {
  k <- length(strata_sizes)
  if (is.null(strata_proportions)) strata_proportions <- rep(0.5, k)

  N <- sum(strata_sizes)
  z <- qnorm(1 - (1 - confidence) / 2)
  if (length(strata_proportions) != k || any(strata_proportions < 0 | strata_proportions > 1)) {
    stop("sample_size_stratified: give one proportion between 0 and 1 per stratum",
         call. = FALSE)
  }
  if (!allocation %in% c("proportional", "equal")) {
    stop("sample_size_stratified: allocation must be proportional or equal", call. = FALSE)
  }

  # Share of the sample each stratum gets
  share <- if (allocation == "proportional") strata_sizes / N else rep(1 / k, k)

  # Total sample for the margin on the overall proportion. The variance of a
  # stratified estimate is sum(W^2 * p(1-p) / n_h), so both the proportions and
  # the allocation matter: equal allocation needs more interviews than
  # proportional unless the strata are the same size.
  W <- strata_sizes / N
  variance <- strata_proportions * (1 - strata_proportions)
  n_total <- sum(W^2 * variance / share) / ((margin / z)^2 + sum(W * variance) / N)

  n_strata <- pmin(ceiling(n_total * share), strata_sizes)

  data.frame(
    stratum = seq_len(k),
    population = strata_sizes,
    proportion = strata_proportions,
    sample_size = n_strata
  )
}

#' Calculate sample size for a proportion from a cluster sample
#' @param icc Intra-cluster correlation coefficient
#' @param cluster_size Average number of units per cluster
#' @param p Expected proportion
#' @param margin Margin of error
#' @param confidence Confidence level
#' @return List with design effect, required sample size, and clusters needed.
#'   `effective_sample_size` repeats `required_sample_size` for existing code. It
#'   is misnamed: the effective sample size is `simple_sample_size`.
sample_size_cluster <- function(icc = 0.05, cluster_size = 30,
                                  p = 0.5, margin = 0.05, confidence = 0.95) {
  # Design effect
  deff <- 1 + (cluster_size - 1) * icc

  # Simple sample size
  n_simple <- sample_size_simple(p = p, margin = margin, confidence = confidence)

  # Adjusted for clustering
  n_required <- ceiling(n_simple * deff)
  n_clusters <- ceiling(n_required / cluster_size)

  list(
    design_effect = round(deff, 2),
    simple_sample_size = n_simple,
    required_sample_size = n_required,
    effective_sample_size = n_required,
    clusters_needed = n_clusters,
    total_sample = n_clusters * cluster_size,
    icc = icc,
    cluster_size = cluster_size
  )
}

# Example usage
if (sys.nframe() == 0) {
  cat("=== Simple Random Sampling ===\n")
  cat(sprintf("50%% proportion, 5%% margin: n = %d\n", sample_size_simple()))
  cat(sprintf("30%% proportion, 3%% margin: n = %d\n", sample_size_simple(p = 0.3, margin = 0.03)))
  cat(sprintf("With population 10000: n = %d\n", sample_size_simple(population = 10000)))

  cat("\n=== Stratified Sampling ===\n")
  strat <- sample_size_stratified(
    strata_sizes = c(5000, 3000, 2000),
    allocation = "proportional"
  )
  print(strat)

  cat("\n=== Cluster Sampling ===\n")
  cluster <- sample_size_cluster(icc = 0.05, cluster_size = 30)
  cat(sprintf("Design effect: %.2f\n", cluster$design_effect))
  cat(sprintf("Clusters needed: %d\n", cluster$clusters_needed))
  cat(sprintf("Total sample: %d (vs %d simple)\n", cluster$total_sample, cluster$simple_sample_size))
}
