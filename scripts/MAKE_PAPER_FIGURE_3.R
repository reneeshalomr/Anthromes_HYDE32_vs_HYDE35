library(readr)
library(dplyr)
library(ggplot2)
library(ggalluvial)
library(scales)

# Always run from project root
setwd('C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025')

out <- "FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURES"
dir.create(out, recursive=TRUE, showWarnings=FALSE)

x <- read_csv(
  "test_results/2017_comparison/2017_top_transitions.csv",
  show_col_types=FALSE
)

x <- x %>%
  mutate(
    old_anthrome=as.character(old_anthrome),
    new_anthrome=as.character(new_anthrome),
    cells=as.numeric(cells)
  ) %>%
  arrange(desc(cells))

total_changed <- sum(x$cells)

top25 <- x %>%
  slice_head(n=25)

other_cells <- total_changed - sum(top25$cells)

other <- data.frame(
  old_anthrome="Other",
  new_anthrome="Other",
  cells=other_cells,
  stringsAsFactors=FALSE
)

plot_data <- bind_rows(
  top25 %>% select(old_anthrome,new_anthrome,cells),
  other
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

plot_data <- plot_data %>%
  mutate(
    old_label=ifelse(
      old_anthrome=="Other",
      "Other",
      unname(names_map[old_anthrome])
    ),
    new_label=ifelse(
      new_anthrome=="Other",
      "Other",
      unname(names_map[new_anthrome])
    )
  )

anthrome_colors <- c(
  "Urban"="#A80000",
  "Mixed settlements"="#FF0000",
  "Rice villages"="#0070FF",
  "Irrigated villages"="#00A9E6",
  "Rainfed villages"="#A900E6",
  "Pastoral villages"="#FF73DF",
  "Residential irrigated croplands"="#00FFC5",
  "Residential rainfed croplands"="#E6E600",
  "Populated croplands"="#FFFF73",
  "Remote croplands"="#FFFFBE",
  "Residential rangelands"="#E69800",
  "Populated rangelands"="#FFD37F",
  "Remote rangelands"="#FFEBAF",
  "Residential woodlands"="#38A800",
  "Populated woodlands"="#A5F57A",
  "Remote woodlands"="#D3FFB2",
  "Inhabited drylands"="#D9BD75",
  "Wild woodlands"="#DAF2EA",
  "Wild drylands"="#E1E1E1",
  "Ice"="#FAFFFF",
  "Other"="#999999"
)

p <- ggplot(
  plot_data,
  aes(
    axis1=old_label,
    axis2=new_label,
    y=cells
  )
) +
  geom_alluvium(
    aes(fill=old_label),
    alpha=0.8,
    width=1/12
  ) +
  geom_stratum(
    width=1/8,
    fill="grey90",
    color="grey30"
  ) +
  geom_text(
    stat="stratum",
    aes(label=after_stat(stratum)),
    size=3.2
  ) +
  scale_fill_manual(
    values=anthrome_colors,
    drop=FALSE
  ) +
  scale_x_discrete(
    limits=c("HYDE 3.2","HYDE 3.5"),
    expand=c(.08,.08)
  ) +
  scale_y_continuous(
    labels=scales::comma,
    expand=c(0,0)
  ) +
  labs(
    title="Major Anthrome Transitions in 2017",
    subtitle=paste0(
      "Top 25 transitions plus Other; ",
      format(total_changed,big.mark=","),
      " cells differed between HYDE 3.2 and HYDE 3.5"
    ),
    x=NULL,
    y="Number of DGG cells",
    fill="HYDE 3.2 Anthrome"
  ) +
  theme_minimal(base_size=13) +
  theme(
    panel.grid=element_blank(),
    axis.text.x=element_text(face="bold",size=12),
    plot.title=element_text(face="bold"),
    legend.position="none"
  )

ggsave(
  file.path(out,"FIGURE_3_2017_HYDE32_HYDE35_TRANSITIONS.png"),
  p,
  width=13,
  height=9,
  dpi=400
)

ggsave(
  file.path(out,"FIGURE_3_2017_HYDE32_HYDE35_TRANSITIONS.pdf"),
  p,
  width=13,
  height=9
)

write_csv(
  plot_data,
  file.path(out,"FIGURE_3_TRANSITION_DATA.csv")
)

cat("\n========================================\n")
cat("FIGURE 3 CREATED SUCCESSFULLY\n")
cat("========================================\n")
cat("Source: 2017_top_transitions.csv\n")
cat("Total changed cells:",format(total_changed,big.mark=","),"\n")
cat("Transition types:",nrow(x),"\n")
cat("Top 25 cells:",format(sum(top25$cells),big.mark=","),"\n")
cat("Other cells:",format(other_cells,big.mark=","),"\n")
cat("Top 25 coverage:",round(sum(top25$cells)/total_changed*100,2),"%\n")
cat("PNG:",file.path(out,"FIGURE_3_2017_HYDE32_HYDE35_TRANSITIONS.png"),"\n")
cat("PDF:",file.path(out,"FIGURE_3_2017_HYDE32_HYDE35_TRANSITIONS.pdf"),"\n")



