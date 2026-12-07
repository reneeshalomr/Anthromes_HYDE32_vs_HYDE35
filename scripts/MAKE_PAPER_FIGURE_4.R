library(readr)
library(dplyr)
library(ggplot2)

out <- "FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURES"
dir.create(out, recursive=TRUE, showWarnings=FALSE)

x <- read_csv(
  "test_results/2017_comparison/2017_area_comparison.csv",
  show_col_types=FALSE
)

names_map <- c(
  "11"="Urban",
  "12"="Mixed settlements",
  "21"="Rice villages",
  "22"="Irrigated villages",
  "23"="Rainfed villages",
  "24"="Pastoral villages",
  "31"="Residential irrigated croplands",
  "32"="Residential rainfed croplands",
  "33"="Populated croplands",
  "34"="Remote croplands",
  "41"="Residential rangelands",
  "42"="Populated rangelands",
  "43"="Remote rangelands",
  "51"="Residential woodlands",
  "52"="Populated woodlands",
  "53"="Remote woodlands",
  "54"="Inhabited drylands",
  "61"="Wild woodlands",
  "62"="Wild drylands",
  "63"="Ice"
)

x <- x %>%
  mutate(
    anthrome=as.character(anthrome),
    dataset=as.character(dataset),
    name=unname(names_map[anthrome])
  )

# Calculate HYDE 3.5 minus HYDE 3.2 area
wide <- x %>%
  select(anthrome,name,dataset,area_km2) %>%
  tidyr::pivot_wider(
    names_from=dataset,
    values_from=area_km2
  ) %>%
  mutate(
    difference_km2=`HYDE 3.5`-`HYDE 3.2`
  ) %>%
  arrange(difference_km2)

write_csv(
  wide,
  file.path(out,"FIGURE_4_AREA_DIFFERENCES_DATA.csv")
)

p <- ggplot(
  wide,
  aes(
    x=reorder(name,difference_km2),
    y=difference_km2
  )
) +
  geom_col() +
  geom_hline(yintercept=0, linewidth=0.6) +
  coord_flip() +
  scale_y_continuous(
    labels=scales::comma
  ) +
  labs(
    title="Difference in Anthrome Area in 2017",
    subtitle="HYDE 3.5 area minus HYDE 3.2 area",
    x=NULL,
    y="Difference in area (km2)"
  ) +
  theme_minimal(base_size=13) +
  theme(
    panel.grid.minor=element_blank(),
    plot.title=element_text(face="bold")
  )

ggsave(
  file.path(out,"FIGURE_4_2017_AREA_DIFFERENCES.png"),
  p,
  width=11,
  height=9,
  dpi=400
)

ggsave(
  file.path(out,"FIGURE_4_2017_AREA_DIFFERENCES.pdf"),
  p,
  width=11,
  height=9
)

cat("\n========================================\n")
cat("FIGURE 4 CREATED SUCCESSFULLY\n")
cat("========================================\n")
cat("Anthrome classes:",nrow(wide),"\n")
cat("PNG:",file.path(out,"FIGURE_4_2017_AREA_DIFFERENCES.png"),"\n")
cat("PDF:",file.path(out,"FIGURE_4_2017_AREA_DIFFERENCES.pdf"),"\n")
cat("\nLargest positive area differences:\n")
print(head(wide %>% arrange(desc(difference_km2)),5))

cat("\nLargest negative area differences:\n")
print(head(wide %>% arrange(difference_km2),5))
