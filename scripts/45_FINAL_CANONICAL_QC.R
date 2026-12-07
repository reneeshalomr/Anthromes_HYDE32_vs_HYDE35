# ============================================================
# FINAL CANONICAL ANTHROMES QC
# ============================================================

root <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025"

out_dir <- file.path(root, "test_results", "FINAL_QC")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

expected_cells <- 1429024

valid_anthromes <- c(
  11,12,21,22,23,24,
  31,32,33,34,
  41,42,43,
  51,52,53,54,
  61,62,63
)

expected_columns <- c(
  "ANL12_ID","land_area","pot_veg","pot_vill",
  "region","country","L1_ID","cropland","grazing",
  "rice","irrigation","pop","urban","trees",
  "crops","used","anthrome"
)

# ------------------------------------------------------------
# Find Anthromes RDS files
# ------------------------------------------------------------

all_files <- list.files(
  file.path(root, "test_results"),
  pattern = "\\.rds$",
  full.names = TRUE
)

# Canonical rule:
# include *_anthromes.rds
# exclude *_classified.rds
# exclude obvious intermediate files

anthrome_files <- all_files[
  grepl("_anthromes\\.rds$", basename(all_files), ignore.case = TRUE)
]

# Also include 2025 if naming differs
anthrome_files <- unique(anthrome_files)

cat("============================================================\n")
cat("FINAL CANONICAL ANTHROMES QC\n")
cat("============================================================\n\n")

cat("Canonical Anthromes RDS files:", length(anthrome_files), "\n\n")

results <- list()

reference_classes <- NULL

for (i in seq_along(anthrome_files)) {

  f <- anthrome_files[i]

  cat("------------------------------------------------------------\n")
  cat("FILE", i, "OF", length(anthrome_files), "\n")
  cat("------------------------------------------------------------\n")
  cat(basename(f), "\n")

  x <- tryCatch(
    readRDS(f),
    error = function(e) NULL
  )

  if (is.null(x)) {
    results[[i]] <- data.frame(
      file = basename(f),
      rows = NA,
      columns = NA,
      unique_ids = NA,
      duplicate_ids = NA,
      missing_ids = NA,
      missing_anthrome = NA,
      invalid_anthromes = NA,
      classes_present = NA,
      columns_match = FALSE,
      classes_match = FALSE,
      cells_match = FALSE,
      overall_pass = FALSE
    )
    next
  }

  rows <- nrow(x)
  cols <- ncol(x)

  unique_ids <- length(unique(x$ANL12_ID))
  duplicate_ids <- sum(duplicated(x$ANL12_ID))
  missing_ids <- sum(is.na(x$ANL12_ID))
  missing_anthrome <- sum(is.na(x$anthrome))

  invalid <- unique(
    x$anthrome[
      !is.na(x$anthrome) &
      !(x$anthrome %in% valid_anthromes)
    ]
  )

  invalid_anthromes <- length(invalid)

  classes_present <- length(unique(
    x$anthrome[!is.na(x$anthrome)]
  ))

  columns_match <- identical(
    names(x),
    expected_columns
  )

  current_classes <- sapply(x, class)

  if (is.null(reference_classes)) {
    reference_classes <- current_classes
  }

  classes_match <- identical(
    current_classes,
    reference_classes
  )

  cells_match <-
    rows == expected_cells &&
    unique_ids == expected_cells &&
    duplicate_ids == 0 &&
    missing_ids == 0

  overall_pass <-
    cells_match &&
    missing_anthrome == 0 &&
    invalid_anthromes == 0 &&
    columns_match &&
    classes_match

  cat("Rows:", rows, "\n")
  cat("Columns:", cols, "\n")
  cat("Unique IDs:", unique_ids, "\n")
  cat("Duplicate IDs:", duplicate_ids, "\n")
  cat("Missing IDs:", missing_ids, "\n")
  cat("Missing Anthromes:", missing_anthrome, "\n")
  cat("Invalid Anthromes:", invalid_anthromes, "\n")
  cat("Classes:", classes_present, "\n")
  cat("Columns match:", columns_match, "\n")
  cat("Classes match:", classes_match, "\n")
  cat("Overall:", ifelse(overall_pass, "PASS", "FAIL"), "\n")

  results[[i]] <- data.frame(
    file = basename(f),
    rows = rows,
    columns = cols,
    unique_ids = unique_ids,
    duplicate_ids = duplicate_ids,
    missing_ids = missing_ids,
    missing_anthrome = missing_anthrome,
    invalid_anthromes = invalid_anthromes,
    classes_present = classes_present,
    columns_match = columns_match,
    classes_match = classes_match,
    cells_match = cells_match,
    overall_pass = overall_pass,
    stringsAsFactors = FALSE
  )
}

qc <- do.call(rbind, results)

write.csv(
  qc,
  file.path(out_dir, "FINAL_CANONICAL_ANTHROMES_QC.csv"),
  row.names = FALSE
)

passed <- sum(qc$overall_pass)
failed <- sum(!qc$overall_pass)

cat("\n\n============================================================\n")
cat("FINAL QC RESULT\n")
cat("============================================================\n\n")

cat("Canonical files:", nrow(qc), "\n")
cat("PASS:", passed, "\n")
cat("FAIL:", failed, "\n\n")

if (failed == 0) {

  cat("============================================\n")
  cat("QC RESULT: ALL CANONICAL DATASETS PASS\n")
  cat("============================================\n")

} else {

  cat("============================================\n")
  cat("QC RESULT: REVIEW REQUIRED\n")
  cat("============================================\n\n")

  print(qc$file[!qc$overall_pass])
}

cat("\nReport:\n")
cat(file.path(out_dir, "FINAL_CANONICAL_ANTHROMES_QC.csv"), "\n")

cat("\n============================================================\n")
