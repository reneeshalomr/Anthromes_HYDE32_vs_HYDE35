library(readr)
library(dplyr)
library(ggplot2)

cat("\n============================================\n")
cat("GLOBAL OLD vs NEW ANTHROMES AGREEMENT\n")
cat("HYDE 3.2 baseline vs HYDE 3.5\n")
cat("============================================\n\n")

old <- read_csv(
  "../Original_compendium/output/an12_dgg_baseline_reproduced.csv",
  show_col_types = FALSE
)

cat("Old baseline loaded.\n")
cat("Rows:", nrow(old), "\n\n")

calculate_agreement <- function(old_data, old_column, new_file, time_label) {

  new_data <- read_csv(
    new_file,
    show_col_types = FALSE
  ) %>%
    select(ANL12_ID, anthrome)

  comparison <- old_data %>%
    select(id, all_of(old_column)) %>%
    rename(
      ANL12_ID = id,
      old_anthrome = all_of(old_column)
    ) %>%
    inner_join(
      new_data,
      by = "ANL12_ID"
    ) %>%
    mutate(
      changed = old_anthrome != anthrome
    )

  total <- nrow(comparison)
  same <- sum(!comparison$changed, na.rm = TRUE)
  changed <- sum(comparison$changed, na.rm = TRUE)

  agreement <- 100 * same / total
  difference <- 100 * changed / total

  cat("--------------------------------------------\n")
  cat(time_label, "\n")
  cat("Cells compared:", total, "\n")
  cat("Same:", same, "\n")
  cat("Changed:", changed, "\n")
  cat("Agreement:", round(agreement, 4), "%\n")
  cat("Difference:", round(difference, 4), "%\n")

  data.frame(
    time_slice = time_label,
    cells_compared = total,
    same = same,
    changed = changed,
    agreement_percent = agreement,
    difference_percent = difference
  )
}

results <- bind_rows(
  calculate_agreement(
    old,
    "10000BC",
    "test_results/hyde35_10000BC_anthromes.csv",
    "10000 BC"
  ),
  calculate_agreement(
    old,
    "9000BC",
    "test_results/hyde35_9000BC_anthromes.csv",
    "9000 BC"
  ),
  calculate_agreement(
    old,
    "2000AD",
    "test_results/hyde35_2000AD_anthromes.csv",
    "2000 AD"
  ),
  calculate_agreement(
    old,
    "2017AD",
    "test_results/hyde35_2017AD_anthromes.csv",
    "2017 AD"
  )
)

write_csv(
  results,
  "test_results/global_old_new_agreement.csv"
)

cat("\n============================================\n")
cat("RESULTS\n")
cat("============================================\n")

print(results)

results$time_slice <- factor(
  results$time_slice,
  levels = c(
    "10000 BC",
    "9000 BC",
    "2000 AD",
    "2017 AD"
  )
)

p <- ggplot(
  results,
  aes(
    x = time_slice,
    y = agreement_percent,
    group = 1
  )
) +
  geom_line(linewidth = 1) +
  geom_point(size = 3) +
  geom_text(
    aes(
      label = sprintf("%.2f%%", agreement_percent)
    ),
    vjust = -0.8,
    size = 4
  ) +
  scale_y_continuous(
    limits = c(0, 100),
    breaks = seq(0, 100, 10),
    expand = expansion(mult = c(0, 0.08))
  ) +
  labs(
    title = "Global Agreement Between Old and New Anthromes",
    subtitle = "HYDE 3.2 baseline vs. HYDE 3.5",
    x = "Time slice",
    y = "Agreement (%)"
  ) +
  theme_minimal(base_size = 14) +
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
    axis.text = element_text(
      size = 12
    ),
    panel.grid.minor = element_blank()
  )

ggsave(
  "figures/global_old_new_agreement.png",
  p,
  width = 11,
  height = 7,
  dpi = 300,
  bg = "white"
)

cat("\n============================================\n")
cat("DONE\n")
cat("============================================\n")
cat("Saved:\n")
cat("  test_results/global_old_new_agreement.csv\n")
cat("  figures/global_old_new_agreement.png\n")
