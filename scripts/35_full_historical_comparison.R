# ============================================================
# 35_full_historical_comparison.R
#
# FULL HYDE 3.2 vs HYDE 3.5 HISTORICAL COMPARISON
#
# Uses existing classified RDS files.
# Does NOT rerun Anthrome classification.
#
# ============================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(tidyr)
  library(ggplot2)
})

cat("\n")
cat("============================================================\n")
cat(" FULL HISTORICAL HYDE 3.2 vs HYDE 3.5 COMPARISON\n")
cat("============================================================\n\n")

# ------------------------------------------------------------
# PATHS
# ------------------------------------------------------------

old_file <- "../Original_compendium/output/an12_dgg_baseline_reproduced.csv"

rds_dir <- "test_results"

out_dir <- "test_results/full_historical_comparison"
fig_dir <- "figures/full_historical_comparison"

dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------
# ANTHROME NAMES
# ------------------------------------------------------------

anthrome_names <- c(
  `11` = "Urban",
  `12` = "Mixed settlements",
  `21` = "Rice villages",
  `22` = "Irrigated villages",
  `23` = "Rainfed villages",
  `24` = "Pastoral villages",
  `31` = "Residential irrigated croplands",
  `32` = "Residential rainfed croplands",
  `33` = "Populated croplands",
  `34` = "Remote croplands",
  `41` = "Residential rangelands",
  `42` = "Populated rangelands",
  `43` = "Remote rangelands",
  `51` = "Residential woodlands",
  `52` = "Populated woodlands",
  `53` = "Remote woodlands",
  `54` = "Inhabited drylands",
  `61` = "Wild woodlands",
  `62` = "Wild drylands",
  `63` = "Ice"
)

# ------------------------------------------------------------
# LOAD OLD BASELINE
# ------------------------------------------------------------

cat("Loading HYDE 3.2 baseline...\n")

old <- read.csv(
  old_file,
  check.names = FALSE
)

old_ids <- as.numeric(old$id)

cat(
  "Old baseline:",
  nrow(old),
  "cells x",
  ncol(old),
  "columns\n\n"
)

# ------------------------------------------------------------
# FIND ALL AVAILABLE RDS FILES
# ------------------------------------------------------------

rds_files <- list.files(
  rds_dir,
  pattern = "^hyde35_.*_anthromes\\.rds$",
  full.names = TRUE
)

# Extract years
rds_names <- basename(rds_files)

rds_years <- sub(
  "^hyde35_(.*)_anthromes\\.rds$",
  "\\1",
  rds_names
)

# Only compare years that exist in old baseline
old_years <- names(old)[-1]

comparison_years <- intersect(
  old_years,
  rds_years
)

# Preserve chronological order from old baseline
comparison_years <- old_years[
  old_years %in% comparison_years
]

cat(
  "RDS files found:",
  length(rds_files),
  "\n"
)

cat(
  "Historical slices to compare:",
  length(comparison_years),
  "\n\n"
)

if (length(comparison_years) != 75) {

  warning(
    "Expected 75 historical slices but found ",
    length(comparison_years)
  )

}

# ------------------------------------------------------------
# STORAGE
# ------------------------------------------------------------

global_results <- list()
class_results <- list()
transition_results <- list()
regional_results <- list()

# ------------------------------------------------------------
# MAIN LOOP
# ------------------------------------------------------------

for (i in seq_along(comparison_years)) {

  yr <- comparison_years[i]

  cat(
    "\n------------------------------------------------------------\n"
  )

  cat(
    "[",
    i,
    "/",
    length(comparison_years),
    "] ",
    yr,
    "\n"
  )

  cat(
    "------------------------------------------------------------\n"
  )

  # ----------------------------------------------------------
  # OLD CLASSIFICATION
  # ----------------------------------------------------------

  old_class <- as.integer(
    old[[yr]]
  )

  # ----------------------------------------------------------
  # LOAD NEW RDS
  # ----------------------------------------------------------

  rds_path <- rds_files[
    rds_years == yr
  ][1]

  new <- readRDS(rds_path)

  # ----------------------------------------------------------
  # VERIFY ID ALIGNMENT
  # ----------------------------------------------------------

  new_ids <- as.numeric(
    new$ANL12_ID
  )

  # Fast path: same ordering
  same_order <- (
    length(new_ids) == length(old_ids) &&
    all(new_ids == old_ids)
  )

  if (same_order) {

    new_class <- as.integer(
      new$anthrome
    )

  } else {

    cat("ID order differs — matching by ANL12_ID...\n")

    idx <- match(
      old_ids,
      new_ids
    )

    if (anyNA(idx)) {

      stop(
        "Missing DGG IDs in HYDE 3.5 for ",
        yr
      )

    }

    new_class <- as.integer(
      new$anthrome[idx]
    )

  }

  # ----------------------------------------------------------
  # BASIC COMPARISON
  # ----------------------------------------------------------

  changed <- (
    old_class != new_class
  )

  total <- length(changed)

  matching <- sum(
    !changed,
    na.rm = TRUE
  )

  different <- sum(
    changed,
    na.rm = TRUE
  )

  agreement <- (
    100 *
      matching /
      total
  )

  difference <- (
    100 *
      different /
      total
  )

  global_results[[i]] <- data.frame(
    year = yr,
    total_cells = total,
    matching_cells = matching,
    changed_cells = different,
    agreement_percent = agreement,
    difference_percent = difference
  )

  cat(
    "Agreement:",
    sprintf("%.4f", agreement),
    "%",
    "\n"
  )

  cat(
    "Changed:",
    different,
    "\n"
  )

  # ----------------------------------------------------------
  # CLASS AGREEMENT
  # ----------------------------------------------------------

  classes <- sort(
    unique(
      c(
        old_class,
        new_class
      )
    )
  )

  class_tmp <- lapply(
    classes,
    function(cl) {

      idx <- (
        old_class == cl
      )

      old_n <- sum(
        idx,
        na.rm = TRUE
      )

      unchanged <- sum(
        idx &
          new_class == cl,
        na.rm = TRUE
      )

      changed_n <- (
        old_n -
          unchanged
      )

      data.frame(
        year = yr,
        anthrome = cl,
        anthrome_name =
          unname(
            anthrome_names[
              as.character(cl)
            ]
          ),
        old_cells = old_n,
        unchanged_cells = unchanged,
        changed_cells = changed_n,
        agreement_percent =
          100 *
          unchanged /
          max(old_n, 1),
        difference_percent =
          100 *
          changed_n /
          max(old_n, 1)
      )

    }
  )

  class_results[[i]] <-
    bind_rows(class_tmp)

  # ----------------------------------------------------------
  # TRANSITIONS
  # ----------------------------------------------------------

  transition_df <- data.frame(
    old_anthrome = old_class,
    new_anthrome = new_class
  )

  transition_df <- transition_df[
    transition_df$old_anthrome !=
      transition_df$new_anthrome,
    ,
    drop = FALSE
  ]

  if (nrow(transition_df) > 0) {

    transition_counts <-
      as.data.frame(
        table(
          transition_df$old_anthrome,
          transition_df$new_anthrome
        ),
        stringsAsFactors = FALSE
      )

    names(transition_counts) <- c(
      "old_anthrome",
      "new_anthrome",
      "cells"
    )

    transition_counts <- transition_counts %>%
      mutate(
        year = yr,
        old_anthrome =
          as.integer(
            old_anthrome
          ),
        new_anthrome =
          as.integer(
            new_anthrome
          )
      ) %>%
      filter(
        cells > 0
      ) %>%
      mutate(
        old_name =
          unname(
            anthrome_names[
              as.character(
                old_anthrome
              )
            ]
          ),
        new_name =
          unname(
            anthrome_names[
              as.character(
                new_anthrome
              )
            ]
          ),
        transition =
          paste(
            old_name,
            "→",
            new_name
          )
      ) %>%
      arrange(
        desc(cells)
      )

  } else {

    transition_counts <- data.frame()

  }

  transition_results[[i]] <-
    transition_counts

  # ----------------------------------------------------------
  # REGIONAL ANALYSIS
  # ----------------------------------------------------------

  if ("region" %in% names(new)) {

    region_vec <- new$region

    if (!same_order) {
      region_vec <- region_vec[idx]
    }

    regional_tmp <-
      data.frame(
        year = yr,
        region = region_vec,
        changed = changed
      ) %>%
      group_by(
        year,
        region
      ) %>%
      summarise(
        total_cells = n(),
        matching_cells =
          sum(!changed),
        changed_cells =
          sum(changed),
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

    regional_results[[i]] <-
      regional_tmp

  }

  rm(
    new,
    old_class,
    new_class,
    changed,
    transition_df
  )

  gc(
    verbose = FALSE
  )

}

# ------------------------------------------------------------
# COMBINE RESULTS
# ------------------------------------------------------------

cat("\n")
cat("Combining historical results...\n")

global_df <-
  bind_rows(
    global_results
  )

class_df <-
  bind_rows(
    class_results
  )

transition_df <-
  bind_rows(
    transition_results
  )

regional_df <-
  bind_rows(
    regional_results
  )

# ------------------------------------------------------------
# SAVE GLOBAL RESULTS
# ------------------------------------------------------------

write_csv(
  global_df,
  file.path(
    out_dir,
    "ALL_75_global_comparison.csv"
  )
)

write_csv(
  class_df,
  file.path(
    out_dir,
    "ALL_75_class_comparison.csv"
  )
)

write_csv(
  transition_df,
  file.path(
    out_dir,
    "ALL_75_transitions.csv"
  )
)

write_csv(
  regional_df,
  file.path(
    out_dir,
    "ALL_75_regional_comparison.csv"
  )
)

# ------------------------------------------------------------
# TOP TRANSITIONS ACROSS ALL YEARS
# ------------------------------------------------------------

top_transitions_all <- transition_df %>%
  group_by(
    old_anthrome,
    old_name,
    new_anthrome,
    new_name,
    transition
  ) %>%
  summarise(
    total_changed_cells =
      sum(cells),
    years_present =
      n_distinct(year),
    mean_cells_per_year =
      mean(cells),
    max_cells =
      max(cells),
    .groups = "drop"
  ) %>%
  arrange(
    desc(total_changed_cells)
  )

write_csv(
  top_transitions_all,
  file.path(
    out_dir,
    "ALL_75_top_transitions.csv"
  )
)

# ------------------------------------------------------------
# MOST DIFFERENT YEARS
# ------------------------------------------------------------

largest_difference_years <-
  global_df %>%
  arrange(
    desc(difference_percent)
  )

write_csv(
  largest_difference_years,
  file.path(
    out_dir,
    "ALL_75_largest_difference_years.csv"
  )
)

# ------------------------------------------------------------
# CLASS CHANGE THROUGH TIME
# ------------------------------------------------------------

class_change_summary <-
  class_df %>%
  group_by(
    anthrome,
    anthrome_name
  ) %>%
  summarise(
    total_changed_cells =
      sum(changed_cells),
    mean_difference_percent =
      mean(
        difference_percent
      ),
    max_difference_percent =
      max(
        difference_percent
      ),
    .groups = "drop"
  ) %>%
  arrange(
    desc(total_changed_cells)
  )

write_csv(
  class_change_summary,
  file.path(
    out_dir,
    "ALL_75_class_change_summary.csv"
  )
)

# ------------------------------------------------------------
# REGIONAL SUMMARY
# ------------------------------------------------------------

regional_summary <-
  regional_df %>%
  group_by(
    region
  ) %>%
  summarise(
    mean_difference_percent =
      mean(
        difference_percent
      ),
    max_difference_percent =
      max(
        difference_percent
      ),
    mean_agreement_percent =
      mean(
        agreement_percent
      ),
    total_changed_cells =
      sum(
        changed_cells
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
    "ALL_75_regional_summary.csv"
  )
)

# ============================================================
# FIGURES
# ============================================================

cat("\nCreating historical figures...\n")

# ------------------------------------------------------------
# FIGURE 1 — AGREEMENT
# ------------------------------------------------------------

global_df$time_index <-
  seq_len(
    nrow(global_df)
  )

p1 <- ggplot(
  global_df,
  aes(
    x = time_index,
    y = agreement_percent
  )
) +
  geom_line(
    linewidth = 0.8
  ) +
  geom_point(
    size = 1.5
  ) +
  scale_x_continuous(
    breaks =
      global_df$time_index[
        seq(
          1,
          nrow(global_df),
          by = 5
        )
      ],
    labels =
      global_df$year[
        seq(
          1,
          nrow(global_df),
          by = 5
        )
      ]
  ) +
  labs(
    title =
      "HYDE 3.2 vs HYDE 3.5 Anthrome Agreement",
    subtitle =
      "All 75 historical time slices",
    x = "Time slice",
    y = "Agreement (%)"
  ) +
  theme_minimal(
    base_size = 14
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
    "ALL_75_global_agreement.png"
  ),
  p1,
  width = 16,
  height = 8,
  dpi = 300
)

# ------------------------------------------------------------
# FIGURE 2 — DIFFERENCE
# ------------------------------------------------------------

p2 <- ggplot(
  global_df,
  aes(
    x = time_index,
    y = difference_percent
  )
) +
  geom_line(
    linewidth = 0.8
  ) +
  geom_point(
    size = 1.5
  ) +
  scale_x_continuous(
    breaks =
      global_df$time_index[
        seq(
          1,
          nrow(global_df),
          by = 5
        )
      ],
    labels =
      global_df$year[
        seq(
          1,
          nrow(global_df),
          by = 5
        )
      ]
  ) +
  labs(
    title =
      "HYDE 3.2 vs HYDE 3.5 Anthrome Difference",
    subtitle =
      "All 75 historical time slices",
    x = "Time slice",
    y = "Different cells (%)"
  ) +
  theme_minimal(
    base_size = 14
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
    "ALL_75_global_difference.png"
  ),
  p2,
  width = 16,
  height = 8,
  dpi = 300
)

# ------------------------------------------------------------
# FIGURE 3 — REGIONAL DIFFERENCE THROUGH TIME
# ------------------------------------------------------------

p3 <- ggplot(
  regional_df,
  aes(
    x = year,
    y = difference_percent,
    group = region
  )
) +
  geom_line(
    linewidth = 0.7
  ) +
  labs(
    title =
      "HYDE 3.2 vs HYDE 3.5 Difference by Region",
    subtitle =
      "Historical time series",
    x = "Time slice",
    y = "Different cells (%)",
    group = "Region"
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
    "ALL_75_regional_difference.png"
  ),
  p3,
  width = 16,
  height = 9,
  dpi = 300
)

# ------------------------------------------------------------
# FIGURE 4 — CLASS DIFFERENCE THROUGH TIME
# ------------------------------------------------------------

p4 <- ggplot(
  class_df,
  aes(
    x = year,
    y = difference_percent,
    group = anthrome_name
  )
) +
  geom_line(
    linewidth = 0.5
  ) +
  labs(
    title =
      "Anthrome-Class Difference Through Time",
    subtitle =
      "HYDE 3.2 vs HYDE 3.5",
    x = "Time slice",
    y = "Difference within original class (%)"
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
    "ALL_75_class_difference.png"
  ),
  p4,
  width = 16,
  height = 10,
  dpi = 300
)

# ------------------------------------------------------------
# PROFESSIONAL SUMMARY
# ------------------------------------------------------------

sink(
  file.path(
    out_dir,
    "ALL_75_professional_summary.txt"
  )
)

cat(
  "HYDE 3.2 vs HYDE 3.5 ANTHROMES\n"
)
cat(
  "FULL 75-TIME-SLICE COMPARISON\n"
)
cat(
  "====================================\n\n"
)

cat(
  "Number of historical time slices:",
  nrow(global_df),
  "\n"
)

cat(
  "DGG cells per time slice:",
  unique(
    global_df$total_cells
  ),
  "\n\n"
)

cat(
  "LOWEST AGREEMENT:\n"
)

print(
  largest_difference_years %>%
    head(10),
  row.names = FALSE
)

cat(
  "\n\nHIGHEST AGREEMENT:\n"
)

print(
  global_df %>%
    arrange(
      desc(
        agreement_percent
      )
    ) %>%
    head(10),
  row.names = FALSE
)

cat(
  "\n\nTOP TRANSITIONS ACROSS ALL YEARS:\n"
)

print(
  top_transitions_all %>%
    head(30),
  row.names = FALSE
)

cat(
  "\n\nCLASSES WITH MOST TOTAL CHANGES:\n"
)

print(
  class_change_summary %>%
    head(20),
  row.names = FALSE
)

cat(
  "\n\nREGIONS WITH HIGHEST MEAN DIFFERENCE:\n"
)

print(
  regional_summary,
  row.names = FALSE
)

sink()

# ============================================================
# FINAL STATUS
# ============================================================

cat("\n")
cat("============================================================\n")
cat(" FULL HISTORICAL ANALYSIS COMPLETE\n")
cat("============================================================\n\n")

cat(
  "Time slices analyzed:",
  nrow(global_df),
  "\n"
)

cat(
  "Output directory:\n  ",
  out_dir,
  "\n\n"
)

cat(
  "Figure directory:\n  ",
  fig_dir,
  "\n\n"
)

cat(
  "Key outputs:\n"
)

cat(
  "  ALL_75_global_comparison.csv\n"
)

cat(
  "  ALL_75_class_comparison.csv\n"
)

cat(
  "  ALL_75_transitions.csv\n"
)

cat(
  "  ALL_75_regional_comparison.csv\n"
)

cat(
  "  ALL_75_top_transitions.csv\n"
)

cat(
  "  ALL_75_largest_difference_years.csv\n"
)

cat(
  "  ALL_75_professional_summary.txt\n\n"
)

cat(
  "Figures:\n"
)

cat(
  "  ALL_75_global_agreement.png\n"
)

cat(
  "  ALL_75_global_difference.png\n"
)

cat(
  "  ALL_75_regional_difference.png\n"
)

cat(
  "  ALL_75_class_difference.png\n"
)

cat("\n")