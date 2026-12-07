library(sf)
library(terra)
library(exactextractr)
library(dplyr)

# Paths
dgg_path <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Original_compendium/output/original_inputs/Anthromes-12k-DGG/an12_dgg_inputs.shp"
land_dir <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025/hyde_35/raw_2017/land_use"
pop_dir <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025/hyde_35/raw_2017/population"
out_dir <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025/test_results"

# Read DGG
dgg <- st_read(dgg_path, quiet = TRUE)

cat("DGG cells:", nrow(dgg), "\n")

# HYDE 3.5 files required by Anthromes
paths <- c(
  cropland = file.path(land_dir, "cropland2017AD.asc"),
  grazing  = file.path(land_dir, "grazing2017AD.asc"),
  ir_rice  = file.path(land_dir, "ir_rice2017AD.asc"),
  popc     = file.path(pop_dir, "popc_2017AD.asc"),
  tot_irri = file.path(land_dir, "tot_irri2017AD.asc"),
  uopp     = file.path(pop_dir, "uopp_2017AD.asc")
)

# Extract each variable using the validated original method: SUM
results <- data.frame(
  ANL12_ID = dgg[["id"]]
)

for (v in names(paths)) {
  cat("Extracting:", v, "\n")
  
  r <- terra::rast(paths[[v]])
  
  results[[v]] <- exact_extract(
    r,
    dgg,
    "sum",
    progress = TRUE
  )
}

# Save
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

saveRDS(
  results,
  file.path(out_dir, "hyde35_2017_dgg.rds")
)

cat("\nDONE\n")
cat("Rows:", nrow(results), "\n")
cat("Columns:", ncol(results), "\n")
cat("Saved:", file.path(out_dir, "hyde35_2017_dgg.rds"), "\n")
