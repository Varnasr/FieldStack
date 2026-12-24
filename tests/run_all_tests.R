library(testthat)

results <- as.data.frame(test_dir("tests", reporter = "summary", stop_on_failure = TRUE))

# The number of checks is written in four documents. Compare them with this run.
# A skipped test means some package is missing, and the count means nothing then.
if (any(results$skipped)) {
  cat("Some tests were skipped, so the counts in the documents were not compared.\n")
} else {
  stated <- function(path, pattern) {
    text <- paste(readLines(path, warn = FALSE), collapse = " ")
    hit <- regmatches(text, regexec(pattern, text))[[1]]
    if (length(hit) != 2) stop("No count found in ", path, call. = FALSE)
    as.integer(hit[2])
  }
  total <- sum(results$nb)
  field <- sum(results$nb[results$file == "test_field_ops.R"])
  found <- c(
    "README.md" = stated("README.md", "testthat, ([0-9]+) checks"),
    "index.html" = stated("index.html", "<b>([0-9]+)</b><span>Tests</span>"),
    "CLAUDE.md" = stated("CLAUDE.md", "run_all_tests[.]R\"\\)\\s+# [0-9]+ files, ([0-9]+) checks"),
    "field_ops/README.md" = stated("field_ops/README.md", "test_field_ops[.]R`, ([0-9]+) checks"))
  want <- c(total, total, total, field)
  if (any(found != want)) {
    stop("The suite has ", total, " checks, ", field, " of them for field_ops. Wrong in: ",
         paste(names(found)[found != want], collapse = ", "), call. = FALSE)
  }
  cat("\n", total, " checks, and the documents say so.\n", sep = "")
}
