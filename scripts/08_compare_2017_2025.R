library(readr)
library(dplyr)

a2017 <- read_csv(
  "test_results/hyde35_2017_anthromes.csv",
  show_col_types = FALSE
)

a2025 <- read_csv(
  "test_results/hyde35_2025_anthromes.csv",
  show_col_types = FALSE
)

comparison <- a2017 %>%
  rename(anthrome_2017 = anthrome) %>%
  inner_join(
    a2025 %>% rename(anthrome_2025 = anthrome),
    by = "ANL12_ID"
  ) %>%
  mutate(changed = anthrome_2017 != anthrome_2025)

cat("\n===== 2017 ? 2025 ANTHROMES CHANGE =====\n")
cat("Cells compared:", nrow(comparison), "\n")
cat("No change:", sum(!comparison$changed), "\n")
cat("Changed:", sum(comparison$changed), "\n")
cat("Stable:", round(mean(!comparison$changed) * 100, 4), "%\n")
cat("Changed:", round(mean(comparison$changed) * 100, 4), "%\n\n")

cat("===== TRANSITIONS =====\n")

transitions <- comparison %>%
  filter(changed) %>%
  count(anthrome_2017, anthrome_2025, sort = TRUE)

print(transitions, n = 30)

write_csv(
  comparison,
  "test_results/anthromes_2017_to_2025_comparison.csv"
)

write_csv(
  transitions,
  "test_results/anthromes_2017_to_2025_transitions.csv"
)

cat("\nSaved comparison files.\n")
