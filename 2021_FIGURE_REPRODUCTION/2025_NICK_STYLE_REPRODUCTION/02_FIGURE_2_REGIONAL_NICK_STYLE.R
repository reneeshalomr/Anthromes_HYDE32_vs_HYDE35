library(tidyverse)
library(patchwork)
library(magick)

summary_file <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025/FINAL_FOR_ERLE/DATA_SUMMARIES/temp_region_summary.csv"
pop_file <- "data/HYDE35_POPULATION_REGION_CURVES.csv"
legend_file <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Original_compendium/dataverse_files/anthromes/analysis/figures/anthromes_legend_4_vertical_2021_01_18.png"

out_dir <- "figures"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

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

time_steps <- c(
  paste0(seq(10000, 1000, -1000), "BC"),
  paste0(seq(0, 1600, 100), "AD"),
  paste0(seq(1700, 2010, 10), "AD"),
  "2017AD"
)

r <- read_csv(
  summary_file,
  show_col_types = FALSE
)

if ("region" %in% names(r) && is.numeric(r$region)) {

  names_map <- c(
    "1" = "Eurasia",
    "2" = "Latin America and Caribbean",
    "3" = "Near East",
    "4" = "Africa",
    "5" = "Asia",
    "6" = "Europe",
    "7" = "North America",
    "8" = "Oceania"
  )

  r$region_name <- unname(
    names_map[as.character(r$region)]
  )

} else if ("region_name" %in% names(r)) {

  r$region_name <- as.character(r$region_name)

} else {

  stop("No region field found.")

}

r <- r %>%
  mutate(
    year = as.character(year),
    class = as.character(class),
    time_step = factor(
      year,
      levels = time_steps
    ),
    region_name = factor(
      region_name,
      levels = c(
        "Africa",
        "Asia",
        "Eurasia",
        "Europe",
        "Latin America and Caribbean",
        "Near East",
        "North America",
        "Oceania"
      )
    )
  ) %>%
  filter(
    !is.na(time_step),
    class != "Ice"
  )

pop <- read_csv(
  pop_file,
  show_col_types = FALSE
) %>%
  mutate(
    year = factor(
      as.character(year),
      levels = time_steps
    ),
    region_name = factor(
      as.character(region_name),
      levels = c(
        "Africa",
        "Asia",
        "Eurasia",
        "Europe",
        "Latin America and Caribbean",
        "Near East",
        "North America",
        "Oceania"
      )
    )
  )

region_plot <- ggplot(
  r,
  aes(time_step, percent_land_area)
) +

  geom_col(
    aes(fill = class, color = class),
    width = .8,
    linewidth = .1
  ) +

  geom_vline(
    xintercept = c(
      which(time_steps == "0AD"),
      which(time_steps == "1700AD")
    ),
    color = "black",
    alpha = .5
  ) +

  geom_hline(
    yintercept = .5,
    linetype = 2,
    color = "black",
    alpha = .25
  ) +

  # Population curve:
  # population data uses "year", not "time_step"
  geom_line(
    data = pop,
    aes(
      x = year,
      y = pop_percent,
      group = 1
    ),
    color = "darkred",
    linewidth = .7,
    inherit.aes = FALSE
  ) +

  facet_wrap(
    ~region_name,
    ncol = 2
  ) +

  scale_fill_manual(
    values = anthrome_colors
  ) +

  scale_color_manual(
    values = anthrome_colors
  ) +

  theme_classic() +

  scale_y_continuous(
    expand = c(.01, .01),
    labels = scales::percent_format(accuracy = 1),
    n.breaks = 3
  ) +

  scale_x_discrete(
    breaks = c(
      "8000BC",
      "0AD",
      "800AD",
      "1700AD",
      "1800AD",
      "1900AD",
      "2000AD"
    ),
    labels = c(
      "8000 BCE",
      "1 CE",
      "800 CE",
      "1700 CE",
      "1800 CE",
      "1900 CE",
      "2000 CE"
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

if (file.exists(legend_file)) {

  legend_long <- image_ggplot(
    image_read(legend_file)
  )

  fig2 <- region_plot +
    legend_long +
    plot_layout(widths = c(3, 1))

} else {

  fig2 <- region_plot +
    guides(
      fill = guide_legend(ncol = 1)
    ) +
    theme(
      legend.position = "right"
    )

  warning(
    "Original Nick legend image not found; native legend used."
  )
}

ggsave(
  file.path(
    out_dir,
    "Figure_2_Regional_UPDATED_2025_NICK_STYLE.png"
  ),
  fig2,
  width = 9,
  height = 8,
  dpi = 600,
  bg = "white"
)

cat("Figure 2 complete.\n")