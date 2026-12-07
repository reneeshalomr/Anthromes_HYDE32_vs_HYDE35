root <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025"
scripts <- file.path(root, "SCRIPTS")
rscript <- "C:/Program Files/R/R-4.6.1/bin/Rscript.exe"

cat("\n========================================\n")
cat("ANTHROMES 2025 MASTER BUILD\n")
cat("========================================\n")

setwd(root)

run_script <- function(name) {
  cat("\n>>> RUNNING:", name, "\n")

  script_path <- file.path(scripts, name)

  if (!file.exists(script_path)) {
    stop("SCRIPT NOT FOUND: ", script_path)
  }

  status <- system2(
    rscript,
    script_path
  )

  if (!identical(status, 0L)) {
    stop(
      "\nBUILD FAILED\n",
      "Script: ", name, "\n",
      "Exit status: ", status
    )
  }

  cat("<<< SUCCESS:", name, "\n")
}

scripts_to_run <- c(
  "BUILD_MANUSCRIPT_RESULTS.R",
  "BUILD_PAPER_PACKAGE.R",
  "MAKE_PAPER_FIGURE_1.R",
  "MAKE_PAPER_FIGURE_2.R",
  "MAKE_PAPER_FIGURE_3.R",
  "MAKE_PAPER_FIGURE_4.R",
  "39_replot_historical_area_figures.R",
  "45_FINAL_CANONICAL_QC.R"
)

for (script_name in scripts_to_run) {
  run_script(script_name)
}

expected_files <- c(
  "FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURES/FIGURE_1_GLOBAL_HISTORICAL_DIFFERENCE.png",
  "FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURES/FIGURE_2_REGIONAL_HISTORICAL_DIFFERENCE.png",
  "FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURES/FIGURE_3_2017_HYDE32_HYDE35_TRANSITIONS.png",
  "FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURES/FIGURE_4_2017_AREA_DIFFERENCES.png",
  "figures/historical_anthrome_area_timecourses/HYDE35_ALL_ANTHROMES_HISTORICAL_AREA_v2.png",
  "figures/historical_anthrome_area_timecourses/HYDE35_HUMAN_DOMINATED_ANTHROMES_HISTORICAL_AREA_v2.png",
  "figures/historical_anthrome_area_timecourses/HYDE35_MAJOR_ANTHROME_GROUPS_HISTORICAL_AREA_v2.png"
)

missing <- expected_files[!file.exists(expected_files)]

if (length(missing) > 0) {
  stop(
    "\nBUILD FAILED: expected output files are missing:\n",
    paste(missing, collapse = "\n")
  )
}

cat("\n========================================\n")
cat("ALL BUILD STEPS PASSED\n")
cat("ALL EXPECTED FIGURES EXIST\n")
cat("========================================\n")
cat("\nMASTER BUILD COMPLETE\n")
cat("========================================\n")





