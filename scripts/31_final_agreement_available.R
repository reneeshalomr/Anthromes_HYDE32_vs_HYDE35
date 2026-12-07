library(readr)
library(dplyr)
library(ggplot2)

cat("\n============================================\n")
cat("GLOBAL OLD vs NEW ANTHROMES AGREEMENT\n")
cat("HYDE 3.2 baseline vs HYDE 3.5\n")
cat("AUTOMATED ALL AVAILABLE TIME SLICES\n")
cat("============================================\n\n")

project <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025"

old_file <- file.path(
  project,
  "..",
  "Original_compendium",
  "output",
  "an12_dgg_baseline_reproduced.csv"
)

results_dir <- file.path(project, "test_results")
figure_dir <- file.path(project, "figures")

# -------------------------------------------------
# 1. Read old baseline
# -------------------------------------------------

old <- read_csv(
  old_file,
  show_col_types = FALSE
)

old_names <- names(old)
old_years <- setdiff(old_names, "id")

cat("Old baseline loaded.\n")
cat("Cells:", nrow(old), "\n")
cat("Old time slices:", length(old_years), "\n\n")

# -------------------------------------------------
# 2. Find ALL completed HYDE 3.5 classifications
# -------------------------------------------------

rds_files <- list.files(
  results_dir,
  pattern = "^hyde35_.*_anthromes\\.rds$",
  full.names = TRUE
)

cat("HYDE 3.5 classification files found:", length(rds_files), "\n\n")

# -------------------------------------------------
# 3. Match files to old baseline automatically
# -------------------------------------------------

results <- list()

for (new_file in rds_files) {

  filename <- basename(new_file)

  # Extract time slice
  yr <- sub(
    "^hyde35_(.*)_anthromes\\.rds$",
    "\\1",
    filename
  )

  # Only compare years that exist in old baseline
  if (!(yr %in% old_years)) {
    cat("[SKIP] ", yr, " - not present in old baseline\n", sep = "")
    next
  }

  cat("--------------------------------------------\n")
  cat("PROCESSING:", yr, "\n")

  # Read only required columns
  new_data <- readRDS(new_file) %>%
    select(ANL12_ID, anthrome)

  old_data <- old %>%
    select(
      id,
      all_of(yr)
    ) %>%
    rename(
      ANL12_ID = id,
      old_anthrome = all_of(yr)
    )

  comparison <- old_data %>%
    inner_join(
      new_data,
      by = "ANL12_ID"
    )

  total <- nrow(comparison)

  same <- sum(
    comparison$old_anthrome == comparison$anthrome,
    na.rm = TRUE
  )

  changed <- sum(
    comparison$old_anthrome != comparison$anthrome,
    na.rm = TRUE
  )

  agreement <- 100 * same / total
  difference <- 100 * changed / total

  cat("Cells compared:", format(total, big.mark = ","), "\n")
  cat("Same:", format(same, big.mark = ","), "\n")
  cat("Changed:", format(changed, big.mark = ","), "\n")
  cat("Agreement:", round(agreement, 4), "%\n")
  cat("Difference:", round(difference, 4), "%\n")

  results[[length(results) + 1]] <- data.frame(
    time_slice = yr,
    cells_compared = total,
    same = same,
    changed = changed,
    agreement_percent = agreement,
    difference_percent = difference
  )
}

# -------------------------------------------------
# 4. Combine results
# -------------------------------------------------

results <- bind_rows(results)

# Put time slices in chronological order
time_order <- old_years

results$time_slice <- factor(
  results$time_slice,
  levels = time_order
)

results <- results %>%
  arrange(time_slice)

# -------------------------------------------------
# 5. Save results
# -------------------------------------------------

output_csv <- file.path(
  results_dir,
  "global_old_new_agreement_ALL_AVAILABLE.csv"
)

write_csv(
  results,
  output_csv
)

# -------------------------------------------------
# 6. Print summary
# -------------------------------------------------

cat("\n============================================\n")
cat("AGREEMENT ANALYSIS COMPLETE\n")
cat("============================================\n\n")

cat(
  "Time slices compared:",
  nrow(results),
  "of",
  length(old_years),
  "\n\n"
)

print(
  results %>%
    mutate(
      agreement_percent = round(agreement_percent, 4),
      difference_percent = round(difference_percent, 4)
    )
)

missing_years <- setdiff(
  old_years,
  as.character(results$time_slice)
)

cat("\n============================================\n")
cat("MISSING TIME SLICES\n")
cat("============================================\n")

if (length(missing_years) == 0) {
  cat("NONE - all old baseline time slices are available.\n")
} else {
  cat(
    length(missing_years),
    "time slices are not yet classified.\n\n"
  )
  cat(
    paste(missing_years, collapse = ", "),
    "\n"
  )
}

# -------------------------------------------------
# 7. Agreement chart
# -------------------------------------------------

# Convert BC/AD labels to ordered numeric positions
results$position <- match(
  as.character(results$time_slice),
  old_years
)

p <- ggplot(
  results,
  aes(
    x = position,
    y = agreement_percent,
    group = 1
  )
) +
  geom_line(
    linewidth = 1
  ) +
  geom_point(
    size = 2.8
  ) +
  scale_x_continuous(
    breaks = results$position,
    labels = as.character(results$time_slice)
  ) +
  scale_y_continuous(
    limits = c(0, 100),
    breaks = seq(0, 100, 10),
    expand = expansion(mult = c(0, 0.04))
  ) +
  labs(
    title = "Global Agreement Between Old and New Anthromes",
    subtitle = "HYDE 3.2 baseline vs. HYDE 3.5",
    x = "Time slice",
    y = "Agreement (%)"
  ) +
  theme_minimal(
    base_size = 14
  ) +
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
    axis.title = element_text(
      size = 14,
      face = "bold"
    ),
    axis.text.x = element_text(
      size = 9,
      angle = 45,
      hjust = 1
    ),
    axis.text.y = element_text(
      size = 11
    ),
    panel.grid.minor = element_blank(),
    plot.margin = margin(
      15, 20, 15, 20
    )
  )

output_png <- file.path(
  figure_dir,
  "global_old_new_agreement_ALL_AVAILABLE.png"
)

ggsave(
  output_png,
  p,
  width = 18,
  height = 9,
  dpi = 300,
  bg = "white"
)

# -------------------------------------------------
# 8. Also create difference chart
# -------------------------------------------------

p_difference <- ggplot(
  results,
  aes(
    x = position,
    y = difference_percent,
    group = 1
  )
) +
  geom_line(
    linewidth = 1
  ) +
  geom_point(
    size = 2.8
  ) +
  scale_x_continuous(
    breaks = results$position,
    labels = as.character(results$time_slice)
  ) +
  scale_y_continuous(
    limits = c(0, 100),
    breaks = seq(0, 100, 10),
    expand = expansion(mult = c(0, 0.04))
  ) +
  labs(
    title = "Global Difference Between Old and New Anthromes",
    subtitle = "HYDE 3.2 baseline vs. HYDE 3.5",
    x = "Time slice",
    y = "Difference (%)"
  ) +
  theme_minimal(
    base_size = 14
  ) +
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
    axis.title = element_text(
      size = 14,
      face = "bold"
    ),
    axis.text.x = element_text(
      size = 9,
      angle = 45,
      hjust = 1
    ),
    axis.text.y = element_text(
      size = 11
    ),
    panel.grid.minor = element_blank(),
    plot.margin = margin(
      15, 20, 15, 20
    )
  )

ggsave(
  file.path(
    figure_dir,
    "global_old_new_difference_ALL_AVAILABLE.png"
  ),
  p_difference,
  width = 18,
  height = 9,
  dpi = 300,
  bg = "white"
)

cat("\n============================================\n")
cat("FILES CREATED\n")
cat("============================================\n")
cat(output_csv, "\n")
cat(file.path(
  figure_dir,
  "global_old_new_agreement_ALL_AVAILABLE.png"
), "\n")
cat(file.path(
  figure_dir,
  "global_old_new_difference_ALL_AVAILABLE.png"
), "\n")
cat("\nDONE.\n")