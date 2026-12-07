library(dplyr)
library(ggplot2)
library(tidyr)

summary_data <- read.csv(
  "test_results/anthrome_class_summary_2017_2025.csv"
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

anthrome_colors <- c(
  "Urban" = "#A80000",
  "Mixed settlements" = "#FF0000",
  "Rice villages" = "#0070FF",
  "Irrigated villages" = "#00A9E6",
  "Rainfed villages" = "#A900E6",
  "Pastoral villages" = "#FF73DF",
  "Residential irrigated croplands" = "#00FFC5",
  "Residential rainfed croplands" = "#E6E600",
  "Populated croplands" = "#FFFF73",
  "Remote croplands" = "#FFFFBE",
  "Residential rangelands" = "#E69800",
  "Populated rangelands" = "#FFD37F",
  "Remote rangelands" = "#FFEBAF",
  "Residential woodlands" = "#38A800",
  "Populated woodlands" = "#A5F57A",
  "Remote woodlands" = "#D3FFB2",
  "Inhabited drylands" = "#D9BD75",
  "Wild woodlands" = "#DAF2EA",
  "Wild drylands" = "#E1E1E1",
  "Ice" = "#FAFFFF"
)

plot_data <- summary_data %>%
  mutate(
    class_code = as.character(anthrome),
    class_name = anthrome_labels[class_code]
  ) %>%
  select(class_code, class_name, cells_2017, cells_2025) %>%
  pivot_longer(
    cols = c(cells_2017, cells_2025),
    names_to = "year",
    values_to = "cells"
  ) %>%
  mutate(
    year = recode(
      year,
      cells_2017 = "2017",
      cells_2025 = "2025"
    ),
    class_name = factor(
      class_name,
      levels = rev(anthrome_labels)
    )
  )

cat("Creating class distribution chart...\n")

p <- ggplot(
  plot_data,
  aes(
    x = cells,
    y = class_name,
    fill = class_name
  )
) +
  geom_col(
    position = position_dodge(width = 0.8),
    width = 0.7
  ) +
  facet_wrap(
    ~year,
    ncol = 2
  ) +
  scale_fill_manual(
    values = anthrome_colors,
    guide = "none"
  ) +
  labs(
    title = "Anthrome Class Distribution, 2017 vs. 2025",
    subtitle = "HYDE 3.5 on the original Level 12 DGG",
    x = "Number of DGG cells",
    y = NULL
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(
      size = 18,
      face = "bold",
      hjust = 0.5
    ),
    plot.subtitle = element_text(
      size = 11,
      hjust = 0.5
    ),
    strip.text = element_text(
      size = 13,
      face = "bold"
    ),
    axis.text.y = element_text(size = 11),
    axis.text.x = element_text(size = 11),
    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank()
  )

ggsave(
  "figures/anthrome_class_distribution_2017_2025.png",
  p,
  width = 16,
  height = 13,
  dpi = 300,
  bg = "white"
)

cat("\nDONE\n")
cat("Saved: figures/anthrome_class_distribution_2017_2025.png\n")
