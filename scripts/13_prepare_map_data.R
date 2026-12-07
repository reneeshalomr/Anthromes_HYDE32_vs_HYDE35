library(sf)
library(readr)
library(dplyr)

dgg_path <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Original_compendium/output/original_inputs/Anthromes-12k-DGG/an12_dgg_inputs.shp"

a2017 <- read_csv(
  "test_results/hyde35_2017_anthromes.csv",
  show_col_types = FALSE
)

a2025 <- read_csv(
  "test_results/hyde35_2025_anthromes.csv",
  show_col_types = FALSE
)

cat("Reading DGG polygons...\n")

dgg <- st_read(dgg_path, quiet = TRUE)

map_data <- dgg %>%
  select(ANL12_ID = id) %>%
  left_join(
    a2017 %>% rename(anthrome_2017 = anthrome),
    by = "ANL12_ID"
  ) %>%
  left_join(
    a2025 %>% rename(anthrome_2025 = anthrome),
    by = "ANL12_ID"
  )

cat("\n===== MAP DATA CHECK =====\n")
cat("DGG polygons:", nrow(map_data), "\n")
cat("2017 missing:", sum(is.na(map_data$anthrome_2017)), "\n")
cat("2025 missing:", sum(is.na(map_data$anthrome_2025)), "\n")

dir.create(
  "figures",
  recursive = TRUE,
  showWarnings = FALSE
)

saveRDS(
  map_data,
  "test_results/anthromes_2017_2025_map_data.rds"
)

cat("\nSaved mapping dataset.\n")
