library(ggplot2)
library(ggalluvial)
library(dplyr)
library(readr)
library(scales)

dat <- read_csv("test_results/2017_Sankey_TOP10_PLUS_OTHER.csv", show_col_types = FALSE)

dat <- dat %>%
  mutate(
    from = old_name,
    to = new_name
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
  "Ice" = "#FAFFFF",
  "Other transitions" = "#BDBDBD"
)

p <- ggplot(
  dat,
  aes(
    axis1 = from,
    axis2 = to,
    y = area
  )
) +
  geom_alluvium(
    aes(fill = from),
    alpha = 0.75,
    width = 0.18
  ) +
  geom_stratum(
    width = 0.18,
    fill = "grey95",
    color = "grey25"
  ) +
  geom_text(
    stat = "stratum",
    aes(label = after_stat(stratum)),
    size = 3
  ) +
  scale_fill_manual(
    values = anthrome_colors,
    na.value = "#BDBDBD"
  ) +
  scale_x_discrete(
    limits = c("HYDE 3.2", "HYDE 3.5"),
    expand = c(0.08, 0.08)
  ) +
  scale_y_continuous(
    labels = label_comma(),
    expand = c(0, 0)
  ) +
  labs(
    title = "HYDE 3.2 to HYDE 3.5 Anthrome Transitions, 2017",
    subtitle = "Top 10 transitions by land area; remaining transitions grouped as Other",
    x = NULL,
    y = "Land area (km²)"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    panel.grid = element_blank(),
    axis.text.x = element_text(face = "bold", size = 12),
    axis.text.y = element_text(size = 10),
    plot.title = element_text(face = "bold", size = 16),
    plot.subtitle = element_text(size = 11),
    legend.position = "none"
  )

outdir <- "FINAL_FOR_ERLE/2025_COMPARISON/FIGURES"
dir.create(outdir, recursive = TRUE, showWarnings = FALSE)

ggsave(
  file.path(outdir, "2017_HYDE32_HYDE35_Sankey_TOP10.png"),
  p,
  width = 12,
  height = 8,
  dpi = 400,
  bg = "white"
)

cat("Sankey created successfully.\n")
