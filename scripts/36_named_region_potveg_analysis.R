# ============================================================
# 36_named_region_potveg_analysis.R
#
# Named regional + potential vegetation analysis
# Uses existing HYDE 3.2 vs HYDE 3.5 comparison outputs.
# Does NOT rerun Anthrome classification.
# ============================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(tidyr)
  library(ggplot2)
  library(sf)
})

cat("\n")
cat("============================================================\n")
cat(" NAMED REGION + POTENTIAL VEGETATION ANALYSIS\n")
cat("============================================================\n\n")

# ------------------------------------------------------------
# PATHS
# ------------------------------------------------------------

root <- normalizePath(".", winslash = "/", mustWork = TRUE)

old_file <- file.path(
  "..",
  "Original_compendium",
  "output",
  "an12_dgg_baseline_reproduced.csv"
)

fixed_file <- file.path(
  "data_inventory",
  "fixed_inputs",
  "fixed_inputs.csv"
)

shp_file <- file.path(
  "..",
  "Original_compendium",
  "output",
  "original_inputs",
  "Anthromes-12k-DGG",
  "an12_dgg_inputs.shp"
)

comparison_dir <- file.path(
  "test_results",
  "full_historical_comparison"
)

out_dir <- file.path(
  "test_results",
  "named_region_potveg_analysis"
)

fig_dir <- file.path(
  "figures",
  "named_region_potveg_analysis"
)

dir.create(
  out_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

dir.create(
  fig_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

# ------------------------------------------------------------
# CHECK INPUTS
# ------------------------------------------------------------

required_files <- c(
  old_file,
  fixed_file,
  shp_file,
  file.path(
    comparison_dir,
    "ALL_75_global_comparison.csv"
  ),
  file.path(
    comparison_dir,
    "ALL_75_class_comparison.csv"
  ),
  file.path(
    comparison_dir,
    "ALL_75_transitions.csv"
  ),
  file.path(
    comparison_dir,
    "ALL_75_regional_comparison.csv"
  )
)

missing_files <- required_files[
  !file.exists(required_files)
]

if (length(missing_files) > 0) {

  stop(
    "Missing required files:\n",
    paste(
      missing_files,
      collapse = "\n"
    )
  )

}

# ------------------------------------------------------------
# LOAD EXISTING HISTORICAL RESULTS
# ------------------------------------------------------------

cat("Loading existing historical results...\n")

global_df <- read_csv(
  file.path(
    comparison_dir,
    "ALL_75_global_comparison.csv"
  ),
  show_col_types = FALSE
)

class_df <- read_csv(
  file.path(
    comparison_dir,
    "ALL_75_class_comparison.csv"
  ),
  show_col_types = FALSE
)

transition_df <- read_csv(
  file.path(
    comparison_dir,
    "ALL_75_transitions.csv"
  ),
  show_col_types = FALSE
)

regional_df <- read_csv(
  file.path(
    comparison_dir,
    "ALL_75_regional_comparison.csv"
  ),
  show_col_types = FALSE
)

# ------------------------------------------------------------
# LOAD FIXED INPUTS
# ------------------------------------------------------------

cat("Loading fixed DGG inputs...\n")

fixed <- read_csv(
  fixed_file,
  show_col_types = FALSE
)

names(fixed) <- make.names(
  names(fixed)
)

# Standardize ID name
if ("ANL12_ID" %in% names(fixed)) {

  fixed$ANL12_ID <-
    as.numeric(
      fixed$ANL12_ID
    )

} else if ("id" %in% names(fixed)) {

  fixed$ANL12_ID <-
    as.numeric(
      fixed$id
    )

} else {

  stop(
    "Could not find ANL12_ID or id in fixed_inputs.csv"
  )

}

# ------------------------------------------------------------
# LOAD DGG REGION ATTRIBUTES
# ------------------------------------------------------------

cat("Loading DGG region names...\n")

# Read the shapefile normally, then immediately drop geometry.
# This avoids the sf geometry=FALSE compatibility issue.

dgg_sf <- sf::st_read(
  shp_file,
  quiet = TRUE
)

dgg_attr <- sf::st_drop_geometry(
  dgg_sf
)

rm(dgg_sf)

names(dgg_attr) <- make.names(
  names(dgg_attr)
)

if (!"id" %in% names(dgg_attr)) {

  stop(
    "DGG shapefile does not contain id field."
  )

}

if (!"regn_nm" %in% names(dgg_attr)) {

  stop(
    "DGG shapefile does not contain regn_nm field."
  )

}

dgg_attr$id <-
  as.numeric(
    dgg_attr$id
  )

region_lookup <- dgg_attr %>%
  select(
    ANL12_ID = id,
    regn_nm
  ) %>%
  distinct()

rm(dgg_attr)

gc(
  verbose = FALSE
)


# ------------------------------------------------------------
# CREATE REGION NAME LOOKUP
# ------------------------------------------------------------

region_map <- fixed %>%
  select(
    ANL12_ID,
    region
  ) %>%
  distinct() %>%
  left_join(
    region_lookup,
    by = "ANL12_ID"
  ) %>%
  filter(
    !is.na(region)
  ) %>%
  group_by(
    region
  ) %>%
  summarise(
    region_name =
      first(
        na.omit(
          regn_nm
        )
      ),
    cells = n(),
    .groups = "drop"
  ) %>%
  arrange(
    region
  )

cat("\nRegion mapping:\n")
print(
  region_map,
  row.names = FALSE
)

write_csv(
  region_map,
  file.path(
    out_dir,
    "REGION_CODE_TO_NAME.csv"
  )
)

# ------------------------------------------------------------
# NAMED REGIONAL HISTORICAL RESULTS
# ------------------------------------------------------------

named_regional <- regional_df %>%
  left_join(
    region_map,
    by = "region"
  ) %>%
  mutate(
    region_label =
      ifelse(
        is.na(region_name),
        paste(
          "Region",
          region
        ),
        region_name
      )
  ) %>%
  select(
    year,
    region,
    region_name,
    region_label,
    total_cells,
    matching_cells,
    changed_cells,
    agreement_percent,
    difference_percent
  )

write_csv(
  named_regional,
  file.path(
    out_dir,
    "ALL_75_NAMED_REGIONAL_COMPARISON.csv"
  )
)

# ------------------------------------------------------------
# REGIONAL SUMMARY
# ------------------------------------------------------------

regional_summary <- named_regional %>%
  group_by(
    region,
    region_name,
    region_label
  ) %>%
  summarise(
    mean_difference_percent =
      mean(
        difference_percent,
        na.rm = TRUE
      ),
    max_difference_percent =
      max(
        difference_percent,
        na.rm = TRUE
      ),
    min_agreement_percent =
      min(
        agreement_percent,
        na.rm = TRUE
      ),
    mean_agreement_percent =
      mean(
        agreement_percent,
        na.rm = TRUE
      ),
    total_changed_cells =
      sum(
        changed_cells,
        na.rm = TRUE
      ),
    .groups = "drop"
  ) %>%
  arrange(
    desc(
      mean_difference_percent
    )
  )

write_csv(
  regional_summary,
  file.path(
    out_dir,
    "NAMED_REGIONAL_SUMMARY.csv"
  )
)

# ------------------------------------------------------------
# POTENTIAL VEGETATION
# ------------------------------------------------------------

cat("\nAnalyzing potential vegetation...\n")

# We need the original old/new classifications for each year.
# Use existing RDS files and compare them by DGG ID.

old <- read.csv(
  old_file,
  check.names = FALSE
)

old_ids <- as.numeric(
  old$id
)

rds_files <- list.files(
  "test_results",
  pattern = "^hyde35_.*_anthromes\\.rds$",
  full.names = TRUE
)

rds_names <- basename(
  rds_files
)

rds_years <- sub(
  "^hyde35_(.*)_anthromes\\.rds$",
  "\\1",
  rds_names
)

years <- names(old)[-1]

years <- years[
  years %in% rds_years
]

# Fixed inputs must contain potential vegetation
if (!"pot_veg" %in% names(fixed)) {

  stop(
    "fixed_inputs.csv does not contain pot_veg."
  )

}

potveg_lookup <- fixed %>%
  select(
    ANL12_ID,
    pot_veg
  ) %>%
  distinct()

potveg_results <- list()

for (i in seq_along(years)) {

  yr <- years[i]

  cat(
    "Potential vegetation:",
    yr,
    "(",
    i,
    "/",
    length(years),
    ")\n"
  )

  new_path <- rds_files[
    rds_years == yr
  ][1]

  new <- readRDS(
    new_path
  )

  new_ids <- as.numeric(
    new$ANL12_ID
  )

  same_order <- (
    length(new_ids) ==
      length(old_ids) &&
    all(
      new_ids ==
        old_ids
    )
  )

  old_class <- as.integer(
    old[[yr]]
  )

  if (same_order) {

    new_class <- as.integer(
      new$anthrome
    )

  } else {

    idx <- match(
      old_ids,
      new_ids
    )

    if (anyNA(idx)) {

      stop(
        "Missing IDs for ",
        yr
      )

    }

    new_class <-
      as.integer(
        new$anthrome[idx]
      )

  }

  # Potential vegetation is fixed to DGG cells.
  potveg <- fixed$pot_veg

  if (!same_order) {

    fixed_idx <- match(
      old_ids,
      fixed$ANL12_ID
    )

    potveg <-
      fixed$pot_veg[
        fixed_idx
      ]

  }

  tmp <- data.frame(
    year = yr,
    pot_veg = potveg,
    changed =
      old_class != new_class
  )

  result <- tmp %>%
    group_by(
      year,
      pot_veg
    ) %>%
    summarise(
      total_cells = n(),
      changed_cells =
        sum(
          changed,
          na.rm = TRUE
        ),
      matching_cells =
        sum(
          !changed,
          na.rm = TRUE
        ),
      agreement_percent =
        100 *
        matching_cells /
        total_cells,
      difference_percent =
        100 *
        changed_cells /
        total_cells,
      .groups = "drop"
    )

  potveg_results[[i]] <-
    result

  rm(
    new,
    old_class,
    new_class,
    tmp,
    result
  )

  gc(
    verbose = FALSE
  )

}

potveg_df <-
  bind_rows(
    potveg_results
  )

write_csv(
  potveg_df,
  file.path(
    out_dir,
    "ALL_75_POTENTIAL_VEGETATION_COMPARISON.csv"
  )
)

# ------------------------------------------------------------
# POTENTIAL VEGETATION SUMMARY
# ------------------------------------------------------------

potveg_summary <-
  potveg_df %>%
  group_by(
    pot_veg
  ) %>%
  summarise(
    mean_difference_percent =
      mean(
        difference_percent,
        na.rm = TRUE
      ),
    max_difference_percent =
      max(
        difference_percent,
        na.rm = TRUE
      ),
    mean_agreement_percent =
      mean(
        agreement_percent,
        na.rm = TRUE
      ),
    total_changed_cells =
      sum(
        changed_cells,
        na.rm = TRUE
      ),
    .groups = "drop"
  ) %>%
  arrange(
    desc(
      mean_difference_percent
    )
  )

write_csv(
  potveg_summary,
  file.path(
    out_dir,
    "POTENTIAL_VEGETATION_SUMMARY.csv"
  )
)

# ------------------------------------------------------------
# TOP REGIONAL DIFFERENCE YEARS
# ------------------------------------------------------------

regional_extremes <-
  named_regional %>%
  group_by(
    region,
    region_name,
    region_label
  ) %>%
  slice_max(
    difference_percent,
    n = 5,
    with_ties = FALSE
  ) %>%
  ungroup() %>%
  arrange(
    desc(
      difference_percent
    )
  )

write_csv(
  regional_extremes,
  file.path(
    out_dir,
    "TOP_REGIONAL_DIFFERENCE_YEARS.csv"
  )
)

# ------------------------------------------------------------
# GLOBAL SUMMARY STATISTICS
# ------------------------------------------------------------

global_stats <- data.frame(

  metric = c(
    "time_slices",
    "dgg_cells_per_slice",
    "highest_agreement",
    "highest_agreement_year",
    "lowest_agreement",
    "lowest_agreement_year",
    "highest_difference",
    "highest_difference_year"
  ),

  value = c(
    nrow(global_df),

    unique(
      global_df$total_cells
    )[1],

    max(
      global_df$agreement_percent,
      na.rm = TRUE
    ),

    global_df$year[
      which.max(
        global_df$agreement_percent
      )
    ],

    min(
      global_df$agreement_percent,
      na.rm = TRUE
    ),

    global_df$year[
      which.min(
        global_df$agreement_percent
      )
    ],

    max(
      global_df$difference_percent,
      na.rm = TRUE
    ),

    global_df$year[
      which.max(
        global_df$difference_percent
      )
    ]
  )

)

write_csv(
  global_stats,
  file.path(
    out_dir,
    "GLOBAL_SUMMARY_STATISTICS.csv"
  )
)

# ============================================================
# FIGURES
# ============================================================

cat("\nCreating figures...\n")

# ------------------------------------------------------------
# NAMED REGION FIGURE
# ------------------------------------------------------------

p_region <- ggplot(
  named_regional,
  aes(
    x = year,
    y = difference_percent,
    group = region_label
  )
) +
  geom_line(
    linewidth = 0.7
  ) +
  labs(
    title =
      "HYDE 3.2 vs HYDE 3.5 Difference by Region",
    subtitle =
      "Historical comparison across 75 time slices",
    x = "Time slice",
    y = "Different cells (%)"
  ) +
  theme_minimal(
    base_size = 13
  ) +
  theme(
    axis.text.x =
      element_text(
        angle = 45,
        hjust = 1
      )
  )

ggsave(
  file.path(
    fig_dir,
    "NAMED_REGIONS_HISTORICAL_DIFFERENCE.png"
  ),
  p_region,
  width = 16,
  height = 9,
  dpi = 300
)

# ------------------------------------------------------------
# REGIONAL MEAN DIFFERENCE
# ------------------------------------------------------------

p_region_summary <- ggplot(
  regional_summary,
  aes(
    x = reorder(
      region_label,
      mean_difference_percent
    ),
    y = mean_difference_percent
  )
) +
  geom_col() +
  coord_flip() +
  labs(
    title =
      "Mean Historical HYDE 3.2 vs HYDE 3.5 Difference by Region",
    x = "Region",
    y = "Mean difference (%)"
  ) +
  theme_minimal(
    base_size = 14
  )

ggsave(
  file.path(
    fig_dir,
    "NAMED_REGIONS_MEAN_DIFFERENCE.png"
  ),
  p_region_summary,
  width = 12,
  height = 8,
  dpi = 300
)

# ------------------------------------------------------------
# POTENTIAL VEGETATION FIGURE
# ------------------------------------------------------------

p_potveg <- ggplot(
  potveg_summary,
  aes(
    x = reorder(
      as.character(pot_veg),
      mean_difference_percent
    ),
    y = mean_difference_percent
  )
) +
  geom_col() +
  coord_flip() +
  labs(
    title =
      "Mean HYDE 3.2 vs HYDE 3.5 Difference by Potential Vegetation Code",
    x = "Potential vegetation code",
    y = "Mean difference (%)"
  ) +
  theme_minimal(
    base_size = 14
  )

ggsave(
  file.path(
    fig_dir,
    "POTENTIAL_VEGETATION_MEAN_DIFFERENCE.png"
  ),
  p_potveg,
  width = 12,
  height = 10,
  dpi = 300
)

# ------------------------------------------------------------
# POTENTIAL VEGETATION THROUGH TIME
# ------------------------------------------------------------

p_potveg_time <- ggplot(
  potveg_df,
  aes(
    x = year,
    y = difference_percent,
    group = pot_veg
  )
) +
  geom_line(
    linewidth = 0.5
  ) +
  labs(
    title =
      "HYDE 3.2 vs HYDE 3.5 Difference by Potential Vegetation",
    x = "Time slice",
    y = "Different cells (%)"
  ) +
  theme_minimal(
    base_size = 13
  ) +
  theme(
    axis.text.x =
      element_text(
        angle = 45,
        hjust = 1
      )
  )

ggsave(
  file.path(
    fig_dir,
    "POTENTIAL_VEGETATION_HISTORICAL_DIFFERENCE.png"
  ),
  p_potveg_time,
  width = 16,
  height = 10,
  dpi = 300
)

# ============================================================
# FINAL PROFESSIONAL REPORT
# ============================================================

report_file <- file.path(
  out_dir,
  "HYDE32_vs_HYDE35_HISTORICAL_ANALYSIS_REPORT.txt"
)

sink(
  report_file
)

cat(
  "HYDE 3.2 vs HYDE 3.5 ANTHROMES\n"
)
cat(
  "HISTORICAL REGIONAL AND POTENTIAL VEGETATION ANALYSIS\n"
)
cat(
  "============================================================\n\n"
)

cat(
  "OVERVIEW\n"
)
cat(
  "--------\n"
)

cat(
  "Historical time slices analyzed:",
  nrow(global_df),
  "\n"
)

cat(
  "DGG cells per time slice:",
  unique(
    global_df$total_cells
  )[1],
  "\n\n"
)

cat(
  "GLOBAL TEMPORAL PATTERN\n"
)
cat(
  "-----------------------\n"
)

cat(
  "Highest agreement:",
  max(
    global_df$agreement_percent
  ),
  "%",
  "in",
  global_df$year[
    which.max(
      global_df$agreement_percent
    )
  ],
  "\n"
)

cat(
  "Lowest agreement:",
  min(
    global_df$agreement_percent
  ),
  "%",
  "in",
  global_df$year[
    which.min(
      global_df$agreement_percent
    )
  ],
  "\n\n"
)

cat(
  "NAMED REGIONAL RESULTS\n"
)
cat(
  "----------------------\n\n"
)

print(
  regional_summary,
  row.names = FALSE
)

cat(
  "\n\nPOTENTIAL VEGETATION RESULTS\n"
)
cat(
  "----------------------------\n\n"
)

print(
  potveg_summary,
  row.names = FALSE
)

cat(
  "\n\nTOP REGIONAL DISAGREEMENT YEARS\n"
)
cat(
  "-------------------------------\n\n"
)

print(
  regional_extremes,
  row.names = FALSE
)

cat(
  "\n\nINTERPRETATION NOTES\n"
)
cat(
  "--------------------\n"
)

cat(
  "1. Agreement is calculated at the DGG-cell classification level.\n"
)

cat(
  "2. Regional results describe geographic concentration of disagreement.\n"
)

cat(
  "3. Potential vegetation results identify environmental contexts in which disagreement is concentrated.\n"
)

cat(
  "4. These analyses are descriptive and do not establish causality.\n"
)

cat(
  "5. Differences between HYDE 3.2 and HYDE 3.5 should not be interpreted as temporal land-use change between those years; each comparison is a same-time-slice comparison between dataset versions.\n"
)

cat(
  "6. Potential vegetation codes are retained as numeric codes because no external code-to-name mapping was assumed.\n"
)

sink()

# ============================================================
# FINAL STATUS
# ============================================================

cat("\n")
cat("============================================================\n")
cat(" NAMED REGION + POTENTIAL VEGETATION ANALYSIS COMPLETE\n")
cat("============================================================\n\n")

cat(
  "Outputs:\n"
)

cat(
  "  REGION_CODE_TO_NAME.csv\n"
)

cat(
  "  ALL_75_NAMED_REGIONAL_COMPARISON.csv\n"
)

cat(
  "  NAMED_REGIONAL_SUMMARY.csv\n"
)

cat(
  "  ALL_75_POTENTIAL_VEGETATION_COMPARISON.csv\n"
)

cat(
  "  POTENTIAL_VEGETATION_SUMMARY.csv\n"
)

cat(
  "  TOP_REGIONAL_DIFFERENCE_YEARS.csv\n"
)

cat(
  "  GLOBAL_SUMMARY_STATISTICS.csv\n"
)

cat(
  "  HYDE32_vs_HYDE35_HISTORICAL_ANALYSIS_REPORT.txt\n\n"
)

cat(
  "Figures:\n"
)

cat(
  "  NAMED_REGIONS_HISTORICAL_DIFFERENCE.png\n"
)

cat(
  "  NAMED_REGIONS_MEAN_DIFFERENCE.png\n"
)

cat(
  "  POTENTIAL_VEGETATION_MEAN_DIFFERENCE.png\n"
)

cat(
  "  POTENTIAL_VEGETATION_HISTORICAL_DIFFERENCE.png\n"
)

cat("\n")