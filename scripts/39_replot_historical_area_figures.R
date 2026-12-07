library(dplyr)
library(ggplot2)
library(readr)

# Always run from project root
setwd('C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025')

# ============================================================
# PATHS
# ============================================================

input_file <- "test_results/historical_anthrome_area_timecourses/HYDE35_HISTORICAL_ANTHROME_AREA_TIMECOURSES_LONG.csv"

output_dir <- "figures/historical_anthrome_area_timecourses"

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# ============================================================
# STANDARD ANTHROME COLORS
# Ellis et al. 2021
# ============================================================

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

# ============================================================
# READ EXISTING DATA
# ============================================================

area_data <- read_csv(input_file, show_col_types = FALSE)

# ============================================================
# CONVERT TIME SLICE TO NUMERIC YEAR
# ============================================================

year_to_numeric <- function(x) {
  out <- numeric(length(x))

  bc <- grepl("BC$", x)
  ad <- grepl("AD$", x)

  out[bc] <- -as.numeric(sub("BC$", "", x[bc]))
  out[ad & x != "0AD"] <- as.numeric(sub("AD$", "", x[ad & x != "0AD"]))
  out[x == "0AD"] <- 0

  out
}

area_data <- area_data %>%
  mutate(
    year_numeric = year_to_numeric(year),
    class_name = factor(
      class_name,
      levels = names(anthrome_colors)
    )
  )

# ============================================================
# PUBLICATION-READABLE X-AXIS
# ============================================================


x_breaks <- c(
  -10000,
  -5000,
  -2000,
  -1000,
  0,
  500,
  1000,
  1500,
  2017
)

x_labels <- c(
  "10000 BC",
  "5000 BC",
  "2000 BC",
  "1000 BC",
  "0",
  "500",
  "1000",
  "1500",
  "2017"
)
# ============================================================
# FIGURE 1 — ALL 20 ANTHROMES
# ============================================================

cat("Creating Figure 1...\n")

p1 <- ggplot(
  area_data,
  aes(
    x = year_numeric,
    y = area_km2,
    color = class_name,
    group = class_name
  )
) +
  geom_line(linewidth = 0.9, na.rm = TRUE) +
  scale_color_manual(
    values = anthrome_colors,
    drop = FALSE
  ) +
  scale_x_continuous(
    breaks = x_breaks,
    labels = x_labels,
    expand = expansion(mult = c(0.01, 0.02))
  ) +
  scale_y_continuous(
    labels = scales::label_scientific()
  ) +
  labs(
    title = "Historical Anthrome Land Area",
    subtitle = "HYDE 3.5 — Global Level 12 DGG",
    x = "Time slice",
    y = "Area (km²)",
    color = "Anthrome"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold", size = 18),
    plot.subtitle = element_text(size = 12),
    axis.text.x = element_text(
      angle = 45,
      hjust = 1,
      size = 9
    ),
plot.margin = margin(10, 20, 30, 10),    axis.title = element_text(face = "bold"),
    legend.position = "right",
    legend.text = element_text(size = 9),
    legend.title = element_text(face = "bold"),
    panel.grid.minor.x = element_blank()
  )

ggsave(
  file.path(output_dir, "HYDE35_ALL_ANTHROMES_HISTORICAL_AREA_v2.png"),
  p1,
  width = 16,
  height = 9,
  dpi = 300
)

# ============================================================
# FIGURE 2 — HUMAN-DOMINATED ANTHROMES
# ============================================================

human_classes <- c(
  "Urban",
  "Mixed settlements",
  "Rice villages",
  "Irrigated villages",
  "Rainfed villages",
  "Pastoral villages",
  "Residential irrigated croplands",
  "Residential rainfed croplands",
  "Populated croplands",
  "Remote croplands",
  "Residential rangelands",
  "Populated rangelands",
  "Remote rangelands",
  "Residential woodlands",
  "Populated woodlands",
  "Remote woodlands",
  "Inhabited drylands"
)

human_data <- area_data %>%
  filter(class_name %in% human_classes) %>%
  mutate(
    class_name = factor(
      class_name,
      levels = human_classes
    )
  )

cat("Creating Figure 2...\n")

p2 <- ggplot(
  human_data,
  aes(
    x = year_numeric,
    y = area_km2,
    color = class_name,
    group = class_name
  )
) +
  geom_line(linewidth = 0.9, na.rm = TRUE) +
  scale_color_manual(
    values = anthrome_colors[human_classes],
    drop = FALSE
  ) +
  scale_x_continuous(
    breaks = x_breaks,
    labels = x_labels,
    expand = expansion(mult = c(0.01, 0.02))
  ) +
  scale_y_continuous(
    labels = scales::label_scientific()
  ) +
  labs(
    title = "Historical Human-Dominated Anthrome Area",
    subtitle = "HYDE 3.5 — Global Level 12 DGG",
    x = "Time slice",
    y = "Area (km²)",
    color = "Anthrome"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold", size = 18),
    plot.subtitle = element_text(size = 12),
    axis.text.x = element_text(
  	angle = 45,
  	hjust = 1,
  	size = 9
    ),
plot.margin = margin(10, 20, 30, 10),
    axis.title = element_text(face = "bold"),
    legend.position = "right",
    legend.text = element_text(size = 9),
    legend.title = element_text(face = "bold"),
    panel.grid.minor.x = element_blank()
  )

ggsave(
  file.path(output_dir, "HYDE35_HUMAN_DOMINATED_ANTHROMES_HISTORICAL_AREA_v2.png"),
  p2,
  width = 16,
  height = 9,
  dpi = 300
)

# ============================================================
# FIGURE 3 — MAJOR ENVIRONMENT GROUPS
# ============================================================

group_data <- area_data %>%
  mutate(
    group = case_when(
      anthrome %in% c(11, 12, 21, 22, 23, 24) ~ "Settlements",
      anthrome %in% c(31, 32, 33, 34) ~ "Croplands",
      anthrome %in% c(41, 42, 43) ~ "Rangelands",
      anthrome %in% c(51, 52, 53, 61) ~ "Woodlands",
      anthrome %in% c(54, 62) ~ "Drylands",
      anthrome == 63 ~ "Ice",
      TRUE ~ NA_character_
    )
  ) %>%
  filter(!is.na(group)) %>%
  group_by(year, year_numeric, group) %>%
  summarise(
    area_km2 = sum(area_km2, na.rm = TRUE),
    .groups = "drop"
  )

group_colors <- c(
  "Croplands" = "#E86A5B",
  "Drylands" = "#C8A500",
  "Ice" = "#00A878",
  "Rangelands" = "#00AFC1",
  "Settlements" = "#4F83CC",
  "Woodlands" = "#E84FCF"
)

group_data$group <- factor(
  group_data$group,
  levels = names(group_colors)
)

cat("Creating Figure 3...\n")

p3 <- ggplot(
  group_data,
  aes(
    x = year_numeric,
    y = area_km2,
    color = group,
    group = group
  )
) +
  geom_line(linewidth = 1.2, na.rm = TRUE) +
  scale_color_manual(values = group_colors) +
  scale_x_continuous(
    breaks = x_breaks,
    labels = x_labels,
    expand = expansion(mult = c(0.01, 0.02))
  ) +
  scale_y_continuous(
    labels = scales::label_scientific()
  ) +
  labs(
    title = "Historical Anthrome Area by Major Environment Group",
    subtitle = "HYDE 3.5 — Global Level 12 DGG",
    x = "Time slice",
    y = "Area (km²)",
    color = "Group"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    plot.title = element_text(face = "bold", size = 18),
    plot.subtitle = element_text(size = 12),
    axis.text.x = element_text(
      angle = 45,
      hjust = 1,
      size = 10
    ),
    axis.title = element_text(face = "bold"),
    legend.position = "right",
    legend.text = element_text(size = 10),
    legend.title = element_text(face = "bold"),
    panel.grid.minor.x = element_blank()
  )

ggsave(
  file.path(output_dir, "HYDE35_MAJOR_ANTHROME_GROUPS_HISTORICAL_AREA_v2.png"),
  p3,
  width = 16,
  height = 9,
  dpi = 300
)

# ============================================================
# SUMMARY
# ============================================================

cat("\n============================================\n")
cat("RE-PLOTTING COMPLETE\n")
cat("============================================\n")
cat("Time slices:", length(unique(area_data$year)), "\n")
cat("Anthrome classes:", length(unique(area_data$anthrome)), "\n")
cat("\nNew figures:\n")
cat(file.path(output_dir, "HYDE35_ALL_ANTHROMES_HISTORICAL_AREA_v2.png"), "\n")
cat(file.path(output_dir, "HYDE35_HUMAN_DOMINATED_ANTHROMES_HISTORICAL_AREA_v2.png"), "\n")
cat(file.path(output_dir, "HYDE35_MAJOR_ANTHROME_GROUPS_HISTORICAL_AREA_v2.png"), "\n")
cat("============================================\n")

