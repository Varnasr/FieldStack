# Multi-year SROI example
# Benefits and costs both arrive over five years, so both are discounted.
# Discounting the benefits alone understates the ratio.
years <- 1:5
benefits <- c(50000, 60000, 65000, 70000, 75000)
costs <- rep(100000, 5)
discount_rate <- 0.08

present_value <- function(x, rate, t) sum(x / (1 + rate)^t)

pv_benefits <- present_value(benefits, discount_rate, years)
pv_costs <- present_value(costs, discount_rate, years)
sroi <- pv_benefits / pv_costs
cat("Discounted SROI:", round(sroi, 2), "\n")
