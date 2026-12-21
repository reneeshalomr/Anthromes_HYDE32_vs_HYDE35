# Publication Package and Reproducibility Map

## Scope
This package documents the final review outputs for the HYDE 3.2 vs HYDE 3.5 Anthrome sensitivity analysis.

## Main figure map

| Figure | Purpose | Primary output |
|---|---|---|
| 1 | Global classification difference through time | `FIGURES/FIGURE_1_GLOBAL_HISTORICAL_SENSITIVITY.png` |
| 2 | 2017 regional differences | `FIGURES/FIGURE_2_REGIONAL_2017_DIFFERENCE.png` |
| 3 | Top 10 2017 area-weighted pathways | `FIGURES/FIGURE_3_TOP_2017_AREA_PATHWAYS.png` |
| 4 | 2017 area-weighted Sankey | `FIGURES/FIGURE_4_2017_AREA_WEIGHTED_SANKEY.png` |
| 5 | Reassignment complexity through time | `FIGURES/FIGURE_5_REASSIGNMENT_COMPLEXITY.png` |
| 6 | 2017 class-level area differences | `FIGURES/FIGURE_6_CLASS_AREA_DIFFERENCES.png` |
| 7 | Population residing in differing cells | `FIGURES/FIGURE_7_POPULATION_IN_DIFFERING_CELLS.png` |
| 8 | Population-weighted reassignment concentration | `FIGURES/FIGURE_8_POPULATION_REASSIGNMENT_CONCENTRATION.png` |

## Historical area-weighted Sankeys
The complete 75-slice Sankey stack is under `SUPPLEMENTARY/HISTORICAL_SANKEYS_AREA/`.

Representative slices selected for interpretation:
- 8000 BC — early-Holocene reference
- 1000 AD — early significant historical difference
- 1890 AD — peak global classification difference
- 2017 AD — modern endpoint

The representative selection and quantitative QC are in `RESULTS/REPRESENTATIVE_SANKEY_SELECTION.csv`.

For these four slices, displayed area shares are 79.15%, 77.03%, 75.66%, and 75.91%, respectively; the remainder is grouped as Other.

## Population-weighted Sankeys
Canonical population-weighted Sankeys for the same four representative periods are included under `SUPPLEMENTARY/POPULATION_ANALYSIS/` with underlying transition CSV files.

The displayed population shares are:
- 8000 BC: 84.94%
- 1000 AD: 76.47%
- 1890 AD: 76.07%
- 2017 AD: 75.41%

## Core quantitative results
- Maximum global classification difference: 15.9% in 1890 AD.
- 2017 classification difference: 11.2%.
- 2017 differing DGG cells: approximately 160,000.
- 2017 differing area: approximately 14.7 million km².
- 2017 distinct reassignment pathways: 176.
- 2017 population residing in differing cells: approximately 806.8 million (10.9% of modeled global population).

## Scientific interpretation safeguard
Reassignment pathways are version-to-version classification differences at a common time slice. They should not be interpreted as observed historical land-use transitions. Population-weighted results measure the demographic context of classification sensitivity, not the number of people who experienced a documented transition.

## Figure package validation

The eight cross-year canonical filenames are present in the root `figures/`
directory. The historical agreement chart is generated from the included
75-row CSV and its line includes all time slices; the reproduction command and
source are documented in `2021_FIGURE_REPRODUCTION/README.md`.

The 2017 spatial figure was repaired from the original global map asset
recovered in the adjacent `Anthromes_Research/Anthromes_2025` workspace. Its
associated GeoPackage contains 160,183 changed DGG cells and matches the
project's 2017 comparison CSV exactly on cell IDs and old/new class codes.
The canonical map shows the original geographic distribution of changed
cells; its source image is retained under
`2021_FIGURE_REPRODUCTION/2017_HYDE32_VS_HYDE35/assets/` and can be recomposed
with `python scripts/compose_2017_spatial_comparison.py`. The verified
GeoPackage remains outside this repository.

The 2021 canonical figures are verified original PNG copies, not fresh
rerenders. The 2021 analytical implementation and inputs are absent, and the
required R packages are unavailable in this environment, so no fresh
reproduction is claimed. The 2025 PNGs are existing outputs of the included
Nick-style R workflow; that workflow was not rerun here.
