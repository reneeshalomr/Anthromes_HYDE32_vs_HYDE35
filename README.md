# HYDE 3.2 vs HYDE 3.5: Historical Anthrome Classification

## START HERE - REPRODUCIBILITY AUDIT

This repository contains the analysis and publication-result layer for:

**Sensitivity of Historical Anthrome Classifications to HYDE 3.2 and HYDE 3.5**

The study compares Anthrome classifications generated from HYDE 3.2 and HYDE 3.5 across:

- 75 historical time slices from 10,000 BC through 2017 AD
- 1,429,024 Anthromes 12K Dynamic Global Grid (DGG) cells
- 20 Anthrome classes

### Recommended audit order

For a collaborator reviewing the repository, use this order:

1. `scripts/41_FINAL_QC_AUDIT.R`
2. `scripts/45_FINAL_CANONICAL_QC.R`
3. `scripts/RUN_PUBLICATION_WORKFLOW.R`
4. `results/QC_PUBLICATION_CORE_PRECHECK.csv`
5. Historical comparison tables in `results/`
6. Historical transition and Sankey data in `results/` and `Sankeys/`
7. Population-weighted analyses in `SUPPLEMENTARY/POPULATION_ANALYSIS/`
8. Publication figures in `figures/`
9. Documentation in `docs/`

The repository is designed so that the publication result layer can be audited independently of the large raw HYDE input datasets.

---

## Overview

This repository contains a sensitivity analysis of historical Anthrome classifications produced using HYDE 3.2 versus HYDE 3.5.

The analysis asks:

> How much do historical Anthrome classifications change when the underlying HYDE reconstruction is updated?

This is a **sensitivity analysis, not an accuracy test**. The results do not establish that either HYDE version is more accurate.

The comparison covers 75 historical time slices from 10,000 BC through 2017 AD across 1,429,024 cells of the Anthromes 12K Dynamic Global Grid.

---

## Main results

### Global differences

- Maximum global classification difference: **15.91%** in 1890 AD
- 2017 classification difference: **11.21%**
- 2017 differing cells: **160,183**
- 2017 differing area: approximately **14.75 million km2**
- 2017 distinct Anthrome reassignment pathways: **176**

### Regional differences in 2017

- Asia: **17.56%**
- Europe: **16.11%**
- Near East: **12.05%**
- North America: **3.65%**

### Major 2017 area-weighted reassignment pathways

- Inhabited drylands -> Remote rangelands: approximately **1.14 million km2**
- Remote rangelands -> Inhabited drylands: approximately **0.86 million km2**
- Inhabited drylands -> Populated rangelands: approximately **0.82 million km2**

The 2017 area-weighted Sankey displays 29 major pathways representing approximately **75.9%** of changed area, with the remaining **24.1%** grouped as Other.

### Population-weighted differences

In 2017, approximately **806.8 million people**, or **10.89% of the global population represented in the analysis**, resided in cells whose Anthrome classifications differed between HYDE 3.2 and HYDE 3.5.

The population-weighted analysis measures population residing in differently classified cells. It does **not** mean that those people experienced an actual land-use transition.

---

## Interpretation safeguard

Anthrome reassignment pathways in this study describe differences between two classifications of the **same historical time slice**.

They should **not** be interpreted as observed historical land-use transitions.

For example:

> HYDE 3.2 -> HYDE 3.5

is a classification comparison, not:

> historical landscape A -> historical landscape B.

Similarly, population-weighted results identify population residing in cells with differing classifications. They do not identify people who experienced an actual transition.

---

## Scientific purpose

Anthromes translate information about human populations and land use into spatial classifications of human-shaped landscapes.

HYDE is an underlying historical reconstruction used by Anthromes and by other studies of historical land use and human influence.

Updating HYDE can therefore affect:

**HYDE reconstruction -> Anthrome classification -> geographic pattern -> area estimates -> population exposure -> downstream interpretation**

This study quantifies that chain of sensitivity.

The broader significance is therefore not simply that the HYDE datasets differ. The important question is how those differences propagate into a widely used classification of human-shaped terrestrial environments.

---

## Previous Anthrome research

Previous Anthrome research has evaluated differences associated with earlier updates to underlying input datasets, including changes between earlier HYDE versions.

This project extends that sensitivity-analysis approach specifically to the **HYDE 3.2 -> HYDE 3.5** update and systematically quantifies its consequences across the full historical Anthromes 12K DGG record.

The analysis also extends the comparison beyond a single global difference statistic by examining:

- geographic structure
- historical reassignment pathways
- area differences among Anthrome classes
- population-weighted differences
- representative Sankey diagrams

---

## Repository contents

### `figures/`

Canonical cross-year figure set:

- `2021_Global_Anthrome_Summary.png`
- `2021_Regional_Anthrome_Summary.png`
- `2021_Biome_Anthrome_Summary.png`
- `2025_Global_Anthrome_Summary.png`
- `2025_Regional_Anthrome_Summary.png`
- `2025_Biome_Anthrome_Summary.png`
- `2017_HYDE32_vs_HYDE35_Spatial_Comparison.png`
- `Historical_HYDE32_vs_HYDE35_Agreement.png`

The 2021 files are exact copies of the verified original compendium figures
listed in `2021_FIGURE_REPRODUCTION/2021_REPRODUCTION_FIGURES/README.md`.
The 2025 figures are generated by
`2021_FIGURE_REPRODUCTION/2025_NICK_EXACT_REPRODUCTION/MAKE_NICK_EXACT_2025.R`
from the included HYDE 3.5 summary and population-curve CSV files. The two
comparison figures are sourced from their corresponding reproducible analysis
folders under `2021_FIGURE_REPRODUCTION/`.

The root also retains the eight numbered sensitivity-analysis figures used by
the main HYDE 3.2 versus HYDE 3.5 analysis. These are distinct manuscript
results, not duplicate copies of the canonical cross-year figures.

The historical agreement figure compares HYDE 3.2 and HYDE 3.5 classification
outputs at the same available time slices. It does not show observed historical
land-use transitions.

Reproduction and provenance details are in `docs/PUBLICATION_PACKAGE.md` and
`2021_FIGURE_REPRODUCTION/README.md`.

Other publication figures include:

- global historical classification differences
- regional historical differences
- historical Sankey diagrams
- 2017 Anthrome area differences
- historical area comparisons

### `Sankeys/`

Representative area-weighted historical Sankeys for:

- 8000 BC
- 1000 AD
- 1890 AD
- 2017 AD

Additional historical Sankey data are also included.

### `results/`

Core publication result tables, historical comparison data, reassignment results, and quality-control outputs.

### `scripts/`

R scripts used for analysis, publication figures, Sankeys, population-weighted analysis, and quality control.

### `SUPPLEMENTARY/`

Supplementary population-weighted analyses and associated Sankey data.

### `docs/`

Documentation describing the publication package, reproducibility workflow, quality-control procedures, figure/result mapping, and dependencies.

---

## Core publication result files

Important result files include:

- `ALL_75_global_comparison.csv`
- `ALL_75_regional_comparison.csv`
- `ALL_75_HISTORICAL_TRANSITIONS_AREA.csv`
- `TABLE_1_KEY_TIME_SLICES.csv`
- `TABLE_2_2017_GLOBAL_COMPARISON.csv`
- `TABLE_3_2017_REGIONAL_RESULTS.csv`
- `TABLE_4_TOP_10_TRANSITIONS.csv`
- `TABLE_5_2017_AREA_DIFFERENCES.csv`

These files support the principal quantitative results reported in the manuscript.

---

## Quality control

The final publication QC checks include:

- 75 historical time slices
- 1,429,024 DGG cells
- consistent historical mappings
- 2017 classification difference of approximately 11.21%
- 2017 changed-cell count of 160,183
- 2017 changed area of approximately 14.75 million km2
- 176 distinct 2017 reassignment pathways
- population-weighted results with no missing Sankey mappings
- class-area changes summing to approximately zero
- publication Figures 1-8 present

The canonical publication QC should be run from the repository-relative scripts rather than from machine-specific working-directory paths.

---

## Reproducibility scope

This repository contains the analysis code and derived publication-result layer.

The large raw HYDE datasets and other source datasets are **not included** because of their size and licensing/distribution considerations.

A completely independent reconstruction from raw inputs therefore requires obtaining the authoritative source datasets and configuring their local paths.

The publication-result layer is intended to allow collaborators to audit the reported results without requiring the entire raw-data archive.

---

## 2025 HYDE 3.5 analysis

A separate analysis compares HYDE 3.5-based Anthrome classifications for **2017 AD versus 2025 AD**.

This analysis is separate from the main historical HYDE 3.2 versus HYDE 3.5 manuscript analysis.

The independently checked 2017 -> 2025 CSV workflow currently reports:

- 1,429,024 cells in both years
- identical DGG ID sets
- 51,396 changed cells
- 3.5966% classification difference
- 147 transition types
- approximately 4.75 million km2 of changed area

The official 2025 Anthromes raster was also investigated separately.

An initial comparison using the aggregate-input -> DGG -> classify workflow produced **78.25% agreement** with the official 2025 product.

Further diagnostic work showed that this was a **methodological comparison issue**, not evidence that the official raster differed by 21.75%.

Direct classification at the native 5-minute resolution produced approximately:

- **99.59% agreement** with the official 5-minute 2025 Anthromes raster
- **99.52% agreement** after aggregating both classifications to the DGG using the same modal-class procedure

The remaining small discrepancy is being treated separately from the main historical HYDE 3.2 versus HYDE 3.5 analysis.

The 2025 comparison should therefore not be used as evidence for the main paper's historical sensitivity results.

---

## Data sources

The analysis uses or references the following principal datasets:

### Anthromes 12K DGG

Ellis & Gauthier (2023).

DOI:

`10.7910/DVN/SZFCPX`

### Anthromes 12K analysis code / research compendium

Gauthier (2021).

DOI:

`10.7910/DVN/6FWPZ9`

### Anthromes 12K full dataset

Ellis et al. (2020).

DOI:

`10.7910/DVN/G0QDNQ`

### HYDE 3.2

Klein Goldewijk et al. (2017).

DOI:

`10.17026/DANS-25G-GEZ3`

### HYDE 3.5

Klein Goldewijk et al. (2025).

DOI:

`10.24416/UU01-F45D44`

---

## Important methodological distinction

The main manuscript compares:

**HYDE 3.2 classification vs HYDE 3.5 classification**

at the same historical time slices.

It does not compare:

**2017 landscape vs 2025 landscape**

and it does not interpret the classification differences as observed historical transitions.

The 2017 -> 2025 analysis is maintained as a separate validation and extension exercise.

---

## Scientific interpretation

The results indicate that the effects of a HYDE update are:

1. **time-dependent**
2. **geographically structured**
3. **distributed across many Anthrome reassignment pathways**
4. **different when evaluated by area versus population**

This suggests that users of historical Anthromes should document the underlying HYDE version when comparing results across studies.

The sensitivity identified here is relevant to downstream applications involving:

- biodiversity
- conservation
- ecological interpretation
- human-environment history
- land-use analysis
- population-environment relationships
- comparative historical analyses

The study does not claim that HYDE 3.5 is universally better or worse than HYDE 3.2.

---

## Recommended use of the repository

For a reviewer or collaborator:

1. Read this README.
2. Run the final QC scripts.
3. Inspect the publication result tables.
4. Inspect the representative Sankeys.
5. Compare the numerical results with the manuscript.
6. Review the figure/result manifest.
7. Review the documentation in `docs/`.

For a full reconstruction from raw HYDE data, obtain the source datasets separately and configure the input paths described in the analysis scripts and documentation.

---

## Citation

When using the analysis or results, please cite the associated manuscript and the underlying Anthromes and HYDE datasets.

---

## AI disclosure

The manuscript development process used generative AI assistance for drafting, organization, editing, interpretation prompts, and reproducibility documentation.

The numerical results, figures, analyses, and scientific claims were generated from researcher-provided data and instructions and were subjected to independent computational checks.

AI-generated text should not be treated as an independent source of numerical evidence.


---

## Contact

Repository:

`https://github.com/reneeshalomr/Anthromes_HYDE32_vs_HYDE35`
