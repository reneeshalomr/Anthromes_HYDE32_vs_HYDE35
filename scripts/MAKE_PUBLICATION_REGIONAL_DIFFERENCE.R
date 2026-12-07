library(ggplot2)
library(dplyr)
library(readr)

data <- read_csv(
  "test_results/named_region_potveg_analysis/ALL_75_NAMED_REGIONAL_COMPARISON.csv",
  show_col_types = FALSE
)

data$year <- factor(data$year, levels = unique(data$year))

breaks <- levels(data$year)[
  unique(c(
    seq(1, length(levels(data$year)), by = 8),
    length(levels(data$year))
  ))
]

p <- ggplot(
  data,
  aes(
    x = year,
    y = difference_percent,
    group = 1
  )
) +
  geom_line(linewidth = 0.8) +
  facet_wrap(
    ~ region_label,
    ncol = 2
  ) +
  scale_x_discrete(
    breaks = breaks
  ) +
  scale_y_continuous(
    limits = c(0, 35),
    breaks = seq(0, 35, 5)
  ) +
  labs(
    title = "HYDE 3.2 vs HYDE 3.5 Difference by Region",
    subtitle = "Classification disagreement across 75 historical time slices",
    x = "Historical time slice",
    y = "Different cells (%)"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    axis.text.x = element_text(
      angle = 45,
      hjust = 1,
      size = 8
    ),
    strip.text = element_text(
      face = "bold",
      size = 11
    ),
    plot.title = element_text(
      face = "bold",
      size = 17
    ),
    plot.subtitle = element_text(
      size = 11
    )
  )

out <- "FINAL_FOR_ERLE/HYDE32_vs_HYDE35_FULL_HISTORICAL/FIGURES/NAMED_REGIONS_HISTORICAL_DIFFERENCE_PUBLICATION.png"

dir.create(
  dirname(out),
  recursive = TRUE,
  showWarnings = FALSE
)

ggsave(
  out,
  p,
  width = 14,
  height = 10,
  dpi = 400,
  bg = "white"
)

cat("Publication regional figure created successfully.\n")
