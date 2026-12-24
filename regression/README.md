# Regression scripts

- `logistic_model.R`: a logistic model on simulated data, with odds ratios
- `interaction_model.R`: an interaction between two continuous variables
- `multicollinearity_check.R`: variance inflation factors, with the `car` package

None of these uses survey weights. For a weighted survey, build the design with
`survey_tools/survey_summary.R` and fit with `survey::svyglm`.
