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

fixed <- read_csv(
  "data_inventory/fixed_inputs/fixed_inputs.csv",
  show_col_types = FALSE
)

data <- fixed %>%
  select(ANL12_ID, land_area) %>%
  inner_join(
    a2017 %>% rename(anthrome_2017 = anthrome),
    by = "ANL12_ID"
  ) %>%
  inner_join(
    a2025 %>% rename(anthrome_2025 = anthrome),
    by = "ANL12_ID"
  )

area2017 <- data %>%
  group_by(anthrome_2017) %>%
  summarise(area_2017 = sum(land_area), .groups = "drop") %>%
  rename(anthrome = anthrome_2017)

area2025 <- data %>%
  group_by(anthrome_2025) %>%
  summarise(area_2025 = sum(land_area), .groups = "drop") %>%
  rename(anthrome = anthrome_2025)

summary <- full_join(area2017, area2025, by = "anthrome") %>%
  mutate(
    area_2017 = coalesce(area_2017, 0),
    area_2025 = coalesce(area_2025, 0),
    net_change = area_2025 - area_2017,
    percent_change = 100 * net_change / area_2017
  ) %>%
  arrange(desc(net_change))

cat("\n===== AREA-WEIGHTED ANTHROME CHANGE =====\n\n")
print(summary, n = Inf)

write_csv(
  summary,
  "test_results/anthrome_area_summary_2017_2025.csv"
)

cat("\nSaved area-weighted summary.\n")
