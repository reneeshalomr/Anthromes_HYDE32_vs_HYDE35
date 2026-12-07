library(sf)
library(dplyr)
library(ggplot2)

map_data <- readRDS(
  "test_results/anthromes_2017_2025_map_data.rds"
)

anthrome_colors <- c(
  "Urban" = "#A80000",
  "Mixed settlements" = "#FF0000",
  "Rice villages" = "#0070FF",
  "Irrigated villages" = "#00A9E6",
  "Rainfed villages" = "#A900E6",
  "Pastoral villages" = "#FF73DF",
  "Residential irrigated croplands" = "#00FFC5",
  "Residential rainfed croplands" = "#E6E600",
  "Populated croplands" = "#FFFF73",
  "Remote croplands" = "#FFFFBE",
  "Residential rangelands" = "#E69800",
  "Populated rangelands" = "#FFD37F",
  "Remote rangelands" = "#FFEBAF",
  "Residential woodlands" = "#38A800",
  "Populated woodlands" = "#A5F57A",
  "Remote woodlands" = "#D3FFB2",
  "Inhabited drylands" = "#D9BD75",
  "Wild woodlands" = "#DAF2EA",
  "Wild drylands" = "#E1E1E1",
  "Ice" = "#FAFFFF"
)

anthrome_labels <- c(
  "11" = "Urban",
  "12" = "Mixed settlements",
  "21" = "Rice villages",
  "22" = "Irrigated villages",
  "23" = "Rainfed villages",
  "24" = "Pastoral villages",
  "31" = "Residential irrigated croplands",
  "32" = "Residential rainfed croplands",
  "33" = "Populated croplands",
  "34" = "Remote croplands",
  "41" = "Residential rangelands",
  "42" = "Populated rangelands",
  "43" = "Remote rangelands",
  "51" = "Residential woodlands",
  "52" = "Populated woodlands",
  "53" = "Remote woodlands",
  "54" = "Inhabited drylands",
  "61" = "Wild woodlands",
  "62" = "Wild drylands",
  "63" = "Ice"
)

map2017 <- map_data %>%
  mutate(
    anthrome = factor(
      anthrome_labels[as.character(anthrome_2017)],
      levels = anthrome_colors |> names()
    )
  )

cat("Creating 2017 map...\n")

p <- ggplot(map2017) +
  geom_sf(
    aes(fill = anthrome),
    color = NA
  ) +
  scale_fill_manual(
    values = anthrome_colors,
    name = "Anthrome"
  ) +
  coord_sf(
    crs = "+proj=eqearth +datum=WGS84"
  ) +
  theme_void() +
  theme(
    legend.position = "right",
    legend.title = element_text(size = 12, face = "bold"),
    legend.text = element_text(size = 9),
    plot.title = element_text(
      size = 18,
      face = "bold",
      hjust = 0.5
    ),
    plot.subtitle = element_text(
      size = 11,
      hjust = 0.5
    )
  ) +
  labs(
    title = "Anthromes of the World, 2017",
    subtitle = "HYDE 3.5 - Anthromes classification on the original Level 12 DGG"
  )

ggsave(
  "figures/anthromes_2017_global.png",
  p,
  width = 14,
  height = 8,
  dpi = 300,
  bg = "white"
)

cat("\nDONE\n")
cat("Saved: figures/anthromes_2017_global.png\n")



