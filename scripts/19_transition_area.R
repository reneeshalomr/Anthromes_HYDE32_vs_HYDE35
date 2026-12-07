library(dplyr)
library(ggplot2)

transition_data <- read.csv(
  "test_results/anthrome_transition_area_2017_2025.csv"
)

anthrome_labels <- c(
  "11" = "Urban",
  "12" = "Mixed settlements",
  "21" = "Rice villages",
  "22" = "Irrigated villages",
  "23" = "Rainfed villages",
  "24" = "Pastoral villages",
  "31" = "Residential irrigated croplands",
  "32" = "Residential rainfed croplands",
  "33" = "Populated croplands",
  "34" = "Remote croplands",
  "41" = "Residential rangelands",
  "42" = "Populated rangelands",
  "43" = "Remote rangelands",
  "51" = "Residential woodlands",
  "52" = "Populated woodlands",
  "53" = "Remote woodlands",
  "54" = "Inhabited drylands",
  "61" = "Wild woodlands",
  "62" = "Wild drylands",
  "63" = "Ice"
)

plot_data <- transition_data %>%
  mutate(
    from = anthrome_labels[as.character(anthrome_2017)],
    to = anthrome_labels[as.character(anthrome_2025)],
    transition = paste0(from, " -> ", to)
  ) %>%
  arrange(desc(area_km2)) %>%
  slice_head(n = 30) %>%
  mutate(
    transition = factor(
      transition,
      levels = rev(transition)
    )
  )

cat("Creating transition-area chart...\n")

p <- ggplot(
  plot_data,
  aes(
    x = area_km2,
    y = transition
  )
) +
  geom_col() +
  labs(
    title = "Largest Anthrome Transitions, 2017-2025",
    subtitle = "Top 30 transitions by land area",
    x = "Land area (km²)",
    y = NULL
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(
      size = 20,
      face = "bold",
      hjust = 0.5
    ),
    plot.subtitle = element_text(
      size = 13,
      hjust = 0.5
    ),
    axis.text.y = element_text(size = 11),
    axis.text.x = element_text(size = 11),
    axis.title.x = element_text(
      size = 13,
      face = "bold"
    ),
    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank(),
    plot.margin = margin(15, 20, 15, 15)
  )

ggsave(
  "figures/anthrome_transition_area_2017_2025.png",
  p,
  width = 16,
  height = 14,
  dpi = 300,
  bg = "white"
)

cat("\nDONE\n")
cat("Saved: figures/anthrome_transition_area_2017_2025.png\n")
