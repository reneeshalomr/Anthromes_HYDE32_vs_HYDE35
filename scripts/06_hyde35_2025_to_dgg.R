library(sf)
library(terra)
library(exactextractr)

dgg_path <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Original_compendium/output/original_inputs/Anthromes-12k-DGG/an12_dgg_inputs.shp"

land_dir <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025/hyde_35/raw_2025/land_use"

pop_dir <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025/hyde_35/raw_2025/population"

out_dir <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025/test_results"

dgg <- st_read(dgg_path, quiet = TRUE)

cat("DGG cells:", nrow(dgg), "\n")

paths <- c(
  cropland = file.path(land_dir, "cropland2025AD.asc"),
  grazing  = file.path(land_dir, "grazing2025AD.asc"),
  ir_rice  = file.path(land_dir, "ir_rice2025AD.asc"),
  popc     = file.path(pop_dir, "popc_2025AD.asc"),
  tot_irri = file.path(land_dir, "tot_irri2025AD.asc"),
  uopp     = file.path(pop_dir, "uopp_2025AD.asc")
)

results <- data.frame(
  ANL12_ID = dgg[["id"]]
)

for (v in names(paths)) {
  cat("\nExtracting:", v, "\n")
  
  r <- terra::rast(paths[[v]])
  
  results[[v]] <- exact_extract(
    r,
    dgg,
    "sum",
    progress = TRUE
  )
}

dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

saveRDS(
  results,
  file.path(out_dir, "hyde35_2025_dgg.rds")
)

cat("\nDONE\n")
cat("Rows:", nrow(results), "\n")
cat("Columns:", ncol(results), "\n")
cat("Saved:", file.path(out_dir, "hyde35_2025_dgg.rds"), "\n")
