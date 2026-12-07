library(sf)
library(terra)
library(exactextractr)
library(dplyr)

cat("Reading DGG polygons...\n")

dgg <- st_read(
  "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Original_compendium/output/original_inputs/Anthromes-12k-DGG/an12_dgg_inputs.shp",
  quiet = TRUE
)

cat("Reading official HYDE 3.5 2025 Anthromes raster...\n")

official <- rast(
  "hyde_35/anthromes2025/anthromes2025AD.asc"
)

cat("Extracting modal official Anthrome for each DGG cell...\n")

official_mode <- exact_extract(
  official,
  dgg,
  function(values, coverage_fraction) {
    values <- values[!is.na(values)]
    
    if (length(values) == 0) {
      return(NA_integer_)
    }
    
    tab <- table(values)
    as.integer(names(tab)[which.max(tab)])
  },
  progress = TRUE
)

validation <- data.frame(
  ANL12_ID = dgg$id,
  official_2025 = official_mode
)

our_2025 <- read.csv(
  "test_results/hyde35_2025_anthromes.csv"
)

validation <- validation %>%
  left_join(
    our_2025 %>%
      select(ANL12_ID, anthrome),
    by = "ANL12_ID"
  ) %>%
  mutate(
    match = official_2025 == anthrome
  )

cat("\nDGG cells:", nrow(validation), "\n")
cat("Matches:", sum(validation$match, na.rm = TRUE), "\n")
cat("Mismatches:", sum(!validation$match, na.rm = TRUE), "\n")
cat(
  "Agreement:",
  round(mean(validation$match, na.rm = TRUE) * 100, 4),
  "%\n"
)

write.csv(
  validation,
  "test_results/official_hyde35_2025_vs_our_dgg.csv",
  row.names = FALSE
)

cat("\nDONE\n")
cat("Saved: test_results/official_hyde35_2025_vs_our_dgg.csv\n")

