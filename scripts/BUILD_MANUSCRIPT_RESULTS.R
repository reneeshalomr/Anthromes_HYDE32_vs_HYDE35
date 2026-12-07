library(readr)
library(dplyr)

root <- "FINAL_FOR_ERLE/PAPER_PACKAGE"

dir.create(file.path(root,"RESULTS_TABLES"),recursive=TRUE,showWarnings=FALSE)

global <- read_csv(
  "test_results/full_historical_comparison/ALL_75_global_comparison.csv",
  show_col_types=FALSE
)

global2017 <- read_csv(
  "test_results/2017_comparison/2017_overall_agreement.csv",
  show_col_types=FALSE
)

regional <- read_csv(
  "test_results/2017_comparison/2017_regional_analysis.csv",
  show_col_types=FALSE
)

transitions <- read_csv(
  "test_results/2017_comparison/2017_top_transitions.csv",
  show_col_types=FALSE
)

areas <- read_csv(
  "test_results/2017_comparison/2017_area_comparison.csv",
  show_col_types=FALSE
)

update2025 <- read_csv(
  "test_results/anthromes_2017_to_2025_comparison.csv",
  show_col_types=FALSE
)

# -----------------------------------------
# GLOBAL HISTORICAL RESULTS
# -----------------------------------------

historical_summary <- data.frame(
  time_slices=nrow(global),
  earliest_year=as.character(global$year[1]),
  earliest_difference=global$difference_percent[1],
  maximum_difference=max(global$difference_percent,na.rm=TRUE),
  maximum_difference_year=as.character(global$year[which.max(global$difference_percent)]),
  minimum_difference=min(global$difference_percent,na.rm=TRUE),
  minimum_difference_year=as.character(global$year[which.min(global$difference_percent)]),
  difference_2017=global$difference_percent[global$year=="2017"][1]
)

write_csv(
  historical_summary,
  file.path(root,"RESULTS_TABLES","TABLE_1_GLOBAL_HISTORICAL_SUMMARY.csv")
)

# -----------------------------------------
# 2017 GLOBAL RESULTS
# -----------------------------------------

write_csv(
  global2017,
  file.path(root,"RESULTS_TABLES","TABLE_2_2017_GLOBAL_COMPARISON.csv")
)

# -----------------------------------------
# REGIONAL RESULTS
# -----------------------------------------

regional_sorted <- regional %>%
  arrange(desc(difference_percent))

write_csv(
  regional_sorted,
  file.path(root,"RESULTS_TABLES","TABLE_3_2017_REGIONAL_RESULTS.csv")
)

# -----------------------------------------
# TOP TRANSITIONS
# -----------------------------------------

transition_total <- sum(transitions$cells)

top10 <- transitions %>%
  arrange(desc(cells)) %>%
  slice_head(n=10) %>%
  mutate(
    percent_changed=cells/transition_total*100,
    cumulative_percent=cumsum(percent_changed)
  )

write_csv(
  top10,
  file.path(root,"RESULTS_TABLES","TABLE_4_TOP_10_TRANSITIONS.csv")
)

# -----------------------------------------
# AREA DIFFERENCES
# -----------------------------------------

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

area_wide <- areas %>%
  mutate(
    anthrome=as.character(anthrome),
    name=unname(names_map[anthrome])
  ) %>%
  select(anthrome,name,dataset,area_km2) %>%
  tidyr::pivot_wider(
    names_from=dataset,
    values_from=area_km2
  ) %>%
  mutate(
    difference_km2=`HYDE 3.5`-`HYDE 3.2`
  ) %>%
  arrange(desc(abs(difference_km2)))

write_csv(
  area_wide,
  file.path(root,"RESULTS_TABLES","TABLE_5_2017_AREA_DIFFERENCES.csv")
)

# -----------------------------------------
# PAPER RESULTS TEXT
# -----------------------------------------

max_i <- which.max(global$difference_percent)
min_i <- which.min(global$difference_percent)

top_positive <- area_wide %>%
  arrange(desc(difference_km2)) %>%
  slice_head(n=5)

top_negative <- area_wide %>%
  arrange(difference_km2) %>%
  slice_head(n=5)

region_names <- c(
  `1`="Africa",
  `2`="Asia",
  `3`="Eurasia",
  `4`="Europe",
  `5`="Latin America",
  `6`="Near East",
  `7`="North America",
  `8`="Oceania"
)

region_top <- regional %>%
  mutate(region_name = unname(region_names[as.character(region)])) %>%
  arrange(desc(difference_percent)) %>%
  slice_head(n=3)

paper_text <- c(

"ANTHROMES 2025 - AUTOMATED RESULTS SUMMARY",
"===========================================",
"",
"GLOBAL HISTORICAL COMPARISON",
"-------------------------------------------",
paste0(
  "Across 75 historical time slices, the difference between HYDE 3.2 and HYDE 3.5 "
  ,"Anthrome classifications reached a maximum of ",
  round(global$difference_percent[max_i],2),
  "% in ",
  global$year[max_i],
  "."
),
paste0(
  "The minimum observed difference was ",
  round(global$difference_percent[min_i],2),
  "% in ",
  global$year[min_i],
  "."
),
paste0(
  "In 2017, ",
  format(global2017$different_cells[1],big.mark=","),
  " of ",
  format(global2017$total_cells[1],big.mark=","),
  " DGG cells differed, corresponding to ",
  round(global2017$difference_percent[1],2),
  "% difference and ",
  round(global2017$agreement_percent[1],2),
  "% agreement."
),
"",
"REGIONAL PATTERNS",
"-------------------------------------------",
paste0(
  "In 2017, the highest regional differences were observed in ",
  region_top$region_name[1],
  " (",
  round(region_top$difference_percent[1],2),
  "%), ",
  region_top$region_name[2],
  " (",
  round(region_top$difference_percent[2],2),
  "%), and ",
  region_top$region_name[3],
  " (",
  round(region_top$difference_percent[3],2),
  "%)."
),
"",
"TRANSITIONS",
"-------------------------------------------",
paste0(
  "The 2017 HYDE 3.2 versus HYDE 3.5 comparison contained ",
  nrow(transitions),
  " distinct transition types involving ",
  format(transition_total,big.mark=","),
  " changed cells."
),
paste0(
  "The ten most frequent transitions accounted for ",
  round(sum(top10$percent_changed),2),
  "% of all changed cells."
),
"",
"AREA DIFFERENCES",
"-------------------------------------------",
paste0(
  "The largest positive area difference was for ",
  top_positive$name[1],
  " (",
  format(round(top_positive$difference_km2[1]),big.mark=","),
  " km2)."
),
paste0(
  "The largest negative area difference was for ",
  top_negative$name[1],
  " (",
  format(round(top_negative$difference_km2[1]),big.mark=","),
  " km2)."
),
"",
"SEPARATE 2017 TO 2025 ANALYSIS",
"-------------------------------------------",
paste0(
  "The separate 2017 to 2025 Anthrome comparison identified ",
  format(sum(update2025$changed),big.mark=","),
  " changed cells, corresponding to ",
  round(sum(update2025$changed)/nrow(update2025)*100,2),
  "%."
),
"",
"NOTE:",
"The 2017 to 2025 comparison is distinct from the HYDE 3.2 versus HYDE 3.5 comparison."
)

writeLines(
  paper_text,
  file.path(root,"PAPER_RESULTS_SUMMARY.txt")
)

# -----------------------------------------
# FIGURE MANIFEST
# -----------------------------------------

figures <- data.frame(
  figure=c(
    "Figure 1",
    "Figure 2",
    "Figure 3",
    "Figure 4"
  ),
  filename=c(
    "FIGURE_1_GLOBAL_HISTORICAL_DIFFERENCE",
    "FIGURE_2_REGIONAL_HISTORICAL_DIFFERENCE",
    "FIGURE_3_2017_HYDE32_HYDE35_TRANSITIONS",
    "FIGURE_4_2017_AREA_DIFFERENCES"
  ),
  question=c(
    "When does classification difference vary through history?",
    "Where does classification difference vary most strongly?",
    "What Anthrome transitions drive the 2017 difference?",
    "Which Anthrome classes differ most in area?"
  ),
  source=c(
    "ALL_75_global_comparison.csv",
    "ALL_75_NAMED_REGIONAL_COMPARISON.csv",
    "2017_top_transitions.csv",
    "2017_area_comparison.csv"
  ),
  stringsAsFactors=FALSE
)

write_csv(
  figures,
  file.path(root,"FIGURE_MANIFEST.csv")
)

cat("\n========================================\n")
cat("MANUSCRIPT RESULTS PACKAGE COMPLETE\n")
cat("========================================\n")
cat("Tables created: 5\n")
cat("Figures documented: 4\n")
cat("Results summary: PAPER_RESULTS_SUMMARY.txt\n")
cat("Figure manifest: FIGURE_MANIFEST.csv\n")
cat("Package:",root,"\n")
