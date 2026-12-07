library(sf)
library(terra)
library(exactextractr)
library(dplyr)
library(readr)

# Paths
dgg_path <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Original_compendium/output/original_inputs/Anthromes-12k-DGG/an12_dgg_inputs.shp"
ids_path <- "C:/Anthromes_Data/raw-data/dgg_ids.csv"
grid_dir <- "C:/Anthromes_Data/raw-data/supporting_5m_grids"
out_dir <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025/data_inventory/fixed_inputs"

# Read DGG cells and IDs
dgg_land <- st_read(dgg_path, quiet = TRUE)
dgg_ids <- read_csv(ids_path, col_types = "ii")

# Verify order
stopifnot(nrow(dgg_land) == nrow(dgg_ids))
stopifnot(identical(as.integer(dgg_land[["id"]]),
                    as.integer(dgg_ids[["ANL12_ID"]])))

# Original Anthromes fixed inputs
fixed_paths <- c(
  file.path(grid_dir, "maxln_cr.tif"),
  file.path(grid_dir, "potveg15.tif"),
  file.path(grid_dir, "potvill20.tif"),
  file.path(grid_dir, "simple_regions.tif"),
  file.path(grid_dir, "iso_cr.tif")
)

fixed_stack <- terra::rast(fixed_paths)

cat("Extracting fixed inputs...\n")
cat("DGG cells:", nrow(dgg_land), "\n")

fixed_inputs <- exact_extract(
  fixed_stack,
  dgg_land,
  c("sum", "mode"),
  progress = TRUE
) %>%
  select(
    land_area = sum.maxln_cr,
    pot_veg = mode.potveg15,
    pot_vill = mode.potvill20,
    region = mode.simple_regions,
    country = mode.iso_cr
  ) %>%
  bind_cols(dgg_ids)

# Save
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

write_csv(
  fixed_inputs,
  file.path(out_dir, "fixed_inputs.csv")
)

cat("\nDONE\n")
cat("Rows:", nrow(fixed_inputs), "\n")
cat("Columns:", ncol(fixed_inputs), "\n")
cat("Saved:", file.path(out_dir, "fixed_inputs.csv"), "\n")
