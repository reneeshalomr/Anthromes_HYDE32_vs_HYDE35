library(tidyverse)

b <- read_csv(
  "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025/FINAL_FOR_ERLE/DATA_SUMMARIES/temp_biome_summary.csv",
  show_col_types = FALSE
)

b$year <- factor(b$year, levels = unique(b$year))

p <- ggplot(b, aes(year, percent_land_area, fill = class)) +
  geom_col() +
  facet_wrap(~biome, ncol = 3) +
  scale_y_continuous(labels = scales::percent) +
  labs(
    title = "Anthrome area through time - HYDE 3.5",
    subtitle = "Biome view",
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
  "figures/Figure_3_Biome_UPDATED_2025_FINAL.png",
  p,
  width = 14,
  height = 12,
  dpi = 300
)

cat("FINAL FIGURE 3 COMPLETE\n")
