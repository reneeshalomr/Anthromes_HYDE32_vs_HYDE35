library(readr)
library(dplyr)

a2017 <- read_csv("test_results/hyde35_2017_anthromes.csv", show_col_types = FALSE)
a2025 <- read_csv("test_results/hyde35_2025_anthromes.csv", show_col_types = FALSE)
fixed <- read_csv("data_inventory/fixed_inputs/fixed_inputs.csv", show_col_types = FALSE)

data <- fixed %>%
  select(ANL12_ID, land_area) %>%
  inner_join(a2017 %>% rename(anthrome_2017 = anthrome), by = "ANL12_ID") %>%
  inner_join(a2025 %>% rename(anthrome_2025 = anthrome), by = "ANL12_ID")

transitions <- data %>%
  filter(anthrome_2017 != anthrome_2025) %>%
  group_by(anthrome_2017, anthrome_2025) %>%
  summarise(
    cells = n(),
    area_km2 = sum(land_area),
    .groups = "drop"
  ) %>%
  arrange(desc(area_km2))

cat("\n===== TOP 30 AREA TRANSITIONS: 2017 ? 2025 =====\n\n")
print(transitions, n = 30)

write_csv(
  transitions,
  "test_results/anthrome_transition_area_2017_2025.csv"
)

cat("\nSaved transition-area table.\n")
