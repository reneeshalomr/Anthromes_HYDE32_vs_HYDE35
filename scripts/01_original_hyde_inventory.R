# Anthromes 2025 Update
# Step 1: Inventory of original HYDE inputs

library(terra)

hyde_dir <- "C:/Anthromes_Data/raw-data/HYDE"

output_dir <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025/data_inventory"

dir.create(
  output_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

files <- c(
  "cropland.tif",
  "grazing.tif",
  "ir_rice.tif",
  "popc.tif",
  "tot_irri.tif",
  "uopp.tif"
)

inventory <- data.frame()

for (filename in files) {

  filepath <- file.path(hyde_dir, filename)

  cat("\nInspecting:", filename, "\n")

  r <- rast(filepath)

  info <- data.frame(
    variable = filename,
    rows = nrow(r),
    columns = ncol(r),
    layers = nlyr(r),
    resolution_x = res(r)[1],
    resolution_y = res(r)[2],
    xmin = ext(r)[1],
    xmax = ext(r)[2],
    ymin = ext(r)[3],
    ymax = ext(r)[4],
    crs = crs(r),
    stringsAsFactors = FALSE
  )

  inventory <- rbind(inventory, info)

  cat("Rows:", nrow(r), "\n")
  cat("Columns:", ncol(r), "\n")
  cat("Layers:", nlyr(r), "\n")
  cat("Resolution:", res(r)[1], "x", res(r)[2], "\n")
  cat("CRS:", crs(r), "\n")

  cat("Layer names:\n")
  print(names(r))
}

output_file <- file.path(
  output_dir,
  "original_hyde_inventory.csv"
)

write.csv(
  inventory,
  output_file,
  row.names = FALSE
)

cat("\n----------------------------------\n")
cat("Inventory complete.\n")
cat("Saved to:\n")
cat(output_file, "\n")
cat("----------------------------------\n")