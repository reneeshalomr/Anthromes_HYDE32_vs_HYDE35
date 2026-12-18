# ============================================================
# FINAL QC AUDIT - ALL ANTHROMES RDS DATASETS
# ============================================================

root <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025"

out_dir <- file.path(root, "test_results", "FINAL_QC")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

cat("============================================================\n")
cat("FINAL ANTHROMES RDS QUALITY CONTROL AUDIT\n")
cat("============================================================\n\n")

# ------------------------------------------------------------
# SETTINGS
# ------------------------------------------------------------

expected_cells <- 1429024

valid_anthromes <- c(
  11,12,21,22,23,24,
  31,32,33,34,
  41,42,43,
  51,52,53,54,
  61,62,63
)

expected_columns <- c(
  "ANL12_ID",
  "land_area",
  "pot_veg",
  "pot_vill",
  "region",
  "country",
  "L1_ID",
  "cropland",
  "grazing",
  "rice",
  "irrigation",
  "pop",
  "urban",
  "trees",
  "crops",
  "used",
  "anthrome"
)

# ------------------------------------------------------------
# FIND ALL RDS FILES
# ------------------------------------------------------------

all_files <- list.files(
  root,
  pattern = "\\.rds$",
  recursive = TRUE,
  full.names = TRUE
)

cat("Total RDS files found:", length(all_files), "\n")

# ------------------------------------------------------------
# IDENTIFY FILES THAT ACTUALLY CONTAIN ANTHROME DATA
# ------------------------------------------------------------

anthrome_files <- character(0)

cat("\nScanning RDS files for Anthromes datasets...\n")

for (f in all_files) {

  result <- tryCatch({

    x <- readRDS(f)

    if (is.data.frame(x) && "anthrome" %in% names(x)) {
      TRUE
    } else {
      FALSE
    }

  }, error = function(e) {
    FALSE
  })

  if (result) {
    anthrome_files <- c(anthrome_files, f)
  }
}

cat("Anthromes RDS files found:", length(anthrome_files), "\n\n")

# ------------------------------------------------------------
# AUDIT EACH FILE
# ------------------------------------------------------------

results <- list()

reference_columns <- NULL
reference_classes <- NULL

for (i in seq_along(anthrome_files)) {

  f <- anthrome_files[i]

  cat("------------------------------------------------------------\n")
  cat("FILE", i, "OF", length(anthrome_files), "\n")
  cat("------------------------------------------------------------\n")
  cat(basename(f), "\n")

  relative_path <- sub(
    paste0("^", gsub("\\\\", "/", root), "/?"),
    "",
    gsub("\\\\", "/", f)
  )

  file_size_mb <- round(file.info(f)$size / 1024^2, 2)

  read_success <- TRUE
  read_error <- ""

  x <- tryCatch(
    readRDS(f),
    error = function(e) {
      read_success <<- FALSE
      read_error <<- conditionMessage(e)
      NULL
    }
  )

  if (!read_success) {

    results[[i]] <- data.frame(
      file = basename(f),
      relative_path = relative_path,
      file_size_mb = file_size_mb,
      read_success = FALSE,
      read_error = read_error,
      rows = NA,
      columns = NA,
      unique_ids = NA,
      duplicate_ids = NA,
      missing_ids = NA,
      missing_anthrome = NA,
      invalid_anthromes = NA,
      classes_present = NA,
      columns_match = NA,
      classes_match = NA,
      expected_cells = expected_cells,
      cells_match = FALSE,
      stringsAsFactors = FALSE
    )

    next
  }

  # Dimensions
  rows <- nrow(x)
  cols <- ncol(x)

  # IDs
  unique_ids <- if ("ANL12_ID" %in% names(x)) {
    length(unique(x$ANL12_ID))
  } else {
    NA
  }

  duplicate_ids <- if ("ANL12_ID" %in% names(x)) {
    sum(duplicated(x$ANL12_ID))
  } else {
    NA
  }

  missing_ids <- if ("ANL12_ID" %in% names(x)) {
    sum(is.na(x$ANL12_ID))
  } else {
    NA
  }

  # Anthrome checks
  missing_anthrome <- sum(is.na(x$anthrome))

  invalid_values <- sort(
    unique(
      x$anthrome[
        !is.na(x$anthrome) &
        !(x$anthrome %in% valid_anthromes)
      ]
    )
  )

  invalid_anthromes <- length(invalid_values)

  classes_present <- length(unique(
    x$anthrome[!is.na(x$anthrome)]
  ))

  # Column structure
  current_columns <- names(x)

  columns_match <- identical(
    current_columns,
    expected_columns
  )

  current_classes <- sapply(x, class)

  if (is.null(reference_columns)) {
    reference_columns <- current_columns
    reference_classes <- current_classes
  }

  classes_match <- identical(
    current_classes,
    reference_classes
  )

  # Cell count
  cells_match <- rows == expected_cells &&
                 unique_ids == expected_cells &&
                 duplicate_ids == 0 &&
                 missing_ids == 0

  # Print summary
  cat("Rows:", rows, "\n")
  cat("Columns:", cols, "\n")
  cat("Unique ANL12_ID:", unique_ids, "\n")
  cat("Duplicate IDs:", duplicate_ids, "\n")
  cat("Missing IDs:", missing_ids, "\n")
  cat("Missing Anthrome:", missing_anthrome, "\n")
  cat("Invalid Anthrome values:", invalid_anthromes, "\n")
  cat("Anthrome classes present:", classes_present, "\n")
  cat("Columns match expected:", columns_match, "\n")
  cat("Column classes match:", classes_match, "\n")
  cat("Cell structure PASS:", cells_match, "\n")
  cat("File size:", file_size_mb, "MB\n")

  if (invalid_anthromes > 0) {
    cat("INVALID VALUES:\n")
    print(invalid_values)
  }

  results[[i]] <- data.frame(
    file = basename(f),
    relative_path = relative_path,
    file_size_mb = file_size_mb,
    read_success = TRUE,
    read_error = "",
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
    expected_cells = expected_cells,
    cells_match = cells_match,
    stringsAsFactors = FALSE
  )
}

# ------------------------------------------------------------
# COMBINE RESULTS
# ------------------------------------------------------------

qc <- do.call(rbind, results)

# ------------------------------------------------------------
# OVERALL STATUS
# ------------------------------------------------------------

qc$overall_pass <- with(
  qc,
  read_success &
  cells_match &
  missing_anthrome == 0 &
  invalid_anthromes == 0 &
  columns_match &
  classes_match
)

# ------------------------------------------------------------
# SAVE CSV
# ------------------------------------------------------------

csv_file <- file.path(
  out_dir,
  "ANTHROMES_RDS_QC_REPORT.csv"
)

write.csv(
  qc,
  csv_file,
  row.names = FALSE
)

# ------------------------------------------------------------
# SAVE STRUCTURE REFERENCE
# ------------------------------------------------------------

structure_file <- file.path(
  out_dir,
  "ANTHROMES_RDS_STRUCTURE_REFERENCE.txt"
)

con <- file(structure_file, open = "wt")

writeLines(
  c(
    "FINAL ANTHROMES DATA STRUCTURE",
    "==============================",
    "",
    paste("Expected cells:", expected_cells),
    paste("Anthrome codes:", paste(valid_anthromes, collapse = ", ")),
    "",
    "Expected columns:",
    paste(expected_columns, collapse = ", "),
    ""
  ),
  con
)

if (length(anthrome_files) > 0) {

  reference <- readRDS(anthrome_files[1])

  writeLines(
    c(
      "Reference file:",
      basename(anthrome_files[1]),
      "",
      "Dimensions:",
      paste(dim(reference), collapse = " x "),
      "",
      "Column classes:",
      paste(
        names(reference),
        sapply(reference, class),
        sep = " : ",
        collapse = "\n"
      ),
      ""
    ),
    con
  )
}

close(con)

# ------------------------------------------------------------
# SUMMARY
# ------------------------------------------------------------

summary_file <- file.path(
  out_dir,
  "ANTHROMES_RDS_QC_SUMMARY.txt"
)

total_files <- nrow(qc)
passed_files <- sum(qc$overall_pass)
failed_files <- sum(!qc$overall_pass)

summary_lines <- c(
  "============================================================",
  "FINAL ANTHROMES RDS QUALITY CONTROL SUMMARY",
  "============================================================",
  "",
  paste("Total RDS files scanned:", length(all_files)),
  paste("Anthromes RDS files identified:", total_files),
  paste("Files passing all QC checks:", passed_files),
  paste("Files failing QC checks:", failed_files),
  "",
  paste("Expected cells per dataset:", expected_cells),
  "",
  "QC criteria:",
  " - RDS file can be read",
  " - 1,429,024 rows",
  " - 1,429,024 unique ANL12_ID values",
  " - no duplicate ANL12_ID values",
  " - no missing ANL12_ID values",
  " - no missing Anthrome values",
  " - no invalid Anthrome codes",
  " - expected column structure",
  " - consistent column classes",
  "",
  "============================================================",
  "FILE STATUS",
  "============================================================",
  ""
)

for (i in seq_len(nrow(qc))) {

  status <- if (qc$overall_pass[i]) "PASS" else "FAIL"

  summary_lines <- c(
    summary_lines,
    paste(
      status,
      "|",
      qc$file[i],
      "|",
      qc$rows[i],
      "rows |",
      qc$classes_present[i],
      "classes"
    )
  )
}

summary_lines <- c(
  summary_lines,
  "",
  "============================================================",
  "OVERALL RESULT",
  "============================================================",
  "",
  if (failed_files == 0) {
    "QC RESULT: PASS - ALL ANTHROMES DATASETS PASSED."
  } else {
    paste(
      "QC RESULT: REVIEW REQUIRED -",
      failed_files,
      "FILE(S) FAILED."
    )
  },
  ""
)

writeLines(summary_lines, summary_file)

# ------------------------------------------------------------
# CONSOLE SUMMARY
# ------------------------------------------------------------

cat("\n\n============================================================\n")
cat("FINAL QC COMPLETE\n")
cat("============================================================\n\n")

cat("Anthromes RDS files:", total_files, "\n")
cat("PASS:", passed_files, "\n")
cat("FAIL:", failed_files, "\n\n")

if (failed_files == 0) {
  cat("QC RESULT: PASS\n")
  cat("ALL ANTHROMES DATASETS PASSED.\n")
} else {
  cat("QC RESULT: REVIEW REQUIRED\n")
  cat("Files requiring review:\n")
  print(qc$file[!qc$overall_pass])
}

cat("\nReports saved to:\n")
cat(out_dir, "\n\n")

cat("CSV:\n")
cat(csv_file, "\n\n")

cat("Summary:\n")
cat(summary_file, "\n\n")

cat("============================================================\n")
