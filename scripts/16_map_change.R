library(sf)
library(dplyr)
library(ggplot2)

map_data <- readRDS(
  "test_results/anthromes_2017_2025_map_data.rds"
)

map_change <- map_data %>%
  mutate(
    changed = ifelse(
      anthrome_2017 == anthrome_2025,
      "No change",
      "Changed"
    )
  )

cat("Creating 2017-2025 change map...\n")

p <- ggplot(map_change) +
  geom_sf(
    aes(fill = changed),
    color = NA
  ) +
  scale_fill_manual(
    values = c(
      "No change" = "#E1E1E1",
      "Changed" = "#A80000"
    ),
    name = "Classification"
  ) +
  coord_sf(
    crs = "+proj=eqearth +datum=WGS84"
  ) +
  theme_void() +
  theme(
    legend.position = "right",
    legend.title = element_text(size = 12, face = "bold"),
    legend.text = element_text(size = 9),
    plot.title = element_text(
      size = 18,
      face = "bold",
      hjust = 0.5
    ),
    plot.subtitle = element_text(
      size = 11,
      hjust = 0.5
    )
  ) +
  labs(
    title = "Anthrome Classification Change, 2017-2025",
    subtitle = "HYDE 3.5 on the original Level 12 DGG"
  )

ggsave(
  "figures/anthromes_change_2017_2025.png",
  p,
  width = 14,
  height = 8,
  dpi = 300,
  bg = "white"
)

cat("\nDONE\n")
cat("Saved: figures/anthromes_change_2017_2025.png\n")
