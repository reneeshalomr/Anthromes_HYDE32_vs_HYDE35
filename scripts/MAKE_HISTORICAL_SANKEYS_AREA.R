# MAKE_HISTORICAL_SANKEYS_AREA.R
# Full 75-slice HYDE 3.2 vs HYDE 3.5 historical Sankeys.
# Uses the same validated baseline/RDS workflow as 35_full_historical_comparison.R.
# Transition weights are exact HYDE 3.5 DGG land_area (km2), not cell counts.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(ggplot2)
  library(ggalluvial)
  library(scales)
})

root <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025"
old_file <- file.path(root, "../Original_compendium/output/an12_dgg_baseline_reproduced.csv")
rds_dir <- file.path(root, "test_results")
outdir <- file.path(root, "FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURES/HISTORICAL_SANKEYS_AREA")
dir.create(outdir, recursive = TRUE, showWarnings = FALSE)

anthrome_names <- c(
  `11`="Urban", `12`="Mixed settlements", `21`="Rice villages",
  `22`="Irrigated villages", `23`="Rainfed villages", `24`="Pastoral villages",
  `31`="Residential irrigated croplands", `32`="Residential rainfed croplands",
  `33`="Populated croplands", `34`="Remote croplands",
  `41`="Residential rangelands", `42`="Populated rangelands",
  `43`="Remote rangelands", `51`="Residential woodlands",
  `52`="Populated woodlands", `53`="Remote woodlands",
  `54`="Inhabited drylands", `61`="Wild woodlands",
  `62`="Wild drylands", `63`="Ice"
)

colors <- c(
  "Urban"="#A80000","Mixed settlements"="#FF0000",
  "Rice villages"="#0070FF","Irrigated villages"="#00A9E6",
  "Rainfed villages"="#A900E6","Pastoral villages"="#FF73DF",
  "Residential irrigated croplands"="#00FFC5",
  "Residential rainfed croplands"="#E6E600",
  "Populated croplands"="#FFFF73","Remote croplands"="#FFFFBE",
  "Residential rangelands"="#E69800","Populated rangelands"="#FFD37F",
  "Remote rangelands"="#FFEBAF","Residential woodlands"="#38A800",
  "Populated woodlands"="#A5F57A","Remote woodlands"="#D3FFB2",
  "Inhabited drylands"="#D9BD75","Wild woodlands"="#DAF2EA",
  "Wild drylands"="#E1E1E1","Ice"="#FAFFFF","Other"="#BDBDBD"
)

old <- read.csv(old_file, check.names = FALSE)
old_ids <- as.numeric(old$id)

rds_files <- list.files(rds_dir, pattern="^hyde35_.*_anthromes\\.rds$", full.names=TRUE)
rds_names <- basename(rds_files)
rds_years <- sub("^hyde35_(.*)_anthromes\\.rds$", "\\1", rds_names)
old_years <- names(old)[-1]
years <- old_years[old_years %in% rds_years]

if (length(years) != 75) {
  stop("Expected 75 historical slices, found ", length(years))
}

# Resolve DGG file for a year. The special 2000 historical file is handled explicitly.
find_dgg <- function(yr) {
  candidates <- c(
    file.path(rds_dir, paste0("hyde35_", yr, "_dgg.rds")),
    file.path(rds_dir, paste0("hyde35_", sub("AD$|BC$","",yr), "_dgg.rds"))
  )
  # For the 2000 historical slice, prefer the ordinary 2000 DGG if available.
  hit <- candidates[file.exists(candidates)]
  if (length(hit) == 0) stop("No HYDE 3.5 DGG RDS found for ", yr)
  hit[1]
}

all_summary <- list()
all_transitions <- list()

for (i in seq_along(years)) {
  yr <- years[i]
  cat("\n[", i, "/", length(years), "] ", yr, "\n", sep="")

  new <- readRDS(rds_files[rds_years == yr][1])
  dgg_path <- find_dgg(yr)
  dgg <- readRDS(dgg_path)

  if (!all(c("ANL12_ID","land_area") %in% names(dgg))) {
    stop("DGG file for ", yr, " lacks ANL12_ID and/or land_area")
  }

  old_class <- as.integer(old[[yr]])
  new_ids <- as.numeric(new$ANL12_ID)

  if (length(new_ids) == length(old_ids) && all(new_ids == old_ids)) {
    new_class <- as.integer(new$anthrome)
  } else {
    idx <- match(old_ids, new_ids)
    if (anyNA(idx)) stop("Missing DGG IDs in HYDE 3.5 for ", yr)
    new_class <- as.integer(new$anthrome[idx])
  }

  # Match DGG area to the baseline ordering.
  dgg_idx <- match(old_ids, as.numeric(dgg$ANL12_ID))
  if (anyNA(dgg_idx)) stop("Missing DGG IDs for area in ", yr)
  area <- as.numeric(dgg$land_area[dgg_idx])

  keep <- !is.na(old_class) & !is.na(new_class) & !is.na(area) &
          old_class != new_class & area >= 0

  cell_df <- data.frame(
    old_id = old_class[keep],
    new_id = new_class[keep],
    area_km2 = area[keep]
  )

  if (nrow(cell_df) == 0) next

  trans <- cell_df %>%
    group_by(old_id, new_id) %>%
    summarise(
      changed_area_km2 = sum(area_km2, na.rm=TRUE),
      cells = n(),
      .groups="drop"
    ) %>%
    arrange(desc(changed_area_km2)) %>%
    mutate(
      year = yr,
      old_name = unname(anthrome_names[as.character(old_id)]),
      new_name = unname(anthrome_names[as.character(new_id)])
    )

  total_area <- sum(trans$changed_area_km2)
  cutoff <- which(cumsum(trans$changed_area_km2) / total_area >= 0.75)[1]
  shown <- trans[seq_len(cutoff),,drop=FALSE]
  other <- if (cutoff < nrow(trans)) trans[(cutoff+1):nrow(trans),,drop=FALSE] else trans[0,,drop=FALSE]

  # Keep the "Other" bucket <=25% of changed area whenever possible.
  shown_area <- sum(shown$changed_area_km2)
  other_area <- total_area - shown_area

  plotdata <- shown %>%
    transmute(
      old_name = factor(old_name, levels=unique(c(old_name,"Other"))),
      new_name = factor(new_name, levels=unique(c(new_name,"Other"))),
      area_km2 = changed_area_km2
    )

  if (nrow(other) > 0) {
    plotdata <- bind_rows(
      plotdata,
      data.frame(
        old_name=factor("Other", levels=levels(plotdata$old_name)),
        new_name=factor("Other", levels=levels(plotdata$new_name)),
        area_km2=other_area
      )
    )
  }

  p <- ggplot(plotdata, aes(axis1=old_name, axis2=new_name, y=area_km2)) +
    geom_alluvium(aes(fill=old_name), width=.24, alpha=.88) +
    geom_stratum(aes(fill=after_stat(stratum)), width=.24, color="grey25") +
    geom_text(stat="stratum", aes(label=after_stat(stratum)), size=2.7) +
    scale_fill_manual(values=colors, drop=FALSE) +
    scale_x_discrete(limits=c("HYDE 3.2","HYDE 3.5"), expand=c(.12,.12)) +
    scale_y_continuous(labels=label_number(big.mark=",")) +
    labs(
      title=paste0("Major Anthrome reassignment pathways: ", yr),
      subtitle=paste0(
        "Changed area = ", format(round(total_area), big.mark=","), " km² (", formatC(sum(trans$cells), format="e", digits=2), " DGG cells); displayed pathways = ",
        " kmÂ²; displayed pathways = ",
        round(shown_area/total_area*100,1), "%; Other = ",
        round(other_area/total_area*100,1), "%"
      ),
      x=NULL,
      y="Changed area (kmÂ²)"
    ) +
    theme_minimal(base_size=12) +
    theme(
      legend.position="none",
      panel.grid.minor=element_blank(),
      axis.text.x=element_text(size=12, face="bold"),
      plot.title=element_text(face="bold", size=15)
    )

  ggsave(file.path(outdir,paste0("SANKEY_",yr,"_AREA.png")),
         p, width=14, height=10, dpi=300)
  ggsave(file.path(outdir,paste0("SANKEY_",yr,"_AREA.pdf")),
         p, width=14, height=10)

  all_transitions[[i]] <- trans
  all_summary[[i]] <- data.frame(
    year=yr,
    changed_cells=sum(trans$cells),
    changed_area_km2=total_area,
    transition_types=nrow(trans),
    displayed_pathways=cutoff,
    displayed_area_km2=shown_area,
    other_area_km2=other_area,
    displayed_percent=shown_area/total_area*100,
    other_percent=other_area/total_area*100
  )

  cat("  changed cells:", sum(trans$cells),
      " | changed area:", round(total_area), "km2",
      " | pathways:", nrow(trans),
      " | displayed:", cutoff,
      " | Other:", round(other_area/total_area*100,2), "%\n")
}

summary_df <- bind_rows(all_summary)
transitions_df <- bind_rows(all_transitions)

write_csv(summary_df, file.path(outdir,"ALL_75_HISTORICAL_SANKEY_SUMMARY.csv"))
write_csv(transitions_df, file.path(outdir,"ALL_75_HISTORICAL_TRANSITIONS_AREA.csv"))

# Representative years requested by Erle:
# early significant difference = 1000AD, peak global difference = 1890AD,
# present endpoint = 2017AD; 8000BC retained as optional early-Holocene panel.
representative <- summary_df %>%
  filter(year %in% c("8000BC","1000AD","1890AD","2017AD"))
write_csv(representative, file.path(outdir,"REPRESENTATIVE_SANKEY_SELECTION.csv"))

cat("\n============================================================\n")
cat("FULL HISTORICAL AREA-WEIGHTED SANKEY GENERATION COMPLETE\n")
cat("Slices:", nrow(summary_df), "\n")
cat("Output:", outdir, "\n")
cat("============================================================\n")

