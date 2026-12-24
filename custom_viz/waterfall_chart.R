# Waterfall chart with ggplot2
library(ggplot2)

df <- data.frame(
  category = c("Initial", "Increase A", "Decrease B", "Final"),
  value = c(100, 40, -30, 110),
  total = c(TRUE, FALSE, FALSE, TRUE)
)

# Changes start where the running total stood. The first and last bars are totals,
# so they start at zero.
running <- cumsum(ifelse(df$total & seq_along(df$value) > 1, 0, df$value))
df$end <- ifelse(df$total, df$value, running)
df$start <- ifelse(df$total, 0, running - df$value)
stopifnot(df$value[nrow(df)] == running[nrow(df) - 1])

df$position <- seq_len(nrow(df))
df$fill <- ifelse(df$total, "total", ifelse(df$value >= 0, "increase", "decrease"))

print(
  ggplot(df) +
    geom_rect(aes(xmin = position - 0.4, xmax = position + 0.4,
                  ymin = start, ymax = end, fill = fill)) +
    scale_x_continuous(breaks = df$position, labels = df$category) +
    scale_fill_manual(values = c(total = "grey50", increase = "steelblue", decrease = "salmon")) +
    theme_minimal() +
    labs(title = "Waterfall chart", x = NULL, y = "Value", fill = NULL)
)
