# ============================================================
# 32_compare_2017_old_vs_new.R
# HYDE 3.2 vs HYDE 3.5 — SAME-YEAR 2017 COMPARISON
# ============================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(ggplot2)
  library(tidyr)
})

cat("\n============================================\n")
cat("HYDE 3.2 vs HYDE 3.5 — 2017 COMPARISON\n")
cat("============================================\n\n")

# ------------------------------------------------------------
# PATHS
# ------------------------------------------------------------

old_file <- "../Original_compendium/output/an12_dgg_baseline_reproduced.csv"
new_file <- "test_results/hyde35_2017AD_anthromes.rds"

out_dir <- "test_results/2017_comparison"
fig_dir <- "figures/2017_comparison"

dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------
# LOAD DATA
# ------------------------------------------------------------

cat("Loading HYDE 3.2 baseline...\n")
old <- read.csv(old_file, check.names = FALSE)

cat("Loading HYDE 3.5 2017...\n")
new <- readRDS(new_file)

cat("Old dimensions:", paste(dim(old), collapse = " x "), "\n")
cat("New dimensions:", paste(dim(new), collapse = " x "), "\n\n")

# ------------------------------------------------------------
# PREPARE COMMON TABLE
# ------------------------------------------------------------

old2017 <- old %>%
  select(id, old_anthrome = `2017AD`) %>%
  mutate(id = as.numeric(id))

new2017 <- new %>%
  select(
    ANL12_ID,
    land_area,
    region,
    country,
    pot_veg,
    new_anthrome = anthrome
  ) %>%
  mutate(ANL12_ID = as.numeric(ANL12_ID))

cat("Joining datasets by DGG cell ID...\n")

comparison <- old2017 %>%
  inner_join(new2017, by = c("id" = "ANL12_ID"))

cat("Matched cells:", nrow(comparison), "\n")

if (nrow(comparison) != nrow(old)) {
  stop("ERROR: Not all DGG cells matched.")
}

cat("All cells successfully matched.\n\n")

# ------------------------------------------------------------
# BASIC QUALITY CHECK
# ------------------------------------------------------------

cat("===== QUALITY CHECK =====\n")
cat("Cells:", nrow(comparison), "\n")
cat("Old unique classes:", length(unique(comparison$old_anthrome)), "\n")
cat("New unique classes:", length(unique(comparison$new_anthrome)), "\n")
cat("Old classes:", paste(sort(unique(comparison$old_anthrome)), collapse = ", "), "\n")
cat("New classes:", paste(sort(unique(comparison$new_anthrome)), collapse = ", "), "\n\n")

comparison <- comparison %>%
  mutate(
    changed = old_anthrome != new_anthrome
  )

# ------------------------------------------------------------
# 1. OVERALL AGREEMENT
# ------------------------------------------------------------

total_cells <- nrow(comparison)
matching_cells <- sum(!comparison$changed, na.rm = TRUE)
different_cells <- sum(comparison$changed, na.rm = TRUE)

agreement_pct <- 100 * matching_cells / total_cells
difference_pct <- 100 * different_cells / total_cells

overall <- data.frame(
  year = 2017,
  total_cells = total_cells,
  matching_cells = matching_cells,
  different_cells = different_cells,
  agreement_percent = agreement_pct,
  difference_percent = difference_pct
)

write_csv(
  overall,
  file.path(out_dir, "2017_overall_agreement.csv")
)

cat("===== OVERALL 2017 RESULT =====\n")
cat("Agreement:", round(agreement_pct, 4), "%\n")
cat("Difference:", round(difference_pct, 4), "%\n\n")

# ------------------------------------------------------------
# 2. CLASS-BY-CLASS COUNTS
# ------------------------------------------------------------

old_counts <- comparison %>%
  count(old_anthrome, name = "old_cells") %>%
  rename(anthrome = old_anthrome)

new_counts <- comparison %>%
  count(new_anthrome, name = "new_cells") %>%
  rename(anthrome = new_anthrome)

class_counts <- full_join(
  old_counts,
  new_counts,
  by = "anthrome"
) %>%
  replace_na(list(old_cells = 0, new_cells = 0)) %>%
  mutate(
    cell_change = new_cells - old_cells,
    percent_change = 100 * cell_change / pmax(old_cells, 1)
  ) %>%
  arrange(anthrome)

write_csv(
  class_counts,
  file.path(out_dir, "2017_class_counts.csv")
)

# ------------------------------------------------------------
# 3. CLASS-LEVEL AGREEMENT
# ------------------------------------------------------------

class_agreement <- comparison %>%
  group_by(old_anthrome) %>%
  summarise(
    old_cells = n(),
    cells_unchanged = sum(old_anthrome == new_anthrome),
    cells_changed = sum(old_anthrome != new_anthrome),
    agreement_percent =
      100 * cells_unchanged / old_cells,
    difference_percent =
      100 * cells_changed / old_cells,
    .groups = "drop"
  ) %>%
  arrange(desc(difference_percent))

write_csv(
  class_agreement,
  file.path(out_dir, "2017_class_agreement.csv")
)

# ------------------------------------------------------------
# 4. TRANSITION MATRIX
# ------------------------------------------------------------

transition_matrix <- comparison %>%
  count(old_anthrome, new_anthrome, name = "cells") %>%
  arrange(old_anthrome, desc(cells))

write_csv(
  transition_matrix,
  file.path(out_dir, "2017_transition_matrix.csv")
)

# Wide transition matrix

transition_wide <- transition_matrix %>%
  pivot_wider(
    names_from = new_anthrome,
    values_from = cells,
    values_fill = 0,
    names_prefix = "new_"
  ) %>%
  arrange(old_anthrome)

write_csv(
  transition_wide,
  file.path(out_dir, "2017_transition_matrix_wide.csv")
)

# ------------------------------------------------------------
# 5. ONLY CHANGED CELLS
# ------------------------------------------------------------

changed <- comparison %>%
  filter(changed)

write_csv(
  changed,
  file.path(out_dir, "2017_changed_cells.csv")
)

cat("Changed cells:", nrow(changed), "\n\n")

# ------------------------------------------------------------
# 6. MOST COMMON TRANSITIONS
# ------------------------------------------------------------

top_transitions <- transition_matrix %>%
  filter(old_anthrome != new_anthrome) %>%
  arrange(desc(cells))

write_csv(
  top_transitions,
  file.path(out_dir, "2017_top_transitions.csv")
)

cat("===== TOP 20 TRANSITIONS =====\n")
print(head(top_transitions, 20))
cat("\n")

# ------------------------------------------------------------
# 7. AREA COMPARISON
# ------------------------------------------------------------

# land_area comes from the HYDE 3.5 DGG table.
# The same DGG cell area is used for both classifications,
# allowing a direct area comparison.

area_old <- comparison %>%
  group_by(old_anthrome) %>%
  summarise(
    area_km2 = sum(land_area, na.rm = TRUE),
    cells = n(),
    .groups = "drop"
  ) %>%
  rename(anthrome = old_anthrome) %>%
  mutate(dataset = "HYDE 3.2")

area_new <- comparison %>%
  group_by(new_anthrome) %>%
  summarise(
    area_km2 = sum(land_area, na.rm = TRUE),
    cells = n(),
    .groups = "drop"
  ) %>%
  rename(anthrome = new_anthrome) %>%
  mutate(dataset = "HYDE 3.5")

area_comparison <- bind_rows(area_old, area_new) %>%
  arrange(anthrome, dataset)

write_csv(
  area_comparison,
  file.path(out_dir, "2017_area_comparison.csv")
)

# ------------------------------------------------------------
# 8. AREA CHANGE BY CLASS
# ------------------------------------------------------------

area_change <- area_old %>%
  select(
    anthrome,
    old_area_km2 = area_km2
  ) %>%
  full_join(
    area_new %>%
      select(
        anthrome,
        new_area_km2 = area_km2
      ),
    by = "anthrome"
  ) %>%
  replace_na(list(
    old_area_km2 = 0,
    new_area_km2 = 0
  )) %>%
  mutate(
    area_change_km2 = new_area_km2 - old_area_km2,
    percent_change =
      100 * area_change_km2 /
      pmax(old_area_km2, 1)
  ) %>%
  arrange(desc(abs(area_change_km2)))

write_csv(
  area_change,
  file.path(out_dir, "2017_area_change_by_class.csv")
)

# ------------------------------------------------------------
# 9. REGIONAL ANALYSIS
# ------------------------------------------------------------

regional <- comparison %>%
  group_by(region) %>%
  summarise(
    total_cells = n(),
    matching_cells = sum(!changed),
    changed_cells = sum(changed),
    agreement_percent =
      100 * matching_cells / total_cells,
    difference_percent =
      100 * changed_cells / total_cells,
    land_area_km2 =
      sum(land_area, na.rm = TRUE),
    changed_area_km2 =
      sum(land_area[changed], na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(desc(difference_percent))

write_csv(
  regional,
  file.path(out_dir, "2017_regional_analysis.csv")
)

cat("===== REGIONAL ANALYSIS =====\n")
print(regional)
cat("\n")

# ------------------------------------------------------------
# 10. COUNTRY-LEVEL ANALYSIS
# ------------------------------------------------------------

country_analysis <- comparison %>%
  group_by(country) %>%
  summarise(
    total_cells = n(),
    matching_cells = sum(!changed),
    changed_cells = sum(changed),
    agreement_percent =
      100 * matching_cells / total_cells,
    difference_percent =
      100 * changed_cells / total_cells,
    land_area_km2 =
      sum(land_area, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(desc(changed_cells))

write_csv(
  country_analysis,
  file.path(out_dir, "2017_country_analysis.csv")
)

# ------------------------------------------------------------
# 11. POTENTIAL VEGETATION / BIOME PROXY ANALYSIS
# ------------------------------------------------------------

# pot_veg is preserved exactly as supplied by the Anthromes
# DGG input. We do NOT assign biome names without an official
# lookup table.

potveg_analysis <- comparison %>%
  group_by(pot_veg) %>%
  summarise(
    total_cells = n(),
    matching_cells = sum(!changed),
    changed_cells = sum(changed),
    agreement_percent =
      100 * matching_cells / total_cells,
    difference_percent =
      100 * changed_cells / total_cells,
    land_area_km2 =
      sum(land_area, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(desc(difference_percent))

write_csv(
  potveg_analysis,
  file.path(out_dir, "2017_potential_vegetation_analysis.csv")
)

# ------------------------------------------------------------
# 12. FIGURE — OVERALL AGREEMENT
# ------------------------------------------------------------

p1 <- ggplot(overall, aes(
  x = factor(year),
  y = agreement_percent
)) +
  geom_col() +
  geom_text(
    aes(label = sprintf("%.2f%%", agreement_percent)),
    vjust = -0.4,
    size = 5
  ) +
  coord_cartesian(
    ylim = c(0, 100)
  ) +
  labs(
    title = "HYDE 3.2 vs HYDE 3.5 Anthrome Agreement",
    subtitle = "Same-year comparison: 2017",
    x = "Year",
    y = "Agreement (%)"
  ) +
  theme_minimal(base_size = 14)

ggsave(
  file.path(fig_dir, "2017_overall_agreement.png"),
  p1,
  width = 10,
  height = 7,
  dpi = 300
)

# ------------------------------------------------------------
# 13. FIGURE — CLASS AGREEMENT
# ------------------------------------------------------------

p2 <- ggplot(
  class_agreement,
  aes(
    x = factor(old_anthrome),
    y = agreement_percent
  )
) +
  geom_col() +
  geom_text(
    aes(label = sprintf("%.1f", agreement_percent)),
    vjust = -0.3,
    size = 3.5
  ) +
  coord_cartesian(
    ylim = c(0, 105)
  ) +
  labs(
    title = "Anthrome-Class Agreement",
    subtitle = "HYDE 3.2 vs HYDE 3.5 — 2017",
    x = "HYDE 3.2 Anthrome class",
    y = "Agreement (%)"
  ) +
  theme_minimal(base_size = 13)

ggsave(
  file.path(fig_dir, "2017_class_agreement.png"),
  p2,
  width = 13,
  height = 8,
  dpi = 300
)

# ------------------------------------------------------------
# 14. FIGURE — AREA CHANGE
# ------------------------------------------------------------

p3 <- ggplot(
  area_change,
  aes(
    x = factor(anthrome),
    y = area_change_km2
  )
) +
  geom_col() +
  geom_hline(
    yintercept = 0,
    linewidth = 0.5
  ) +
  labs(
    title = "Anthrome Area Change",
    subtitle = "HYDE 3.5 minus HYDE 3.2 — 2017",
    x = "Anthrome class",
    y = "Area change (km²)"
  ) +
  theme_minimal(base_size = 13)

ggsave(
  file.path(fig_dir, "2017_area_change.png"),
  p3,
  width = 13,
  height = 8,
  dpi = 300
)

# ------------------------------------------------------------
# 15. FIGURE — TOP TRANSITIONS
# ------------------------------------------------------------

top20 <- top_transitions %>%
  head(20) %>%
  mutate(
    transition =
      paste0(
        old_anthrome,
        " → ",
        new_anthrome
      )
  )

p4 <- ggplot(
  top20,
  aes(
    x = reorder(transition, cells),
    y = cells
  )
) +
  geom_col() +
  coord_flip() +
  labs(
    title = "Most Common Anthrome Transitions",
    subtitle = "HYDE 3.2 → HYDE 3.5 — 2017",
    x = "Transition",
    y = "Number of DGG cells"
  ) +
  theme_minimal(base_size = 13)

ggsave(
  file.path(fig_dir, "2017_top_transitions.png"),
  p4,
  width = 12,
  height = 10,
  dpi = 300
)

# ------------------------------------------------------------
# 16. SUMMARY REPORT
# ------------------------------------------------------------

sink(file.path(out_dir, "2017_summary.txt"))

cat("HYDE 3.2 vs HYDE 3.5 — 2017 SAME-YEAR COMPARISON\n")
cat("=================================================\n\n")

cat("Total DGG cells:", total_cells, "\n")
cat("Matching cells:", matching_cells, "\n")
cat("Changed cells:", different_cells, "\n")
cat("Agreement:", round(agreement_pct, 4), "%\n")
cat("Difference:", round(difference_pct, 4), "%\n\n")

cat("Unique old classes:\n")
print(sort(unique(comparison$old_anthrome)))

cat("\nUnique new classes:\n")
print(sort(unique(comparison$new_anthrome)))

cat("\n\nTOP 20 TRANSITIONS:\n")
print(head(top_transitions, 20))

cat("\n\nREGIONAL ANALYSIS:\n")
print(regional)

cat("\n\nPOTENTIAL VEGETATION ANALYSIS:\n")
print(potveg_analysis)

cat("\n\nLARGEST AREA CHANGES:\n")
print(head(area_change, 20))

sink()

# ------------------------------------------------------------
# FINAL STATUS
# ------------------------------------------------------------

cat("\n============================================\n")
cat("2017 COMPARISON COMPLETE\n")
cat("============================================\n\n")

cat("Agreement:", round(agreement_pct, 4), "%\n")
cat("Difference:", round(difference_pct, 4), "%\n\n")

cat("Outputs:\n")
cat("  ", out_dir, "\n")
cat("  ", fig_dir, "\n\n")

cat("Files generated successfully.\n")