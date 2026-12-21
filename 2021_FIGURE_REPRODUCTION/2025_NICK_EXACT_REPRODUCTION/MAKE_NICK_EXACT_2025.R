library(tidyverse)
library(patchwork)
library(magick)

# ============================================================
# 2025 NICK-STYLE REPRODUCTION
# Based directly on Nick Gauthier / Ellis et al. 2021 plotting
# code, using the updated HYDE 3.5 summaries.
# ============================================================

root <- "2021_FIGURE_REPRODUCTION/2025_NICK_EXACT_REPRODUCTION"
data_dir <- file.path(root, "data")
fig_dir <- file.path(root, "figures")
asset_dir <- file.path(root, "assets")

dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------
# Exact Anthrome colors used by the 2021 analysis
# ------------------------------------------------------------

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

# ------------------------------------------------------------
# Nick's ordered time steps
# ------------------------------------------------------------

time_steps_ordered <- c(
  paste0(seq(10000, 1000, -1000), "BC"),
  "0AD",
  paste0(seq(100, 1700, 100), "AD"),
  paste0(seq(1710, 2010, 10), "AD"),
  "2017AD"
)

# ------------------------------------------------------------
# Population curves
# ------------------------------------------------------------

pop_global <- read_csv(
  file.path(data_dir, "HYDE35_POPULATION_CURVE.csv"),
  show_col_types = FALSE
)

pop_region <- read_csv(
  file.path(data_dir, "HYDE35_POPULATION_REGION_CURVES.csv"),
  show_col_types = FALSE
)

pop_biome <- read_csv(
  file.path(data_dir, "HYDE35_POPULATION_BIOME_CURVES.csv"),
  show_col_types = FALSE
)

# ------------------------------------------------------------
# Global HYDE 3.5 summary
# ------------------------------------------------------------

global_raw <- read_csv(
  file.path(
    data_dir,
    "HYDE35_HISTORICAL_ANTHROME_AREA_TIMECOURSES_LONG.csv"
  ),
  show_col_types = FALSE
)

global_summary <- global_raw %>%
  rename(
    time_step = year,
    class = class_name,
    land_area = area_km2
  ) %>%
  mutate(
    time_step = factor(time_step, levels = time_steps_ordered, ordered = TRUE)
  ) %>%
  group_by(time_step, class) %>%
  summarise(
    land_area = sum(land_area, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  mutate(
    year = case_when(
      str_detect(as.character(time_step), "BC$") ~
        -as.numeric(str_remove(as.character(time_step), "BC$")),
      as.character(time_step) == "0AD" ~ 1,
      TRUE ~ as.numeric(str_remove(as.character(time_step), "AD$"))
    ),
    period = case_when(
      year %in% c(seq(-10000, -1000, 1000), 1) ~ "Millennia",
      year %in% seq(100, 1700, 100) ~ "Centuries",
      year %in% c(seq(1710, 2010, 10), 2017) ~ "Decades"
    ),
    period = factor(
      period,
      levels = c("Millennia", "Centuries", "Decades")
    )
  ) %>%
  group_by(time_step) %>%
  mutate(
    percent_land_area = land_area / sum(land_area)
  ) %>%
  ungroup()

# ------------------------------------------------------------
# Population data formatting
# ------------------------------------------------------------

hyde_pop_all <- pop_global %>%
  mutate(
    time_step = factor(year, levels = time_steps_ordered, ordered = TRUE)
  )

hyde_pop_regions <- pop_region %>%
  mutate(
    time_step = factor(year, levels = time_steps_ordered, ordered = TRUE)
  )

hyde_pop_biomes <- pop_biome %>%
  mutate(
    time_step = factor(year, levels = time_steps_ordered, ordered = TRUE)
  )

# ------------------------------------------------------------
# Regional summary
# ------------------------------------------------------------

regional_summary <- read_csv(
  file.path(data_dir, "HYDE35_REGION_SUMMARY.csv"),
  show_col_types = FALSE
) %>%
  mutate(
    time_step = factor(year, levels = time_steps_ordered, ordered = TRUE),
    year_num = case_when(
      str_detect(year, "BC$") ~ -as.numeric(str_remove(year, "BC$")),
      year == "0AD" ~ 1,
      TRUE ~ as.numeric(str_remove(year, "AD$"))
    ),
    period = case_when(
      year_num %in% c(seq(-10000, -1000, 1000), 1) ~ "Millennia",
      year_num %in% seq(100, 1700, 100) ~ "Centuries",
      year_num %in% c(seq(1710, 2010, 10), 2017) ~ "Decades"
    )
  )

# ------------------------------------------------------------
# Biome summary
# ------------------------------------------------------------

biome_summary <- read_csv(
  file.path(data_dir, "HYDE35_BIOME_SUMMARY.csv"),
  show_col_types = FALSE
) %>%
  mutate(
    time_step = factor(year, levels = time_steps_ordered, ordered = TRUE),
    year_num = case_when(
      str_detect(year, "BC$") ~ -as.numeric(str_remove(year, "BC$")),
      year == "0AD" ~ 1,
      TRUE ~ as.numeric(str_remove(year, "AD$"))
    ),
    period = case_when(
      year_num %in% c(seq(-10000, -1000, 1000), 1) ~ "Millennia",
      year_num %in% seq(100, 1700, 100) ~ "Centuries",
      year_num %in% c(seq(1710, 2010, 10), 2017) ~ "Decades"
    )
  )

# ------------------------------------------------------------
# Nick's Figure 1 ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â Global Summary
# ------------------------------------------------------------

global_plot <- global_summary %>%
  filter(!is.na(period)) %>%
  filter(class != "Ice") %>%
  ggplot(aes(time_step, percent_land_area)) +
  geom_col(
    aes(fill = class, color = class),
    position = "fill",
    width = .8,
    linewidth = .1
  ) +
  geom_hline(
    yintercept = .5,
    linetype = 2,
    color = "black",
    alpha = .25
  ) +
  geom_line(
    data = hyde_pop_all,
    aes(y = pop_percent, group = 1),
    color = "darkred",
    linetype = 1,
    linewidth = .8
  ) +
  scale_fill_manual(values = anthrome_colors, name = "Anthrome") +
  scale_color_manual(values = anthrome_colors, name = "Anthrome") +
  facet_grid(~period, scales = "free_x", space = "free") +
  theme_classic() +
  scale_y_continuous(
    expand = c(.01, .01),
    labels = scales::percent_format(accuracy = 1),
    n.breaks = 3
  ) +
  scale_x_discrete(
    breaks = c(
      "8000BC", "0AD", "800AD", "1700AD",
      "1800AD", "1900AD", "2000AD"
    ),
    labels = c(
      "8000\u0299\u1d04\u1d07", "1\u1d04\u1d07", "800\u1d04\u1d07",
      "1700\u1d04\u1d07", "1800\u1d04\u1d07", "1900\u1d04\u1d07", "2000\u1d04\u1d07"
    )
  ) +
  labs(
    x = "Year",
    y = "Percent land area"
  ) +
  theme(
    legend.position = "none",
    strip.text.x = element_text(hjust = 0),
    panel.spacing.x = unit(.1, "lines"),
    strip.background = element_blank(),
    axis.line.y = element_blank(),
    axis.text = element_text(size = rel(.7)),
    panel.border = element_rect(
      colour = "grey20",
      fill = NA,
      linewidth = 1
    )
  )

ggsave(
  file.path(fig_dir, "Figure_1_Global.png"),
  global_plot,
  width = 14,
  height = 3.5,
  dpi = 300,
  bg = "white"
)

# ------------------------------------------------------------
# Exact Nick legend object
# ------------------------------------------------------------

legend_long <- image_ggplot <- function(image, interpolate = FALSE) {
  info <- magick::image_info(image)

  ggplot(
    data.frame(x = 0, y = 0),
    aes(x, y)
  ) +
    geom_blank() +
    theme_void() +
    coord_fixed(
      expand = FALSE,
      xlim = c(0, info$width),
      ylim = c(0, info$height)
    ) +
    annotation_raster(
      image,
      0,
      info$width,
      info$height,
      0,
      interpolate = interpolate
    ) +
    NULL
}

legend_long <- legend_long(
  magick::image_read(
    file.path(
      asset_dir,
      "anthromes_legend_4_vertical_2021_01_18.png"
    )
  )
)

# ------------------------------------------------------------
# Nick's Figure 2 ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â Regional Summary
# ------------------------------------------------------------

region_plot <- regional_summary %>%
  filter(!is.na(region)) %>%
  filter(!is.na(period)) %>%
  ggplot(aes(time_step, percent_land_area)) +
  geom_col(
    aes(fill = class, color = class),
    width = .8,
    linewidth = .1
  ) +
  geom_vline(
    xintercept = c("0AD", "1700AD"),
    color = "black",
    alpha = .5
  ) +
  geom_hline(
    yintercept = .5,
    linetype = 2,
    color = "black",
    alpha = .25
  ) +
  geom_line(
    data = hyde_pop_regions,
    aes(y = pop_percent, group = 1),
    color = "darkred",
    linetype = 1,
    linewidth = .7
  ) +
  facet_wrap(~region, ncol = 2) +
  scale_fill_manual(values = anthrome_colors) +
  scale_color_manual(values = anthrome_colors) +
  theme_classic() +
  scale_y_continuous(
    expand = c(.01, .01),
    labels = scales::percent_format(accuracy = 1),
    n.breaks = 3
  ) +
  scale_x_discrete(
    breaks = c(
      "8000BC", "0AD", "800AD", "1700AD",
      "1800AD", "1900AD", "2000AD"
    ),
    labels = c(
      "8000\u0299\u1d04\u1d07", "1\u1d04\u1d07", "800\u1d04\u1d07",
      "1700\u1d04\u1d07", "1800\u1d04\u1d07", "1900\u1d04\u1d07", "2000\u1d04\u1d07"
    )
  ) +
  labs(
    x = "Year",
    y = "Percent land area"
  ) +
  theme(
    legend.position = "none",
    strip.text.x = element_text(hjust = 0),
    panel.spacing.x = unit(.7, "lines"),
    strip.background = element_blank(),
    axis.line.y = element_blank(),
    axis.text = element_text(size = rel(.7)),
    panel.border = element_rect(
      colour = "grey20",
      fill = NA,
      linewidth = 1
    )
  )

fig2 <- region_plot +
  legend_long +
  plot_layout(widths = c(3, 1))

ggsave(
  file.path(fig_dir, "Figure_2_Regional.png"),
  fig2,
  width = 9,
  height = 8,
  dpi = 300,
  bg = "white"
)

# ------------------------------------------------------------
# Nick's Figure 3 ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â Biome Summary
# ------------------------------------------------------------

biome_plot <- biome_summary %>%
  filter(!is.na(period)) %>%
  filter(class != "NODATA", class != "Ice", biome != "Ice, snow") %>%
  ggplot(aes(time_step, percent_land_area)) +
  geom_col(
    aes(fill = class, color = class),
    width = .8,
    linewidth = .1
  ) +
  geom_vline(
    xintercept = c("0AD", "1700AD"),
    color = "black",
    alpha = .5
  ) +
  geom_hline(
    yintercept = .5,
    linetype = 2,
    color = "black",
    alpha = .25
  ) +
  geom_line(
    data = hyde_pop_biomes,
    aes(y = pop_percent, group = 1),
    color = "darkred",
    linetype = 1
  ) +
  facet_wrap(~biome, ncol = 2, dir = "v") +
  scale_fill_manual(
    values = anthrome_colors,
    name = "Anthrome"
  ) +
  scale_color_manual(
    values = anthrome_colors,
    name = "Anthrome"
  ) +
  theme_classic() +
  scale_y_continuous(
    expand = c(.01, .01),
    labels = scales::percent_format(accuracy = 1),
    n.breaks = 3
  ) +
  scale_x_discrete(
    breaks = c(
      "8000BC", "0AD", "800AD", "1700AD",
      "1800AD", "1900AD", "2000AD"
    ),
    labels = c(
      "8000\u0299\u1d04\u1d07", "1\u1d04\u1d07", "800\u1d04\u1d07",
      "1700\u1d04\u1d07", "1800\u1d04\u1d07", "1900\u1d04\u1d07", "2000\u1d04\u1d07"
    )
  ) +  labs(
    x = "Year",
    y = "Percent land surface"
  ) +
  theme(
    legend.position = "none",
    strip.text.x = element_text(hjust = 0),
    panel.spacing.x = unit(.7, "lines"),
    strip.background = element_blank(),
    axis.line.y = element_blank(),
    axis.text = element_text(size = rel(.7)),
    panel.border = element_rect(
      colour = "grey20",
      fill = NA,
      linewidth = 1
    )
  )

fig3 <- biome_plot +
  legend_long +
  plot_layout(widths = c(3, 1))

ggsave(
  file.path(fig_dir, "Figure_3_Biome.png"),
  fig3,
  width = 9,
  height = 8,
  dpi = 300,
  bg = "white"
)

cat("\nFIGURE 1 COMPLETE\n")
cat("FIGURE 2 COMPLETE\n")
cat("FIGURE 3 COMPLETE\n")
cat("\n2025 NICK-STYLE REPRODUCTION COMPLETE\n")