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

summary <- full_join(
  a2017 %>% count(anthrome) %>% rename(anthrome_2017 = anthrome, cells_2017 = n),
  a2025 %>% count(anthrome) %>% rename(anthrome_2025 = anthrome, cells_2025 = n),
  by = c("anthrome_2017" = "anthrome_2025")
) %>%
  rename(anthrome = anthrome_2017) %>%
  mutate(
    cells_2017 = coalesce(cells_2017, 0L),
    cells_2025 = coalesce(cells_2025, 0L),
    net_change = cells_2025 - cells_2017,
    percent_change = 100 * net_change / cells_2017
  ) %>%
  arrange(desc(net_change))

cat("\n===== ANTHROME CLASS CHANGE: 2017 ? 2025 =====\n\n")
print(summary, n = Inf)

write_csv(
  summary,
  "test_results/anthrome_class_summary_2017_2025.csv"
)

cat("\nSaved class summary.\n")
