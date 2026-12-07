library(readr)
library(dplyr)

original <- read_csv(
  "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Original_compendium/output/an12_dgg_baseline_reproduced.csv",
  col_select = c(id, `2017AD`),
  show_col_types = FALSE
)

hyde35 <- read_csv(
  "test_results/hyde35_2017_anthromes.csv",
  show_col_types = FALSE
)

comparison <- original %>%
  rename(ANL12_ID = id, original_2017 = `2017AD`) %>%
  inner_join(hyde35, by = "ANL12_ID") %>%
  mutate(changed = original_2017 != anthrome)

cat("\n===== 2017 HYDE 3.2 vs HYDE 3.5 =====\n")
cat("Cells compared:", nrow(comparison), "\n")
cat("Same classification:", sum(!comparison$changed), "\n")
cat("Changed classification:", sum(comparison$changed), "\n")
cat("Agreement:", round(mean(!comparison$changed) * 100, 4), "%\n")
cat("Changed:", round(mean(comparison$changed) * 100, 4), "%\n\n")

cat("===== TRANSITIONS =====\n")
print(
  comparison %>%
    filter(changed) %>%
    count(original_2017, anthrome, sort = TRUE)
)

write_csv(
  comparison,
  "test_results/hyde32_vs_hyde35_2017_comparison.csv"
)

cat("\nSaved comparison file.\n")
