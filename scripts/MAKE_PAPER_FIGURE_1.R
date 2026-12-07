library(readr)
library(ggplot2)

out <- "FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURES"
dir.create(out, recursive=TRUE, showWarnings=FALSE)

x <- read_csv(
  "test_results/full_historical_comparison/ALL_75_global_comparison.csv",
  show_col_types=FALSE
)

x$year <- factor(x$year, levels=x$year)

breaks <- levels(x$year)[
  unique(c(
    seq(1, length(levels(x$year)), by=8),
    length(levels(x$year))
  ))
]

p <- ggplot(
  x,
  aes(x=year, y=difference_percent, group=1)
) +
  geom_line(linewidth=0.9) +
  geom_point(size=1.5) +
  scale_x_discrete(breaks=breaks) +
  scale_y_continuous(
    limits=c(0, NA),
    expand=expansion(mult=c(0,0.05))
  ) +
  labs(
    title="HYDE 3.2 vs HYDE 3.5 Classification Difference",
    subtitle="Global difference across 75 historical time slices",
    x="Historical time slice",
    y="Different cells (%)"
  ) +
  theme_minimal(base_size=14) +
  theme(
    axis.text.x=element_text(angle=45, hjust=1),
    plot.title=element_text(face="bold"),
    panel.grid.minor=element_blank()
  )

ggsave(
  file.path(out, "FIGURE_1_GLOBAL_HISTORICAL_DIFFERENCE.png"),
  p,
  width=12,
  height=7,
  dpi=400
)

ggsave(
  file.path(out, "FIGURE_1_GLOBAL_HISTORICAL_DIFFERENCE.pdf"),
  p,
  width=12,
  height=7
)

cat("\nFIGURE 1 CREATED\n")
cat("PNG:", file.path(out, "FIGURE_1_GLOBAL_HISTORICAL_DIFFERENCE.png"), "\n")
cat("PDF:", file.path(out, "FIGURE_1_GLOBAL_HISTORICAL_DIFFERENCE.pdf"), "\n")
cat("Time slices:", nrow(x), "\n")
cat("2017 difference:", x$difference_percent[x$year=="2017AD"], "%\n")
cat("Maximum difference:", max(x$difference_percent), "%\n")
cat("Maximum year:", as.character(x$year[which.max(x$difference_percent)]), "\n")

