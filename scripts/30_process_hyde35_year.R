library(terra)
library(sf)
library(exactextractr)
library(dplyr)
library(readr)

args <- commandArgs(trailingOnly = TRUE)

if (length(args) < 1) {
  stop("Please provide a year, e.g. 2017AD or 9000BC")
}

yr <- args[1]

cat("\n====================================\n")
cat("PROCESSING:", yr, "\n")
cat("====================================\n")

project <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025"

# IMPORTANT:
# Your folders use raw_2017, raw_2025, raw_2000, etc.,
# while the files themselves use 2017AD, 2025AD, 2000AD.
raw_yr <- sub("AD$", "", yr)

dgg_path <- file.path(
  "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research",
  "Original_compendium/output/original_inputs/Anthromes-12k-DGG/an12_dgg_inputs.shp"
)

fixed_path <- file.path(
  project,
  "data_inventory/fixed_inputs/fixed_inputs.csv"
)

dgg_raw <- st_read(dgg_path, quiet = TRUE)

dgg <- dgg_raw %>%
  select(ANL12_ID = id, geometry)

fixed <- read_csv(fixed_path, show_col_types = FALSE)

fixed_idx <- match(dgg$ANL12_ID, fixed$ANL12_ID)

if (any(is.na(fixed_idx))) {
  stop("Some DGG IDs do not have matching fixed inputs.")
}

fixed_aligned <- fixed[fixed_idx, ]

if (!all(dgg$ANL12_ID == fixed_aligned$ANL12_ID)) {
  stop("DGG IDs and fixed-input IDs are not aligned.")
}

dgg <- dgg %>%
  left_join(fixed_aligned, by = "ANL12_ID")

cat("DGG cells:", nrow(dgg), "\n")

if (nrow(dgg) != 1429024) {
  stop("Unexpected DGG cell count.")
}

files <- c(
  cropland = file.path(project, paste0("hyde_35/raw_", raw_yr, "/land_use/cropland", yr, ".asc")),
  grazing = file.path(project, paste0("hyde_35/raw_", raw_yr, "/land_use/grazing", yr, ".asc")),
  rice = file.path(project, paste0("hyde_35/raw_", raw_yr, "/land_use/ir_rice", yr, ".asc")),
  irrigation = file.path(project, paste0("hyde_35/raw_", raw_yr, "/land_use/tot_irri", yr, ".asc")),
  pop = file.path(project, paste0("hyde_35/raw_", raw_yr, "/population/popc_", yr, ".asc")),
  urban = file.path(project, paste0("hyde_35/raw_", raw_yr, "/population/uopp_", yr, ".asc"))
)

missing <- files[!file.exists(files)]

if (length(missing) > 0) {
  cat("\nSKIPPED - missing files:\n")
  print(missing)
  quit(save = "no", status = 0)
}

cat("\nAll six HYDE 3.5 input files found.\n")

for (nm in names(files)) {
  cat("\nAggregating:", nm, "\n")
  r <- rast(files[[nm]])

  dgg[[nm]] <- exact_extract(
    r,
    dgg,
    "sum",
    progress = TRUE
  )

  cat(
    "Completed:", nm,
    "| NAs:", sum(is.na(dgg[[nm]])),
    "\n"
  )
}

result <- dgg %>%
  st_drop_geometry() %>%
  select(
    ANL12_ID,
    land_area,
    pot_veg,
    pot_vill,
    region,
    country,
    L1_ID,
    cropland,
    grazing,
    rice,
    irrigation,
    pop,
    urban
  )

if (any(result$land_area <= 0)) {
  stop("Found DGG cells with land_area <= 0.")
}

dgg_output <- file.path(
  project, "test_results",
  paste0("hyde35_", yr, "_dgg.rds")
)

saveRDS(result, dgg_output)

classified <- result %>%
  mutate(
    trees = pot_veg <= 8,
    crops = cropland / land_area,
    grazing = grazing / land_area,
    rice = rice / land_area,
    pop = pop / land_area,
    irrigation = irrigation / land_area,
    urban = urban / land_area,
    used = urban + crops + grazing
  ) %>%
  mutate(
    anthrome = case_when(
      urban >= 0.2 | pop >= 2500 ~ 11L,
      pop >= 100 & pot_vill == FALSE ~ 12L,
      pop >= 100 & rice >= 0.2 ~ 21L,
      pop >= 100 & irrigation >= 0.2 ~ 22L,
      pop >= 100 & crops >= 0.2 ~ 23L,
      pop >= 100 & grazing >= 0.2 ~ 24L,
      pop >= 100 ~ 12L,
      crops >= 0.2 & pop >= 10 & pop < 100 & irrigation >= 0.2 ~ 31L,
      crops >= 0.2 & pop >= 10 & pop < 100 ~ 32L,
      crops >= 0.2 & pop >= 1 & pop < 10 ~ 33L,
      crops >= 0.2 & pop > 0 & pop < 1 ~ 34L,
      grazing >= 0.2 & pop >= 10 & pop < 100 ~ 41L,
      grazing >= 0.2 & pop >= 1 & pop < 10 ~ 42L,
      grazing >= 0.2 & pop > 0 & pop < 1 ~ 43L,
      trees == TRUE & pop >= 10 & pop < 100 ~ 51L,
      trees == TRUE & pop >= 1 & pop < 10 ~ 52L,
      trees == TRUE & pop > 0 & pop < 1 & used < 0.2 ~ 53L,
      trees == TRUE & pop > 0 & pop < 1 & used >= 0.2 & crops >= grazing ~ 34L,
      trees == TRUE & pop > 0 & pop < 1 & used >= 0.2 & crops < grazing ~ 43L,
      pop > 0 & trees == FALSE & used < 0.2 ~ 54L,
      pop > 0 & trees == FALSE & used >= 0.2 & crops >= grazing ~ 34L,
      pop > 0 & trees == FALSE & used >= 0.2 & crops < grazing ~ 43L,
      used >= 0.2 & crops >= 0.2 ~ 34L,
      used >= 0.2 & grazing >= 0.2 ~ 43L,
      used >= 0.2 & crops >= grazing ~ 34L,
      used >= 0.2 & crops < grazing ~ 43L,
      pot_veg != 15 & trees == TRUE ~ 61L,
      pot_veg != 15 & trees == FALSE ~ 62L,
      pot_veg == 15 & used > 0 ~ 62L,
      pot_veg == 15 ~ 63L,
      TRUE ~ 70L
    )
  )

classified_rds <- file.path(
  project, "test_results",
  paste0("hyde35_", yr, "_anthromes.rds")
)

classified_csv <- file.path(
  project, "test_results",
  paste0("hyde35_", yr, "_anthromes.csv")
)

saveRDS(classified, classified_rds)
write_csv(classified, classified_csv)

cat("\n====================================\n")
cat("COMPLETED:", yr, "\n")
cat("DGG cells:", nrow(classified), "\n")
cat("NA anthromes:", sum(is.na(classified$anthrome)), "\n")
cat("Anthrome classes:\n")
print(table(classified$anthrome))
cat("====================================\n")
