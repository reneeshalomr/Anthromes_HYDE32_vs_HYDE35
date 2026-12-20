library(tidyverse)

project <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025"
rds_dir <- file.path(project, "test_results")
fixed_file <- file.path(project, "data_inventory/fixed_inputs/fixed_inputs.csv")
out_dir <- "data"

dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

if (!file.exists(fixed_file)) {
  stop("Missing fixed_inputs.csv: ", fixed_file)
}

fixed <- read_csv(fixed_file, show_col_types = FALSE) %>%
  select(ANL12_ID, region, pot_veg)

region_names <- c(
  "Eurasia",
  "Latin America and Caribbean",
  "Near East",
  "Africa",
  "Asia",
  "Europe",
  "North America",
  "Oceania"
)

biome_key <- tibble(
  biome_value = 1:15,
  biome = case_when(
    biome_value %in% c(1, 2) ~ "Tropical woodland",
    biome_value %in% c(3, 4, 5) ~ "Temperate woodland",
    biome_value %in% c(6, 7) ~ "Boreal woodland",
    biome_value == 8 ~ "Mixed woodland",
    biome_value %in% c(9, 10) ~ "Grassland and savanna",
    biome_value %in% c(11, 12) ~ "Shrubland",
    biome_value == 13 ~ "Tundra",
    biome_value == 14 ~ "Desert and barren",
    biome_value == 15 ~ "Ice, snow"
  )
)

rds_files <- list.files(
  rds_dir,
  pattern = "^hyde35_.*_dgg\\.rds$",
  full.names = TRUE
)

if (!length(rds_files)) {
  stop("No hyde35_*_dgg.rds files found in ", rds_dir)
}

time_steps <- c(
  paste0(seq(10000, 1000, -1000), "BC"),
  paste0(seq(0, 1600, 100), "AD"),
  paste0(seq(1700, 2010, 10), "AD"),
  "2017AD"
)

years <- intersect(
  time_steps,
  sub("^hyde35_(.*)_dgg\\.rds$", "\\1", basename(rds_files))
)

if (!length(years)) {
  stop("No expected historical time slices were found.")
}

region_results <- vector("list", length(years))
biome_results <- vector("list", length(years))

for (i in seq_along(years)) {

  yr <- years[i]

  message("[", i, "/", length(years), "] ", yr)

  rds <- file.path(
    rds_dir,
    paste0("hyde35_", yr, "_dgg.rds")
  )

  if (!file.exists(rds)) next

  x <- readRDS(rds) %>%
    # HYDE 3.5 RDS uses "pop"; keep "popc" internally
    select(ANL12_ID, popc = pop) %>%
    left_join(fixed, by = "ANL12_ID") %>%
    left_join(
      biome_key,
      by = c("pot_veg" = "biome_value")
    )

  region_results[[i]] <- x %>%
    filter(!is.na(region)) %>%
    group_by(region) %>%
    summarise(
      population = sum(popc, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    mutate(
      year = yr,
      region_name = factor(
        region_names[region],
        levels = region_names
      )
    )

  biome_results[[i]] <- x %>%
    filter(
      !is.na(biome),
      biome != "Ice, snow"
    ) %>%
    group_by(biome) %>%
    summarise(
      population = sum(popc, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    mutate(year = yr)
}

region_pop <- bind_rows(region_results) %>%
  group_by(region_name) %>%
  mutate(
    pop_percent = population /
      max(population, na.rm = TRUE)
  ) %>%
  ungroup() %>%
  mutate(
    year = factor(
      year,
      levels = time_steps
    )
  )

biome_levels <- c(
  "Tropical woodland",
  "Grassland and savanna",
  "Temperate woodland",
  "Shrubland",
  "Boreal woodland",
  "Tundra",
  "Mixed woodland",
  "Desert and barren"
)

biome_pop <- bind_rows(biome_results) %>%
  filter(biome %in% biome_levels) %>%
  group_by(biome) %>%
  mutate(
    pop_percent = population /
      max(population, na.rm = TRUE)
  ) %>%
  ungroup() %>%
  mutate(
    biome = factor(
      biome,
      levels = biome_levels
    ),
    year = factor(
      year,
      levels = time_steps
    )
  )

write_csv(
  region_pop,
  file.path(
    out_dir,
    "HYDE35_POPULATION_REGION_CURVES.csv"
  )
)

write_csv(
  biome_pop,
  file.path(
    out_dir,
    "HYDE35_POPULATION_BIOME_CURVES.csv"
  )
)

cat("Created regional and biome population curves.\n")