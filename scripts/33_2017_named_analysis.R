# ============================================================
# 33_2017_named_analysis.R
# HYDE 3.2 vs HYDE 3.5 — Named 2017 Analysis
# ============================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(tidyr)
  library(ggplot2)
})

cat("\n============================================\n")
cat("2017 NAMED HYDE 3.2 vs HYDE 3.5 ANALYSIS\n")
cat("============================================\n\n")

# ------------------------------------------------------------
# PATHS
# ------------------------------------------------------------

comparison_file <- "test_results/2017_comparison/2017_changed_cells.csv"
transition_file <- "test_results/2017_comparison/2017_transition_matrix.csv"
regional_file <- "test_results/2017_comparison/2017_regional_analysis.csv"
class_file <- "test_results/2017_comparison/2017_class_counts.csv"
area_file <- "test_results/2017_comparison/2017_area_change_by_class.csv"

out_dir <- "test_results/2017_comparison"
fig_dir <- "figures/2017_comparison"

# ------------------------------------------------------------
# ANTHROME CODE NAMES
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
# LOAD RESULTS
# ------------------------------------------------------------

cat("Loading previous 2017 analysis...\n")

changed <- read_csv(
  comparison_file,
  show_col_types = FALSE
)

transition <- read_csv(
  transition_file,
  show_col_types = FALSE
)

regional <- read_csv(
  regional_file,
  show_col_types = FALSE
)

class_counts <- read_csv(
  class_file,
  show_col_types = FALSE
)

area_change <- read_csv(
  area_file,
  show_col_types = FALSE
)

# ------------------------------------------------------------
# NAME ANTHROME CLASSES
# ------------------------------------------------------------

transition_named <- transition %>%
  mutate(
    old_name = unname(
      anthrome_names[as.character(old_anthrome)]
    ),
    new_name = unname(
      anthrome_names[as.character(new_anthrome)]
    ),
    transition = paste(
      old_name,
      "→",
      new_name
    )
  ) %>%
  arrange(desc(cells))

write_csv(
  transition_named,
  file.path(
    out_dir,
    "2017_transition_matrix_NAMED.csv"
  )
)

# ------------------------------------------------------------
# TOP TRANSITIONS
# ------------------------------------------------------------

top_transitions <- transition_named %>%
  filter(old_anthrome != new_anthrome) %>%
  select(
    old_anthrome,
    old_name,
    new_anthrome,
    new_name,
    transition,
    cells
  ) %>%
  arrange(desc(cells))

write_csv(
  top_transitions,
  file.path(
    out_dir,
    "2017_top_transitions_NAMED.csv"
  )
)

cat("\n===== TOP 25 TRANSITIONS =====\n\n")
print(head(top_transitions, 25), n = 25)

# ------------------------------------------------------------
# CLASS COUNTS WITH NAMES
# ------------------------------------------------------------

class_named <- class_counts %>%
  mutate(
    anthrome_name =
      unname(
        anthrome_names[
          as.character(anthrome)
        ]
      )
  ) %>%
  select(
    anthrome,
    anthrome_name,
    everything()
  )

write_csv(
  class_named,
  file.path(
    out_dir,
    "2017_class_counts_NAMED.csv"
  )
)

# ------------------------------------------------------------
# AREA CHANGE WITH NAMES
# ------------------------------------------------------------

area_named <- area_change %>%
  mutate(
    anthrome_name =
      unname(
        anthrome_names[
          as.character(anthrome)
        ]
      )
  ) %>%
  select(
    anthrome,
    anthrome_name,
    everything()
  )

write_csv(
  area_named,
  file.path(
    out_dir,
    "2017_area_change_NAMED.csv"
  )
)

cat("\n===== LARGEST AREA CHANGES =====\n\n")
print(
  area_named %>%
    arrange(desc(abs(area_change_km2))) %>%
    head(20),
  n = 20
)

# ------------------------------------------------------------
# CLASS CHANGE SUMMARY
# ------------------------------------------------------------

changed_by_old <- changed %>%
  count(old_anthrome, name = "changed_cells") %>%
  mutate(
    anthrome_name =
      unname(
        anthrome_names[
          as.character(old_anthrome)
        ]
      )
  ) %>%
  arrange(desc(changed_cells))

write_csv(
  changed_by_old,
  file.path(
    out_dir,
    "2017_changed_cells_by_old_class.csv"
  )
)

cat("\n===== CHANGED CELLS BY ORIGINAL CLASS =====\n\n")
print(changed_by_old, n = 30)

# ------------------------------------------------------------
# REGIONAL NAMES
# ------------------------------------------------------------

# Preserve numeric region codes unless an official lookup
# table is available. We do not invent regional names.

regional_named <- regional %>%
  arrange(desc(difference_percent))

write_csv(
  regional_named,
  file.path(
    out_dir,
    "2017_regional_analysis_sorted.csv"
  )
)

cat("\n===== REGIONS SORTED BY DIFFERENCE =====\n\n")
print(regional_named, n = 20)

# ------------------------------------------------------------
# REGION × TRANSITION
# ------------------------------------------------------------

cat("\nCalculating regional transition concentrations...\n")

regional_transition <- changed %>%
  group_by(
    region,
    old_anthrome,
    new_anthrome
  ) %>%
  summarise(
    cells = n(),
    changed_area_km2 =
      sum(land_area, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  mutate(
    old_name =
      unname(
        anthrome_names[
          as.character(old_anthrome)
        ]
      ),
    new_name =
      unname(
        anthrome_names[
          as.character(new_anthrome)
        ]
      ),
    transition =
      paste(old_name, "→", new_name)
  ) %>%
  arrange(region, desc(cells))

write_csv(
  regional_transition,
  file.path(
    out_dir,
    "2017_regional_transitions.csv"
  )
)

# ------------------------------------------------------------
# TOP TRANSITION FOR EACH REGION
# ------------------------------------------------------------

top_region_transitions <- regional_transition %>%
  group_by(region) %>%
  slice_max(
    order_by = cells,
    n = 10,
    with_ties = FALSE
  ) %>%
  ungroup()

write_csv(
  top_region_transitions,
  file.path(
    out_dir,
    "2017_top_transitions_by_region.csv"
  )
)

cat("\n===== TOP TRANSITIONS BY REGION =====\n\n")

for (r in sort(unique(top_region_transitions$region))) {

  cat("\n-----------------------------\n")
  cat("REGION", r, "\n")
  cat("-----------------------------\n")

  print(
    top_region_transitions %>%
      filter(region == r) %>%
      select(
        transition,
        cells,
        changed_area_km2
      ),
    n = 10
  )
}

# ------------------------------------------------------------
# FIGURE 1 — CLASS AREA CHANGE
# ------------------------------------------------------------

area_plot_data <- area_named %>%
  arrange(area_change_km2) %>%
  mutate(
    anthrome_name =
      factor(
        anthrome_name,
        levels = anthrome_name
      )
  )

p1 <- ggplot(
  area_plot_data,
  aes(
    x = anthrome_name,
    y = area_change_km2
  )
) +
  geom_col() +
  geom_hline(
    yintercept = 0,
    linewidth = 0.5
  ) +
  coord_flip() +
  labs(
    title = "Anthrome Area Change: HYDE 3.5 vs HYDE 3.2",
    subtitle = "2017 same-year comparison",
    x = "Anthrome class",
    y = "Area change (km²)"
  ) +
  theme_minimal(base_size = 13)

ggsave(
  file.path(
    fig_dir,
    "2017_named_area_change.png"
  ),
  p1,
  width = 13,
  height = 10,
  dpi = 300
)

# ------------------------------------------------------------
# FIGURE 2 — TOP TRANSITIONS
# ------------------------------------------------------------

top20 <- top_transitions %>%
  head(20) %>%
  mutate(
    transition =
      factor(
        transition,
        levels = rev(transition)
      )
  )

p2 <- ggplot(
  top20,
  aes(
    x = transition,
    y = cells
  )
) +
  geom_col() +
  coord_flip() +
  labs(
    title = "Top Anthrome Transitions",
    subtitle = "HYDE 3.2 → HYDE 3.5 — 2017",
    x = "Anthrome transition",
    y = "DGG cells"
  ) +
  theme_minimal(base_size = 13)

ggsave(
  file.path(
    fig_dir,
    "2017_named_top_transitions.png"
  ),
  p2,
  width = 13,
  height = 10,
  dpi = 300
)

# ------------------------------------------------------------
# FIGURE 3 — REGIONAL DIFFERENCE
# ------------------------------------------------------------

regional_plot <- regional_named %>%
  mutate(
    region = factor(
      region,
      levels =
        region[
          order(difference_percent)
        ]
    )
  )

p3 <- ggplot(
  regional_plot,
  aes(
    x = region,
    y = difference_percent
  )
) +
  geom_col() +
  geom_text(
    aes(
      label =
        sprintf(
          "%.1f%%",
          difference_percent
        )
    ),
    vjust = -0.3,
    size = 4
  ) +
  coord_cartesian(
    ylim = c(
      0,
      max(
        regional_plot$difference_percent
      ) + 3
    )
  ) +
  labs(
    title = "HYDE 3.2 vs HYDE 3.5 Difference by Region",
    subtitle = "2017 same-year comparison",
    x = "Region code",
    y = "Different cells (%)"
  ) +
  theme_minimal(base_size = 14)

ggsave(
  file.path(
    fig_dir,
    "2017_regional_difference.png"
  ),
  p3,
  width = 11,
  height = 7,
  dpi = 300
)

# ------------------------------------------------------------
# PROFESSIONAL SUMMARY
# ------------------------------------------------------------

sink(
  file.path(
    out_dir,
    "2017_professional_summary.txt"
  )
)

cat("HYDE 3.2 vs HYDE 3.5 ANTHROMES\n")
cat("2017 SAME-YEAR COMPARISON\n")
cat("==============================\n\n")

cat(
  "The comparison includes 1,429,024 DGG cells.\n"
)

cat(
  "Overall agreement: 88.7907%\n"
)

cat(
  "Overall difference: 11.2093%\n\n"
)

cat(
  "The two datasets contain the same 20 Anthrome classes.\n"
)

cat(
  "The largest differences are concentrated in particular\n"
)

cat(
  "regions rather than being uniformly distributed.\n\n"
)

cat("REGIONAL DIFFERENCE:\n\n")

print(
  regional_named %>%
    select(
      region,
      total_cells,
      matching_cells,
      changed_cells,
      agreement_percent,
      difference_percent
    )
)

cat("\n\nTOP TRANSITIONS:\n\n")

print(
  top_transitions %>%
    head(20) %>%
    select(
      old_anthrome,
      old_name,
      new_anthrome,
      new_name,
      cells
    ),
  row.names = FALSE
)

cat("\n\nLARGEST AREA CHANGES:\n\n")

print(
  area_named %>%
    arrange(
      desc(
        abs(area_change_km2)
      )
    ) %>%
    head(20) %>%
    select(
      anthrome,
      anthrome_name,
      old_area_km2,
      new_area_km2,
      area_change_km2
    ),
  row.names = FALSE
)

sink()

# ------------------------------------------------------------
# FINAL STATUS
# ------------------------------------------------------------

cat("\n============================================\n")
cat("NAMED 2017 ANALYSIS COMPLETE\n")
cat("============================================\n\n")

cat("Outputs written to:\n")
cat("  ", out_dir, "\n")
cat("  ", fig_dir, "\n\n")

cat("Key files:\n")
cat("  2017_top_transitions_NAMED.csv\n")
cat("  2017_area_change_NAMED.csv\n")
cat("  2017_regional_analysis_sorted.csv\n")
cat("  2017_regional_transitions.csv\n")
cat("  2017_top_transitions_by_region.csv\n")
cat("  2017_professional_summary.txt\n")
cat("\n")