library(tidyverse)

r <- read_csv(
  "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025/FINAL_FOR_ERLE/DATA_SUMMARIES/temp_region_summary.csv",
  show_col_types = FALSE
)

region_names <- c(
  "Eurasia",
  "Latin America and Caribbean",
  "Near East",
  "Africa",
  "Asia",
  "Europe",
  "North America",
  "Oceania"
)

r$region <- factor(
  r$region,
  levels = 1:8,
  labels = region_names
)

p <- ggplot(r, aes(year, percent_land_area, fill = class)) +
  geom_col() +
  facet_wrap(~region, ncol = 2) +
  scale_y_continuous(labels = scales::percent) +
  labs(
    title = "Anthrome area through time - HYDE 3.5",
    subtitle = "Regional view",
    x = NULL,
    y = "Percent land area",
    fill = "Anthrome"
  ) +
  theme_minimal(base_size = 10) +
  theme(
    axis.text.x = element_blank(),
    axis.ticks.x = element_blank(),
    axis.title.x = element_blank(),
    panel.grid.minor = element_blank()
  )

ggsave(
  "figures/Figure_2_Regional_UPDATED_2025_FINAL.png",
  p,
  width = 14,
  height = 10,
  dpi = 300
)

cat("FIGURE 2 FIXED\n")
