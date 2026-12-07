library(dplyr)
library(readr)

cat("\n============================================================\n")
cat(" HYDE 3.2 vs HYDE 3.5 â€” 2017 RECONCILIATION AUDIT\n")
cat("============================================================\n\n")

out <- "test_results/PAPER_RECONCILIATION"
dir.create(out, recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------
# A. HISTORICAL COMPARISON
# ------------------------------------------------------------

historical <- read_csv(
  "test_results/full_historical_comparison/ALL_75_global_comparison.csv",
  show_col_types = FALSE
)

h2017 <- historical %>%
  filter(year == "2017AD")

# ------------------------------------------------------------
# B. TRANSITION DATASET
# ------------------------------------------------------------

transition_map <- readRDS(
  "FINAL_FOR_ERLE/2025_COMPARISON/anthromes_2017_2025_map_data.rds"
)

t2017 <- transition_map %>%
  mutate(
    changed = anthrome_2017 != anthrome_2025
  )

# ------------------------------------------------------------
# C. RECONSTRUCTED HYDE 3.2
# ------------------------------------------------------------

reconstructed <- readRDS(
  "test_results/hyde32_2017AD_dgg_reconstructed.rds"
)

# Load HYDE 3.5 2017
hyde35 <- readRDS(
  "test_results/hyde35_2017AD_dgg.rds"
)

# ------------------------------------------------------------
# D. REPORT BASIC COUNTS
# ------------------------------------------------------------

results <- data.frame(
  source = c(
    "Historical comparison",
    "2017 transition map",
    "Reconstructed HYDE32 vs HYDE35"
  ),
  total_cells = c(
    h2017$total_cells,
    nrow(t2017),
    nrow(reconstructed)
  ),
  changed_cells = c(
    h2017$changed_cells,
    sum(t2017$changed),
    NA
  ),
  difference_percent = c(
    h2017$difference_percent,
    100 * mean(t2017$changed),
    NA
  )
)

# ------------------------------------------------------------
# E. RECONSTRUCT HYDE32 CLASSIFICATION
# ------------------------------------------------------------

# Match IDs
recon <- reconstructed %>%
  rename(ANL12_ID = ANL12_ID)

h35 <- hyde35 %>%
  select(
    ANL12_ID,
    anthrome = any_of("anthrome")
  )

if (!"anthrome" %in% names(h35)) {
  h35 <- transition_map %>%
    select(
      ANL12_ID,
      anthrome = anthrome_2025
    )
}

# The reconstructed HYDE32 file contains inputs, not necessarily
# the classification, so use the already validated 2017 HYDE32
# classification from the transition dataset.
recon_class <- transition_map %>%
  select(
    ANL12_ID,
    anthrome_2017
  )

recon_check <- transition_map %>%
  select(
    ANL12_ID,
    anthrome_2017,
    anthrome_2025
  ) %>%
  mutate(
    changed = anthrome_2017 != anthrome_2025
  )

# ------------------------------------------------------------
# F. ID-LEVEL COMPARISON
# ------------------------------------------------------------

historical_ids <- NULL

# Try to locate the historical 2017 cell-level comparison
candidate_files <- c(
  "test_results/full_historical_comparison/ALL_75_CELL_COMPARISON_2017.csv",
  "test_results/full_historical_comparison/2017_COMPARISON.csv",
  "test_results/full_historical_comparison/ALL_75_TRANSITIONS.csv"
)

existing <- candidate_files[file.exists(candidate_files)]

cat("Historical cell-level candidate files found:\n")
if (length(existing) > 0) {
  print(existing)
} else {
  cat("None found.\n")
}

# ------------------------------------------------------------
# G. TRANSITION SUMMARY
# ------------------------------------------------------------

transition_summary <- t2017 %>% select(-geometry) %>%
  count(
    anthrome_2017,
    anthrome_2025,
    name = "cells"
  ) %>%
  arrange(desc(cells))

# ------------------------------------------------------------
# H. SAVE EVERYTHING
# ------------------------------------------------------------

write_csv(
  results,
  file.path(out, "2017_SOURCE_RECONCILIATION.csv")
)

write_csv(
  transition_summary,
  file.path(out, "2017_TRANSITION_COUNTS.csv")
)

writeLines(
  c(
    "HYDE 3.2 vs HYDE 3.5 â€” 2017 RECONCILIATION",
    "==============================================",
    "",
    capture.output(print(results)),
    "",
    "2017 transition-map summary:",
    paste("Total cells:", nrow(t2017)),
    paste("Changed cells:", sum(t2017$changed)),
    paste("Difference %:", 100 * mean(t2017$changed)),
    "",
    "Historical comparison summary:",
    paste("Total cells:", h2017$total_cells),
    paste("Changed cells:", h2017$changed_cells),
    paste("Difference %:", h2017$difference_percent),
    "",
    "Candidate cell-level files:",
    ifelse(length(existing) > 0, existing, "NONE")
  ),
  file.path(out, "2017_RECONCILIATION_REPORT.txt")
)

cat("\n============================================================\n")
cat(" RECONCILIATION COMPLETE\n")
cat("============================================================\n\n")

print(results)

cat("\nFiles written to:\n")
cat(normalizePath(out), "\n")
