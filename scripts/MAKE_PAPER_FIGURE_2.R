library(readr)
library(ggplot2)

out <- "FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURES"
dir.create(out, recursive=TRUE, showWarnings=FALSE)

x <- read_csv(
  "test_results/named_region_potveg_analysis/ALL_75_NAMED_REGIONAL_COMPARISON.csv",
  show_col_types=FALSE
)

x$year <- factor(x$year, levels=unique(x$year))

breaks <- levels(x$year)[
  unique(c(
    seq(1, length(levels(x$year)), by=8),
    length(levels(x$year))
  ))
]

p <- ggplot(
  x,
  aes(
    x=year,
    y=difference_percent,
    group=1
  )
) +
  geom_line(linewidth=0.8) +
  facet_wrap(~region_label, ncol=2) +
  scale_x_discrete(breaks=breaks) +
  scale_y_continuous(
    limits=c(0,35),
    breaks=seq(0,35,5)
  ) +
  labs(
    title="HYDE 3.2 vs HYDE 3.5 Difference by Region",
    subtitle="Classification disagreement across 75 historical time slices",
    x="Historical time slice",
    y="Different cells (%)"
  ) +
  theme_minimal(base_size=13) +
  theme(
    axis.text.x=element_text(angle=45, hjust=1),
    plot.title=element_text(face="bold"),
    panel.grid.minor=element_blank(),
    strip.text=element_text(face="bold")
  )

ggsave(
  file.path(out, "FIGURE_2_REGIONAL_HISTORICAL_DIFFERENCE.png"),
  p,
  width=12,
  height=14,
  dpi=400
)

ggsave(
  file.path(out, "FIGURE_2_REGIONAL_HISTORICAL_DIFFERENCE.pdf"),
  p,
  width=12,
  height=14
)

cat("\nFIGURE 2 CREATED\n")
cat("Regions:", length(unique(x$region_label)), "\n")
cat("Time slices:", length(unique(x$year)), "\n")
cat("PNG:", file.path(out, "FIGURE_2_REGIONAL_HISTORICAL_DIFFERENCE.png"), "\n")
cat("PDF:", file.path(out, "FIGURE_2_REGIONAL_HISTORICAL_DIFFERENCE.pdf"), "\n")
