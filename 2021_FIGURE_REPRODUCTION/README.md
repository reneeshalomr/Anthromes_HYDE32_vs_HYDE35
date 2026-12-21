# 2021 Anthromes Figure Reproduction

This directory contains the verified 2021 Anthromes reference figures and
the clean 2025 reproduction workflow based on the 2021 Nick Gauthier
plotting structure.

## 2021_REPRODUCTION_FIGURES

Contains the original 2021 Anthromes figure assets from the verified
2021 compendium.

The 13 original PNG assets were copied directly from the source compendium
and verified using SHA-256 hashes. All 13 matched exactly.

## 2025_NICK_EXACT_REPRODUCTION

Contains the final 2025 HYDE 3.5 reproduction of the three corresponding
Nick-style analytical figures:

- Figure 1 — Global Anthrome summary
- Figure 2 — Regional Anthrome summary
- Figure 3 — Biome Anthrome summary

These are the final 2025 reproduction figures.

The workflow, supporting data, legend asset, and final PNG figures are kept
together in this directory.

## Important

The previous 2025_UPDATED_FIGURES workflow was removed because it contained
duplicate figure outputs with incorrect/overlapping layout. It is not part
of the final reproduction package.

## Root-level canonical outputs and current QC

The root `figures/` directory has canonical copies for the three 2021
reference figures, three 2025 outputs, the 2017 comparison, and the 75-slice
historical agreement chart. The historical agreement chart can be regenerated
from its checked-in CSV with `python scripts/plot_historical_version_agreement.py`.

The three 2021 canonical files are byte-for-byte copies of the verified
original PNG assets; they are not newly rerendered from the 2021 analytical
implementation. The repository does not include the original analysis Rmd or
the inputs needed to rerun it.

The 2017 spatial comparison was repaired using the original global change-map
asset recovered from the adjacent `Anthromes_Research/Anthromes_2025`
workspace. Its changed-cell GeoPackage was checked against
`hyde32_vs_hyde35_2017_comparison.csv`: all 160,183 changed DGG IDs and both
class codes match exactly. The included source PNG preserves the original
analysis map generated from the Anthromes 12K DGG geometry; the canonical PNG
composites its transparent background on white and adds a legible legend.
`python scripts/compose_2017_spatial_comparison.py` rebuilds it from the
included source image. The original GeoPackage was verified but is not copied
into this repository.

The three 2021 canonical figures remain byte-for-byte copies of verified
original PNGs. They were not freshly rerendered: the 2021 analytical
implementation and its inputs are not included here, and R dependencies
required by that workflow are unavailable in this environment. No fresh
reproduction is claimed.
