# ============================================================
# 38_historical_anthrome_area_timecourses.R
# HYDE 3.5 Historical Anthrome Area Time Courses
# CORRECTED VERSION
# ============================================================

library(dplyr)
library(tidyr)
library(ggplot2)
library(readr)

# ------------------------------------------------------------
# Paths
# ------------------------------------------------------------

input_dir <- "test_results"
output_dir <- "test_results/historical_anthrome_area_timecourses"
figure_dir <- "figures/historical_anthrome_area_timecourses"

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(figure_dir, recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------
# Standard Anthrome names
# ------------------------------------------------------------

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

# ------------------------------------------------------------
# Standard Anthrome colors
# Ellis et al. standard palette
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
# Find historical HYDE 3.5 RDS files
# Exclude 2025
# ------------------------------------------------------------

files <- list.files(
  input_dir,
  pattern = "^hyde35_.*_anthromes\\.rds$",
  full.names = TRUE
)

files <- files[!basename(files) %in% c("hyde35_2000_anthromes.rds", "hyde35_2025AD_anthromes.rds")]

cat("Historical files found:", length(files), "\n")

if (length(files) != 75) {
  stop(
    paste0(
      "Expected 75 historical files, found ",
      length(files),
      "."
    )
  )
}

# ------------------------------------------------------------
# Extract year label
# ------------------------------------------------------------

get_year <- function(path) {

  x <- basename(path)

  x <- sub(
    "^hyde35_",
    "",
    x
  )

  x <- sub(
    "_anthromes\\.rds$",
    "",
    x
  )

  x
}

# ------------------------------------------------------------
# Create chronological numeric ordering
#
# BC years are negative.
# 0AD = 0
# AD years are positive.
# ------------------------------------------------------------

year_to_numeric <- function(x) {
  out <- numeric(length(x))

  bc <- grepl("BC$", x)
  ad <- grepl("AD$", x)

  out[bc] <- -as.numeric(sub("BC$", "", x[bc]))
  out[ad & x != "0AD"] <- as.numeric(sub("AD$", "", x[ad & x != "0AD"]))
  out[x == "0AD"] <- 0

  out
}
# ------------------------------------------------------------
# Process each time slice
# ------------------------------------------------------------

results <- list()

for (i in seq_along(files)) {

  file <- files[i]

  year_label <- get_year(file)

  cat(
    sprintf(
      "[%02d/%02d] Processing %s\n",
      i,
      length(files),
      year_label
    )
  )

  dat <- readRDS(file)

  if (!"anthrome" %in% names(dat)) {

    stop(
      paste0(
        "anthrome column missing from ",
        basename(file)
      )
    )
  }

  if (!"land_area" %in% names(dat)) {

    stop(
      paste0(
        "land_area column missing from ",
        basename(file)
      )
    )
  }

  summary <- dat %>%

    mutate(
      anthrome = as.character(anthrome),
      area_km2 = as.numeric(land_area)
    ) %>%

    filter(
      !is.na(anthrome),
      !is.na(area_km2)
    ) %>%

    group_by(anthrome) %>%

    summarise(
      area_km2 = sum(
        area_km2,
        na.rm = TRUE
      ),
      cells = n(),
      .groups = "drop"
    ) %>%

    mutate(

      year = year_label,

      class_name = unname(
        anthrome_labels[anthrome]
      )

    )

  results[[i]] <- summary
}

# ------------------------------------------------------------
# Combine all time slices
# ------------------------------------------------------------

area_data <- bind_rows(results) %>%

  select(
    year,
    anthrome,
    class_name,
    area_km2,
    cells
  ) %>%

  mutate(

    year_numeric = year_to_numeric(year),

    # IMPORTANT:
    # class_name contains the actual names.
    # Do NOT use names(anthrome_labels) here.
    class_name = factor(
      class_name,
      levels = unname(anthrome_labels)
    )

  ) %>%

  arrange(
    year_numeric,
    class_name
  )

# ------------------------------------------------------------
# Check for unknown classes
# ------------------------------------------------------------

unknown_classes <- area_data %>%

  filter(
    is.na(class_name)
  )

if (nrow(unknown_classes) > 0) {

  cat("\nWARNING: Unknown Anthrome classes detected:\n")

  print(
    unique(
      unknown_classes$anthrome
    )
  )

} else {

  cat(
    "\nAll Anthrome classes successfully matched.\n"
  )

}

# ------------------------------------------------------------
# Save long-format table
# ------------------------------------------------------------

write_csv(

  area_data %>%
    select(
      year,
      anthrome,
      class_name,
      area_km2,
      cells
    ),

  file.path(
    output_dir,
    "HYDE35_HISTORICAL_ANTHROME_AREA_TIMECOURSES_LONG.csv"
  )

)

# ------------------------------------------------------------
# Wide-format table
# ------------------------------------------------------------

area_wide <- area_data %>%

  select(
    year,
    class_name,
    area_km2
  ) %>%

  pivot_wider(

    names_from = class_name,

    values_from = area_km2

  )

write_csv(

  area_wide,

  file.path(
    output_dir,
    "HYDE35_HISTORICAL_ANTHROME_AREA_TIMECOURSES_WIDE.csv"
  )

)

# ============================================================
# FIGURE 1
# ALL ANTHROMES
# ============================================================

cat("\nCreating Figure 1: All Anthromes...\n")

p_all <- ggplot(

  area_data,

  aes(
    x = year_numeric,
    y = area_km2,
    group = class_name,
    color = class_name
  )

) +

  geom_line(
    linewidth = 0.9
  ) +

  scale_color_manual(

    values = anthrome_colors,

    breaks = unname(
      anthrome_labels
    ),

    drop = FALSE

  ) +

  scale_x_continuous(

    breaks = area_data %>%
      distinct(
        year,
        year_numeric
      ) %>%
      arrange(
        year_numeric
      ) %>%
      pull(year_numeric),

    labels = area_data %>%
      distinct(
        year,
        year_numeric
      ) %>%
      arrange(
        year_numeric
      ) %>%
      pull(year),

    expand = expansion(
      mult = c(0.01, 0.02)
    )

  ) +

  labs(

    title = "Historical Anthrome Land Area",

    subtitle =
      "HYDE 3.5 — Global Level 12 DGG",

    x = "Time slice",

    y = "Area (km²)",

    color = "Anthrome"

  ) +

  theme_minimal(
    base_size = 12
  ) +

  theme(

    axis.text.x =
      element_text(
        angle = 45,
        hjust = 1,
        size = 8
      ),

    legend.position = "right",

    legend.text =
      element_text(
        size = 9
      ),

    plot.title =
      element_text(
        face = "bold",
        size = 16
      ),

    plot.subtitle =
      element_text(
        size = 11
      )

  )

ggsave(

  file.path(
    figure_dir,
    "HYDE35_ALL_ANTHROMES_HISTORICAL_AREA.png"
  ),

  p_all,

  width = 18,
  height = 11,
  dpi = 300,
  bg = "white"

)

# ============================================================
# FIGURE 2
# HUMAN-DOMINATED ANTHROMES
# ============================================================

cat(
  "Creating Figure 2: Human-Dominated Anthromes...\n"
)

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

  filter(

    as.character(class_name)
    %in%
    human_classes

  )

cat(
  "Human-dominated rows:",
  nrow(human_data),
  "\n"
)

p_human <- ggplot(

  human_data,

  aes(

    x = year_numeric,

    y = area_km2,

    group = class_name,

    color = class_name

  )

) +

  geom_line(
    linewidth = 1
  ) +

  scale_color_manual(

    values = anthrome_colors,

    breaks = human_classes,

    drop = FALSE

  ) +

  scale_x_continuous(

    breaks = area_data %>%
      distinct(
        year,
        year_numeric
      ) %>%
      arrange(
        year_numeric
      ) %>%
      pull(year_numeric),

    labels = area_data %>%
      distinct(
        year,
        year_numeric
      ) %>%
      arrange(
        year_numeric
      ) %>%
      pull(year),

    expand = expansion(
      mult = c(0.01, 0.02)
    )

  ) +

  labs(

    title =
      "Historical Human-Dominated Anthrome Area",

    subtitle =
      "HYDE 3.5 — Global Level 12 DGG",

    x = "Time slice",

    y = "Area (km²)",

    color = "Anthrome"

  ) +

  theme_minimal(
    base_size = 12
  ) +

  theme(

    axis.text.x =
      element_text(
        angle = 45,
        hjust = 1,
        size = 8
      ),

    legend.position = "right",

    legend.text =
      element_text(
        size = 9
      ),

    plot.title =
      element_text(
        face = "bold",
        size = 16
      )

  )

ggsave(

  file.path(
    figure_dir,
    "HYDE35_HUMAN_DOMINATED_ANTHROMES_HISTORICAL_AREA.png"
  ),

  p_human,

  width = 18,
  height = 11,
  dpi = 300,
  bg = "white"

)

# ============================================================
# FIGURE 3
# MAJOR ENVIRONMENT GROUPS
# ============================================================

cat(
  "Creating Figure 3: Major Environment Groups...\n"
)

group_data <- area_data %>%

  mutate(

    group = case_when(

      grepl(
        "cropland",
        class_name,
        ignore.case = TRUE
      ) ~ "Croplands",

      grepl(
        "rangeland",
        class_name,
        ignore.case = TRUE
      ) ~ "Rangelands",

      grepl(
        "woodland",
        class_name,
        ignore.case = TRUE
      ) ~ "Woodlands",

      grepl(
        "dryland",
        class_name,
        ignore.case = TRUE
      ) ~ "Drylands",

      grepl(
        "village|settlement|Urban",
        class_name,
        ignore.case = TRUE
      ) ~ "Settlements",

      class_name == "Ice" ~ "Ice",

      TRUE ~ "Other"

    )

  ) %>%

  group_by(
    year_numeric,
    year,
    group
  ) %>%

  summarise(

    area_km2 = sum(
      area_km2,
      na.rm = TRUE
    ),

    .groups = "drop"

  ) %>%

  arrange(
    year_numeric
  )

p_groups <- ggplot(

  group_data,

  aes(

    x = year_numeric,

    y = area_km2,

    group = group,

    color = group

  )

) +

  geom_line(
    linewidth = 1.1
  ) +

  scale_x_continuous(

    breaks = area_data %>%
      distinct(
        year,
        year_numeric
      ) %>%
      arrange(
        year_numeric
      ) %>%
      pull(year_numeric),

    labels = area_data %>%
      distinct(
        year,
        year_numeric
      ) %>%
      arrange(
        year_numeric
      ) %>%
      pull(year),

    expand = expansion(
      mult = c(0.01, 0.02)
    )

  ) +

  labs(

    title =
      "Historical Anthrome Area by Major Environment Group",

    subtitle =
      "HYDE 3.5 — Global Level 12 DGG",

    x = "Time slice",

    y = "Area (km²)",

    color = "Group"

  ) +

  theme_minimal(
    base_size = 13
  ) +

  theme(

    axis.text.x =
      element_text(
        angle = 45,
        hjust = 1,
        size = 8
      ),

    plot.title =
      element_text(
        face = "bold",
        size = 16
      ),

    legend.position = "right"

  )

ggsave(

  file.path(
    figure_dir,
    "HYDE35_MAJOR_ANTHROME_GROUPS_HISTORICAL_AREA.png"
  ),

  p_groups,

  width = 18,
  height = 11,
  dpi = 300,
  bg = "white"

)

# ============================================================
# FINAL CHECKS
# ============================================================

cat("\n============================================\n")
cat("HISTORICAL ANTHROME AREA TIME COURSES DONE\n")
cat("============================================\n")

cat(
  "Time slices:",
  length(
    unique(
      area_data$year
    )
  ),
  "\n"
)

cat(
  "Anthrome classes:",
  length(
    unique(
      area_data$class_name
    )
  ),
  "\n"
)

cat(
  "Human-dominated classes:",
  length(human_classes),
  "\n"
)

cat(
  "Total area records:",
  nrow(area_data),
  "\n"
)

cat("\nCSV outputs:\n")

cat(
  file.path(
    output_dir,
    "HYDE35_HISTORICAL_ANTHROME_AREA_TIMECOURSES_LONG.csv"
  ),
  "\n"
)

cat(
  file.path(
    output_dir,
    "HYDE35_HISTORICAL_ANTHROME_AREA_TIMECOURSES_WIDE.csv"
  ),
  "\n"
)

cat("\nFigures:\n")

cat(
  file.path(
    figure_dir,
    "HYDE35_ALL_ANTHROMES_HISTORICAL_AREA.png"
  ),
  "\n"
)

cat(
  file.path(
    figure_dir,
    "HYDE35_HUMAN_DOMINATED_ANTHROMES_HISTORICAL_AREA.png"
  ),
  "\n"
)

cat(
  file.path(
    figure_dir,
    "HYDE35_MAJOR_ANTHROME_GROUPS_HISTORICAL_AREA.png"
  ),
  "\n"
)

cat("\n============================================\n")
cat("COMPLETE — NO EXPECTED COLOR WARNING\n")
cat("============================================\n")
