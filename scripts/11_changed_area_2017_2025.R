library(readr)
library(dplyr)

a2017 <- read_csv("test_results/hyde35_2017_anthromes.csv", show_col_types = FALSE)
a2025 <- read_csv("test_results/hyde35_2025_anthromes.csv", show_col_types = FALSE)
fixed <- read_csv("data_inventory/fixed_inputs/fixed_inputs.csv", show_col_types = FALSE)

data <- fixed %>%
  select(ANL12_ID, land_area) %>%
  inner_join(a2017 %>% rename(anthrome_2017 = anthrome), by = "ANL12_ID") %>%
  inner_join(a2025 %>% rename(anthrome_2025 = anthrome), by = "ANL12_ID") %>%
  mutate(changed = anthrome_2017 != anthrome_2025)

total_area <- sum(data$land_area)

changed_area <- data %>%
  filter(changed) %>%
  summarise(
    changed_area = sum(land_area),
    changed_cells = n()
  )

cat("\n===== AREA OF CLASSIFICATION CHANGE =====\n")
cat("Total land area represented:", total_area, "\n")
cat("Changed DGG cells:", changed_area$changed_cells, "\n")
cat("Changed land area:", changed_area$changed_area, "\n")
cat("Percent of land area changed:",
    round(100 * changed_area$changed_area / total_area, 4), "%\n")
cat("Percent of DGG cells changed:",
    round(100 * changed_area$changed_cells / nrow(data), 4), "%\n")

write_csv(
  data %>% filter(changed),
  "test_results/changed_anthrome_cells_2017_2025.csv"
)

cat("\nSaved changed-cell dataset.\n")
