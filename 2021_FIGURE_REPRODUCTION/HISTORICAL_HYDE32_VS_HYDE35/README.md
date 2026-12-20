# Historical HYDE 3.2 vs HYDE 3.5 Anthrome Analysis

This folder contains the complete historical comparison and HYDE 3.5 Anthrome area time-course analysis.

## Historical coverage

- 75 historical time slices
- 20 Anthrome classes
- HYDE 3.2 historical baseline compared with HYDE 3.5 classifications
- All available historical baseline time slices were successfully matched
- No historical time slices were missing

## Global agreement

`data/global_old_new_agreement_ALL_AVAILABLE.csv`

Contains the global cell-by-cell agreement between the original HYDE 3.2 Anthrome classifications and the corresponding HYDE 3.5 classifications for all 75 historical time slices.

Figures:

- `figures/global_old_new_agreement_ALL_AVAILABLE.png`
- `figures/global_old_new_difference_ALL_AVAILABLE.png`

## HYDE 3.5 historical Anthrome area time courses

The area time-course analysis uses the 75 HYDE 3.5 historical classification files and the Ellis et al. Anthrome classification system.

Data:

- `data/HYDE35_HISTORICAL_ANTHROME_AREA_TIMECOURSES_LONG.csv`
- `data/HYDE35_HISTORICAL_ANTHROME_AREA_TIMECOURSES_WIDE.csv`

Figures:

- `figures/HYDE35_ALL_ANTHROMES_HISTORICAL_AREA.png`
- `figures/HYDE35_HUMAN_DOMINATED_ANTHROMES_HISTORICAL_AREA.png`
- `figures/HYDE35_MAJOR_ANTHROME_GROUPS_HISTORICAL_AREA.png`

The analysis produced:

- 1,416 total area records
- 17 human-dominated Anthrome classes
- 20 total Anthrome classes

## Reproducibility scripts

- `scripts/31_final_agreement_available.R` — calculates global historical agreement between the original HYDE 3.2 baseline and HYDE 3.5 classifications.
- `scripts/38_historical_anthrome_area_timecourses.R` — calculates historical HYDE 3.5 Anthrome area time courses and produces the three historical area figures.

## Color standard

Anthrome figures use the standard Ellis et al. Anthrome color palette.

## Relationship to other analyses

This folder is separate from:

- `NICK_2021_REPRODUCTION` — reproduction of the original 2021 figures.
- `2025_NICK_STYLE_REPRODUCTION` — updated HYDE 3.5 figures following the 2021 Nick Gauthier visual structure.
- `2017_HYDE32_VS_HYDE35` — detailed 2017 HYDE 3.2 vs HYDE 3.5 comparison.

Together these folders provide the 2021 reproduction, updated 2025 figures, focused 2017 comparison, and full historical comparison/time-course analyses.
