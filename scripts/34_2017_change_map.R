# ============================================================
# 34_2017_change_map.R
# HYDE 3.2 vs HYDE 3.5 — GLOBAL 2017 CHANGE MAP
# ============================================================

suppressPackageStartupMessages({
  library(sf)
  library(dplyr)
  library(readr)
  library(ggplot2)
})

cat("\n============================================\n")
cat("2017 GLOBAL CHANGE MAP\n")
cat("HYDE 3.2 vs HYDE 3.5\n")
cat("============================================\n\n")

# ------------------------------------------------------------
# PATHS
# ------------------------------------------------------------

shp_file <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Original_compendium/output/original_inputs/Anthromes-12k-DGG/an12_dgg_inputs.shp"

old_file <- "../Original_compendium/output/an12_dgg_baseline_reproduced.csv"

new_file <- "test_results/hyde35_2017AD_anthromes.rds"

out_dir <- "figures/2017_comparison"

dir.create(
  out_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

# ------------------------------------------------------------
# LOAD DATA
# ------------------------------------------------------------

cat("Loading DGG geometry...\n")

dgg <- st_read(
  shp_file,
  quiet = TRUE
)

cat("DGG cells:", nrow(dgg), "\n")
cat("Geometry columns:\n")
print(names(dgg))

# ------------------------------------------------------------
# LOAD OLD + NEW CLASSIFICATIONS
# ------------------------------------------------------------

cat("\nLoading HYDE 3.2...\n")

old <- read.csv(
  old_file,
  check.names = FALSE
)

old2017 <- old %>%
  select(
    id,
    old_anthrome = `2017AD`
  ) %>%
  mutate(
    id = as.numeric(id)
  )

cat("Loading HYDE 3.5...\n")

new <- readRDS(
  new_file
)

new2017 <- new %>%
  select(
    ANL12_ID,
    new_anthrome = anthrome
  ) %>%
  mutate(
    ANL12_ID = as.numeric(ANL12_ID)
  )

# ------------------------------------------------------------
# CHECK GEOMETRY ID
# ------------------------------------------------------------

cat("\nChecking geometry ID...\n")

print(
  head(dgg)
)

# The geometry file should contain ANL12_ID.
# The DGG shapefile uses "id" as the cell identifier.
# HYDE 3.5 uses "ANL12_ID", so we standardize the geometry ID.

dgg <- dgg %>%
  mutate(
    ANL12_ID = as.numeric(id)
  )

# ------------------------------------------------------------
# JOIN CLASSIFICATIONS
# ------------------------------------------------------------

cat("\nJoining classifications to geometry...\n")

map_data <- dgg %>%
  select(ANL12_ID, geometry) %>%
  left_join(
    old2017,
    by = c(
      "ANL12_ID" = "id"
    )
  ) %>%
  left_join(
    new2017,
    by = "ANL12_ID"
  ) %>%
  mutate(
    changed =
      old_anthrome != new_anthrome
  )

cat(
  "Mapped cells:",
  sum(
    !is.na(map_data$old_anthrome)
  ),
  "\n"
)

cat(
  "Changed cells:",
  sum(
    map_data$changed,
    na.rm = TRUE
  ),
  "\n"
)

cat(
  "Unchanged cells:",
  sum(
    !map_data$changed,
    na.rm = TRUE
  ),
  "\n\n"
)

# ------------------------------------------------------------
# MAP 1 — ALL CHANGED CELLS
# ------------------------------------------------------------

cat("Creating global change map...\n")

change_map <- ggplot() +

  geom_sf(
    data = map_data %>%
      filter(!changed),
    fill = "grey90",
    color = NA
  ) +

  geom_sf(
    data = map_data %>%
      filter(changed),
    fill = "#D73027",
    color = NA
  ) +

  labs(
    title =
      "HYDE 3.2 vs HYDE 3.5 Anthrome Differences",
    subtitle =
      "2017 same-year comparison — changed DGG cells",
    caption =
      "Red = cells classified differently between HYDE 3.2 and HYDE 3.5"
  ) +

  theme_void(base_size = 14) +

  theme(
    plot.title =
      element_text(
        size = 20,
        face = "bold"
      ),
    plot.subtitle =
      element_text(
        size = 13
      ),
    plot.caption =
      element_text(
        size = 10
      )
  )

ggsave(
  file.path(
    out_dir,
    "2017_GLOBAL_CHANGE_MAP.png"
  ),
  change_map,
  width = 16,
  height = 9,
  dpi = 300
)

# ------------------------------------------------------------
# MAP 2 — ONLY CHANGED CELLS
# ------------------------------------------------------------

changed_map <- ggplot() +

  geom_sf(
    data = map_data %>%
      filter(changed),
    fill = "#D73027",
    color = NA
  ) +

  labs(
    title =
      "Spatial Distribution of HYDE 3.2 → HYDE 3.5 Differences",
    subtitle =
      "2017 — 160,183 DGG cells with different Anthrome classifications"
  ) +

  theme_void(base_size = 14) +

  theme(
    plot.title =
      element_text(
        size = 20,
        face = "bold"
      ),
    plot.subtitle =
      element_text(
        size = 13
      )
  )

ggsave(
  file.path(
    out_dir,
    "2017_CHANGED_CELLS_ONLY.png"
  ),
  changed_map,
  width = 16,
  height = 9,
  dpi = 300
)

# ------------------------------------------------------------
# SAVE SPATIAL DATA
# ------------------------------------------------------------

cat("Saving changed-cell spatial data...\n")

changed_sf <- map_data %>%
  filter(changed)

st_write(
  changed_sf,
  file.path(
    out_dir,
    "2017_changed_cells.gpkg"
  ),
  delete_dsn = TRUE,
  quiet = TRUE
)

# ------------------------------------------------------------
# FINAL CHECK
# ------------------------------------------------------------

cat("\n============================================\n")
cat("MAP GENERATION COMPLETE\n")
cat("============================================\n\n")

cat(
  "Total DGG cells:",
  nrow(map_data),
  "\n"
)

cat(
  "Changed cells:",
  sum(
    map_data$changed,
    na.rm = TRUE
  ),
  "\n"
)

cat(
  "Agreement:",
  round(
    100 *
      mean(
        !map_data$changed,
        na.rm = TRUE
      ),
    4
  ),
  "%\n\n"
)

cat("Files created:\n")
cat(
  "  ",
  file.path(
    out_dir,
    "2017_GLOBAL_CHANGE_MAP.png"
  ),
  "\n"
)

cat(
  "  ",
  file.path(
    out_dir,
    "2017_CHANGED_CELLS_ONLY.png"
  ),
  "\n"
)

cat(
  "  ",
  file.path(
    out_dir,
    "2017_changed_cells.gpkg"
  ),
  "\n"
)