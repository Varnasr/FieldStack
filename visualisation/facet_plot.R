# Faceted plot by category. The figures are made up and describe no real state.
library(dplyr)
library(ggplot2)

df <- tibble(
  state = rep(c("Karnataka", "Bihar", "Kerala"), each = 2),
  type = rep(c("NCD", "Communicable"), times = 3),
  burden = c(320, 180, 410, 390, 210, 120)
)

ggplot(df, aes(x = state, y = burden, fill = type)) +
  geom_col() +
  facet_wrap(~type) +
  labs(title = "Disease burden by type (illustrative figures)", x = "State", y = "DALYs") +
  theme_light()
