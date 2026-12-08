# \# HYDE 3.2 vs HYDE 3.5: Historical Anthrome Classification

# 

# \## Overview

# 

# This repository contains the analysis comparing Anthrome classifications generated using HYDE 3.2 and HYDE 3.5.

# 

# The comparison covers \*\*75 historical time slices from 10,000 BC through 2017 AD\*\* across \*\*1,429,024 cells\*\* of the Anthromes 12K Dynamic Global Grid (DGG).

# 

# The goal is to quantify how updating the underlying HYDE reconstruction from version 3.2 to 3.5 affects historical Anthrome classification.

# 

# \## Research Questions

# 

# 1\. How much do Anthrome classifications differ between HYDE 3.2 and HYDE 3.5?

# 2\. How does the difference vary through historical time?

# 3\. Which regions show the largest differences?

# 4\. Which Anthrome-to-Anthrome transitions account for the differences?

# 5\. How does the HYDE update affect estimated Anthrome area?

# 

# \## Analysis

# 

# For each historical time slice, HYDE 3.2 and HYDE 3.5 Anthrome classifications were compared cell-by-cell on the common DGG.

# 

# A cell was considered different when its Anthrome classification differed between the two HYDE versions.

# 

# The analysis includes:

# 

# \- Global classification agreement and difference

# \- Regional differences

# \- Anthrome-class comparisons

# \- Anthrome transition analysis

# \- Area-weighted comparisons

# \- Historical Sankey diagrams

# \- Final quality-control checks

# 

# \## Main Results

# 

# Across the 75 historical time slices, classification differences varied substantially through time.

# 

# \- Maximum difference: \*\*15.91%\*\* in 1890 AD

# \- Minimum difference: \*\*0.56%\*\* in 8000 BC

# \- 2017 difference: \*\*11.21%\*\*

# \- 2017 agreement: \*\*88.79%\*\*

# \- 2017 changed cells: \*\*160,183 of 1,429,024\*\*

# \- 2017 distinct Anthrome transition types: \*\*176\*\*

# 

# The differences are not spatially uniform and are concentrated in particular Anthrome transition pathways and geographic regions.

# 

# \## Repository Structure

# 

# ```text

# .

# ├── figures/

# │   ├── FIGURE\_1\_GLOBAL\_HISTORICAL\_DIFFERENCE

# │   ├── FIGURE\_2\_REGIONAL\_HISTORICAL\_DIFFERENCE

# │   ├── FIGURE\_3\_2017\_HYDE32\_HYDE35\_TRANSITIONS

# │   ├── FIGURE\_4\_2017\_AREA\_DIFFERENCES

# │   └── Sankeys/

# │       ├── SANKEY\_10000BC

# │       ├── SANKEY\_1000AD

# │       ├── SANKEY\_1890AD

# │       └── SANKEY\_2017AD

# │

# ├── results/

# │   ├── ALL\_75\_global\_comparison.csv

# │   ├── ALL\_75\_class\_comparison.csv

# │   ├── ALL\_75\_regional\_comparison.csv

# │   ├── ALL\_75\_transitions.csv

# │   ├── ALL\_75\_top\_transitions.csv

# │   ├── ALL\_75\_largest\_difference\_years.csv

# │   ├── ALL\_75\_HISTORICAL\_SANKEY\_SUMMARY.csv

# │   ├── ALL\_75\_HISTORICAL\_TRANSITIONS\_AREA.csv

# │   └── supporting summary tables

# │

# ├── scripts/

# │   └── analysis and figure-generation scripts

# │

# └── README.md

