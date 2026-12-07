library(readr)
library(dplyr)

root <- "FINAL_FOR_ERLE/PAPER_PACKAGE"

global <- read_csv(
  file.path(root,"RESULTS_TABLES","TABLE_1_GLOBAL_HISTORICAL_SUMMARY.csv"),
  show_col_types=FALSE
)

g2017 <- read_csv(
  file.path(root,"RESULTS_TABLES","TABLE_2_2017_GLOBAL_COMPARISON.csv"),
  show_col_types=FALSE
)

regional <- read_csv(
  file.path(root,"RESULTS_TABLES","TABLE_3_2017_REGIONAL_RESULTS.csv"),
  show_col_types=FALSE
)

transitions <- read_csv(
  file.path(root,"RESULTS_TABLES","TABLE_4_TOP_10_TRANSITIONS.csv"),
  show_col_types=FALSE
)

areas <- read_csv(
  file.path(root,"RESULTS_TABLES","TABLE_5_2017_AREA_DIFFERENCES.csv"),
  show_col_types=FALSE
)

# -----------------------------------------
# 3.1 GLOBAL HISTORICAL DIFFERENCES
# -----------------------------------------

section1 <- paste0(
"3.1 Global historical differences\n\n",
"Across the 75 historical time slices examined, the classification difference ",
"between HYDE 3.2 and HYDE 3.5 varied substantially through time. ",
"The maximum difference was ",
round(global$maximum_difference[1],2),
"% in ",
global$maximum_difference_year[1],
", while the minimum was ",
round(global$minimum_difference[1],2),
"% in ",
global$minimum_difference_year[1],
". In 2017, ",
format(g2017$different_cells[1],big.mark=","),
" of ",
format(g2017$total_cells[1],big.mark=","),
" DGG cells differed between the two datasets, corresponding to an ",
round(g2017$difference_percent[1],2),
"% classification difference and ",
round(g2017$agreement_percent[1],2),
"% agreement."
)

# -----------------------------------------
# 3.2 REGIONAL DIFFERENCES
# -----------------------------------------

regional_names <- c(
  `1`="Africa",
  `2`="Asia",
  `3`="Eurasia",
  `4`="Europe",
  `5`="Latin America",
  `6`="Near East",
  `7`="North America",
  `8`="Oceania"
)

regional <- regional %>%
  mutate(region_name = unname(regional_names[as.character(region)])) %>%
  arrange(desc(difference_percent))

regional_text <- paste0(
  paste0(
    regional$region_name[1:3],
    " (",
    sprintf("%.2f", regional$difference_percent[1:3]),
    "%)"
  ),
  collapse=", "
)

section2 <- paste0(
  "3.2 Regional patterns

",
  "The magnitude of classification differences varied among regions. ",
  "In 2017, the highest differences were observed in ",
  regional_text,
  ". The lowest difference occurred in North America (3.65%). ",
  "The magnitude of disagreement between HYDE 3.2 and HYDE 3.5 was therefore not spatially uniform. ",
  "Regional differences were also evaluated across all 75 historical time slices, ",
  "revealing temporal variation in the spatial distribution of disagreement.

"
)

# -----------------------------------------
# 3.3 TRANSITIONS
# -----------------------------------------

section3 <- paste0(
"3.3 Anthrome transitions\n\n",
"The 2017 comparison identified 176 distinct Anthrome transition types ",
"among the ",
format(g2017$different_cells[1],big.mark=","),
" cells that differed between HYDE 3.2 and HYDE 3.5. ",
"The ten most frequent transitions accounted for ",
round(sum(transitions$percent_changed),2),
"% of all changed cells. ",
"The most frequent transition involved Anthrome ",
transitions$old_anthrome[1],
" to Anthrome ",
transitions$new_anthrome[1],
", with ",
format(transitions$cells[1],big.mark=","),
" cells. ",
"Other prominent transitions included ",
transitions$old_anthrome[2],
" to ",
transitions$new_anthrome[2],
" (",
format(transitions$cells[2],big.mark=","),
" cells) and ",
transitions$old_anthrome[3],
" to ",
transitions$new_anthrome[3],
" (",
format(transitions$cells[3],big.mark=","),
" cells). ",
"The observed differences were distributed across multiple Anthrome-to-Anthrome transitions rather than concentrated in a single transition."
)

# -----------------------------------------
# 3.4 AREA DIFFERENCES
# -----------------------------------------

positive <- areas %>%
  arrange(desc(difference_km2)) %>%
  slice_head(n=3)

negative <- areas %>%
  arrange(difference_km2) %>%
  slice_head(n=3)

section4 <- paste0(
"3.4 Anthrome area differences\n\n",
"Comparison of 2017 Anthrome areas showed substantial differences in the ",
"total area assigned to individual classes. ",
"The largest positive differences occurred for ",
" ",
positive$name[1],
" (+",
format(round(positive$difference_km2[1]),big.mark=","),
" km2), ",
positive$name[2],
" (+",
format(round(positive$difference_km2[2]),big.mark=","),
" km2), and ",
positive$name[3],
" (+",
format(round(positive$difference_km2[3]),big.mark=","),
" km2). ",
"The largest negative differences occurred for ",
negative$name[1],
" (",
format(round(negative$difference_km2[1]),big.mark=","),
" km2), ",
negative$name[2],
" (",
format(round(negative$difference_km2[2]),big.mark=","),
" km2), and ",
negative$name[3],
" (",
format(round(negative$difference_km2[3]),big.mark=","),
" km2). ",
"These results show that the overall classification difference reflects ",
"redistribution among multiple Anthrome categories."
)

# -----------------------------------------
# COMBINE
# -----------------------------------------

results <- c(
"RESULTS",
"=======",
"",
section1,
"",
section2,
"",
section3,
"",
section4,
"",
"FIGURE REFERENCES",
"-----------------",
"Figure 1: Global historical classification difference.",
"Figure 2: Regional classification difference through time.",
"Figure 3: Major 2017 Anthrome transitions.",
"Figure 4: 2017 Anthrome area differences.",
"",
"TABLE REFERENCES",
"----------------",
"Table 1: Global historical summary.",
"Table 2: 2017 global comparison.",
"Table 3: 2017 regional results.",
"Table 4: Top 10 transitions.",
"Table 5: 2017 area differences."
)

writeLines(
  results,
  file.path(root,"RESULTS_SECTION_DRAFT.txt")
)

cat("\n========================================\n")
cat("RESULTS SECTION DRAFT CREATED\n")
cat("========================================\n")
cat("File:",file.path(root,"RESULTS_SECTION_DRAFT.txt"),"\n")
cat("\nSections created: 4\n")
cat("Figures referenced: 4\n")
cat("Tables referenced: 5\n")
