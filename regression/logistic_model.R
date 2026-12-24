# Logistic regression example: hospitalisation, on simulated data
#
# The data are drawn with known coefficients so the fit can be checked against
# them. A handful of rows will not do: if one variable separates the outcomes
# perfectly, the estimates run off to infinity and glm() only warns.
set.seed(42)
n <- 1000
data <- data.frame(age = runif(n, 20, 80), has_comorbidity = rbinom(n, 1, 0.3))
data$hospitalized <- rbinom(n, 1, plogis(-4 + 0.05 * data$age + 1 * data$has_comorbidity))

model <- glm(hospitalized ~ age + has_comorbidity, data = data, family = binomial)
print(summary(model))

# Odds ratios with 95 per cent intervals. The true values are 1.05 and 2.72.
print(round(exp(cbind(odds_ratio = coef(model), confint.default(model))), 2))
