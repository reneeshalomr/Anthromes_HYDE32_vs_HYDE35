# Anthromes 2025 - Figure Reproduction and HYDE 3.5 Updates

This folder contains reproductions of the 2021 Anthromes figures and updated figures generated using the HYDE 3.5-based Anthromes dataset.

## 1. Reproduced 2021 Figures

The `../REPRODUCED_2021/` folder contains reproductions of the original 2021 Anthromes figures:

- `Figure_1_Global.png` - Global Anthrome history
- `Figure_2_Regional.png` - Regional Anthrome histories
- `Figure_3_Biome.png` - Anthrome histories by biome
- `Figure_4_Legacies.png` - Anthrome legacies analysis

These figures were reproduced from the original Anthromes 2021 workflow.

## 2. Updated HYDE 3.5 Figures

The `figures/` folder contains figures regenerated using the updated HYDE 3.5 dataset.

### Figure 1 - Global

`Figure_1_Global_UPDATED_2025_FINAL.png`

Global Anthrome area through time using the updated HYDE 3.5 dataset, with the population trajectory included.

Script:

`make_final_figure1.R`

### Figure 2 - Regional

`Figure_2_Regional_UPDATED_2025_FINAL.png`

Regional Anthrome area through time for:

- Eurasia
- Latin America and Caribbean
- Near East
- Africa
- Asia
- Europe
- North America
- Oceania

The regional coding follows the original Anthromes region key.

Script:

`make_final_figure2_clean.R`

### Figure 3 - Biome

`Figure_3_Biome_UPDATED_2025_FINAL.png`

Anthrome area through time within the available biome classifications using the HYDE 3.5 dataset.

Script:

`make_final_figure3.R`

## 3. Data

The `data/` folder contains:

- `HYDE35_HISTORICAL_ANTHROME_AREA_TIMECOURSES_LONG.csv`
- `HYDE35_HISTORICAL_ANTHROME_AREA_TIMECOURSES_WIDE.csv`
- `HYDE35_POPULATION_CURVE.csv`

The historical Anthrome datasets contain Anthrome area time series derived from the updated HYDE 3.5 workflow.

## 4. Figure 4 - Anthrome Legacies

The original 2021 Figure 4 was reproduced in `../REPRODUCED_2021/Figure_4_Legacies.png`.

A new HYDE 3.5 version of the legacy analysis is not included in this folder because the biodiversity/KBA response datasets required by the original 2021 legacy analysis are not part of the current HYDE 3.5 update dataset.

The original analysis relates historical Anthrome classifications to biodiversity and conservation response variables using GLM/AIC analyses. Therefore, a new 2025 legacy figure should only be generated once the corresponding updated biodiversity/KBA datasets are available.

## 5. Reproducibility

The R scripts in this folder generate the updated figures from the corresponding HYDE 3.5 summary data.

All final figures are stored as PNG files in:

`figures/`

The original 2021 reproductions are stored separately in:

`../REPRODUCED_2021/`

This separation keeps the original reproductions distinct from the updated HYDE 3.5 analyses.
