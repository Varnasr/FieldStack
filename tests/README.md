# Tests

testthat files, run by `.github/workflows/tests.yml` on every pull request and
every push to main.

```r
source("tests/run_all_tests.R")
```

The runner exits non-zero on any failure. After a full run it compares the number
of checks with the number written in the documents and fails if they differ.

| File | What it covers |
| --- | --- |
| `test_field_ops.R` | Every field check, in both directions: it fires on the case it exists for and stays quiet on a similar honest one |
| `test_survey_design_tools.R` | Sample size against worked formulas; weights and design objects against the `survey` package |
| `test_dhs_stunting.R` | The DHS worked example, on data built in the test |
| `test_survey_summary.R` | Design objects and weighted descriptives |
| `test_demo_scripts.R` | Each demonstration script runs, and the notebooks point at files that exist |
| `test_climate_index.R`, `test_education_outcomes.R`, `test_health_access_index.R`, `test_mel_reshape.R` | The functions in `scripts/` |

testthat sets the working directory to this folder, so every test finds files with
`fs_path()` from `helper-paths.R`.

No real survey microdata is used. The DHS licence does not permit redistribution.
