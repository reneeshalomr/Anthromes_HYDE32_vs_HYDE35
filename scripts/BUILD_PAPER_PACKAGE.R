library(readr)
library(dplyr)

out <- "FINAL_FOR_ERLE/PAPER_PACKAGE"
dir.create(out, recursive=TRUE, showWarnings=FALSE)

global2017 <- read_csv(
  "test_results/2017_comparison/2017_overall_agreement.csv",
  show_col_types=FALSE
)

transitions <- read_csv(
  "test_results/2017_comparison/2017_top_transitions.csv",
  show_col_types=FALSE
)

historical <- read_csv(
  "test_results/full_historical_comparison/ALL_75_global_comparison.csv",
  show_col_types=FALSE
)

regional2017 <- read_csv(
  "test_results/2017_comparison/2017_regional_analysis.csv",
  show_col_types=FALSE
)

historical_regional <- read_csv(
  "test_results/named_region_potveg_analysis/ALL_75_NAMED_REGIONAL_COMPARISON.csv",
  show_col_types=FALSE
)

update2025 <- read_csv(
  "test_results/anthromes_2017_to_2025_comparison.csv",
  show_col_types=FALSE
)

changed2017 <- as.numeric(global2017$different_cells[1])
transition_total <- sum(as.numeric(transitions$cells), na.rm=TRUE)
changed2025 <- sum(as.logical(update2025$changed), na.rm=TRUE)

cat("\n========================================\n")
cat("ANTHROMES PAPER SOURCE AUDIT\n")
cat("========================================\n\n")

cat("HYDE 3.2 vs HYDE 3.5 - 2017\n")
cat("----------------------------------------\n")
cat("Total cells:", format(global2017$total_cells[1], big.mark=","), "\n")
cat("Matching cells:", format(global2017$matching_cells[1], big.mark=","), "\n")
cat("Different cells:", format(changed2017, big.mark=","), "\n")
cat("Agreement:", round(global2017$agreement_percent[1], 5), "%\n")
cat("Difference:", round(global2017$difference_percent[1], 5), "%\n\n")

cat("TRANSITION SOURCE\n")
cat("----------------------------------------\n")
cat("File: 2017_top_transitions.csv\n")
cat("Transition types:", nrow(transitions), "\n")
cat("Transition cells:", format(transition_total, big.mark=","), "\n")
cat("Matches changed-cell total:", transition_total == changed2017, "\n\n")

top10 <- transitions %>%
  arrange(desc(cells)) %>%
  slice_head(n=10) %>%
  mutate(
    pct_changed = cells / changed2017 * 100,
    cumulative_pct = cumsum(pct_changed)
  )

write_csv(
  top10,
  file.path(out, "TOP10_2017_HYDE_TRANSITIONS.csv")
)

historical_summary <- historical %>%
  summarise(
    time_slices = n(),
    earliest_difference = first(difference_percent),
    maximum_difference = max(difference_percent, na.rm=TRUE),
    maximum_difference_year = year[which.max(difference_percent)],
    final_difference = difference_percent[year == "2017"][1]
  )

write_csv(
  historical_summary,
  file.path(out, "HISTORICAL_GLOBAL_SUMMARY.csv")
)

write_csv(
  regional2017,
  file.path(out, "REGIONAL_2017_RESULTS.csv")
)

write_csv(
  historical_regional,
  file.path(out, "HISTORICAL_REGIONAL_RESULTS.csv")
)

writeLines(
  c(
    "ANTHROMES 2025 PAPER - SOURCE OF TRUTH",
    "========================================",
    "",
    "PRIMARY COMPARISON",
    "HYDE 3.2 vs HYDE 3.5, 2017",
    paste0("Total cells: ", format(global2017$total_cells[1], big.mark=",")),
    paste0("Matching cells: ", format(global2017$matching_cells[1], big.mark=",")),
    paste0("Different cells: ", format(changed2017, big.mark=",")),
    paste0("Agreement: ", round(global2017$agreement_percent[1], 5), "%"),
    paste0("Difference: ", round(global2017$difference_percent[1], 5), "%"),
    "",
    "AUTHORITATIVE TRANSITION FILE",
    "test_results/2017_comparison/2017_top_transitions.csv",
    paste0("Transition types: ", nrow(transitions)),
    paste0("Transition cells: ", format(transition_total, big.mark=",")),
    "",
    "HISTORICAL COMPARISON",
    paste0("Time slices: ", nrow(historical)),
    paste0("Maximum difference: ", round(max(historical$difference_percent), 5), "%"),
    paste0("Maximum year: ", historical$year[which.max(historical$difference_percent)]),
    paste0("2017 difference: ", round(historical$difference_percent[historical$year == "2017"][1], 5), "%"),
    "",
    "SEPARATE 2017 TO 2025 ANALYSIS",
    paste0("Changed cells: ", format(changed2025, big.mark=",")),
    paste0("Difference: ", round(changed2025 / nrow(update2025) * 100, 5), "%"),
    "",
    "IMPORTANT:",
    "The HYDE 3.2 vs HYDE 3.5 comparison is separate from",
    "the 2017 to 2025 comparison.",
    "",
    "The 147-transition file is NOT the authoritative",
    "HYDE 3.2 vs HYDE 3.5 transition source."
  ),
  file.path(out, "SOURCE_OF_TRUTH.txt")
)

cat("========================================\n")
cat("PAPER PACKAGE CREATED\n")
cat("========================================\n")
cat("2017 HYDE difference:", round(global2017$difference_percent[1], 5), "%\n")
cat("Changed cells:", format(changed2017, big.mark=","), "\n")
cat("Transition types:", nrow(transitions), "\n")
cat("Transition cells:", format(transition_total, big.mark=","), "\n")
cat("Transition total matches:", transition_total == changed2017, "\n")
cat("Historical slices:", nrow(historical), "\n")
cat("2017 to 2025 difference:", round(changed2025 / nrow(update2025) * 100, 5), "%\n")
cat("\nOutput folder:", out, "\n")
