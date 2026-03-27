# MLB MVP Candidate Analysis

A custom weighted scoring system built in R to identify the most valuable players (MVP) from historical MLB data, evaluated across both batters and pitchers.

## Overview

Standard MVP voting relies on subjective judgment. This project builds a **transparent, rules-based scoring model** that ranks players objectively using key performance indicators for both batting and pitching.

Two-way players (those who both bat and pitch) have their scores combined, making this system robust to multi-role contributors.

## Scoring System

### Batters
| Metric | Points |
|--------|--------|
| Home Run (HR) | 5 pts each |
| RBI | 2 pts each |
| OBP > .450 | OBP × 5 |
| OBP .300–.450 | OBP × 3 |
| OBP < .300 | OBP × 1.5 |

**Eligibility:** minimum 100 games played OR 300 at-bats

### Pitchers
| Metric | Points |
|--------|--------|
| Win (W) | 5 pts each |
| Strikeout (SO) | 2 pts each |
| ERA < 2.50 | ERA × 5 |
| ERA 2.50–3.00 | ERA × 3 |
| ERA > 3.00 | ERA × 1.5 |

**Eligibility:** minimum 40 games played

## Output

A ranked bar chart of the top 10 MVP candidates with total points labeled on each bar.

## Files

| File | Description |
|------|-------------|
| `mlb_mvp_analysis.R` | Main analysis script |
| `batters.csv` | Batter statistics dataset |
| `pitchers.csv` | Pitcher statistics dataset |

## Requirements

```r
install.packages("pacman")
library(pacman)
p_load(tidyverse)
```

## How to Run

1. Clone the repository
2. Place `batters.csv` and `pitchers.csv` in the project root
3. Open `mlb_mvp_analysis.R` in RStudio and run

## Skills Demonstrated

- Data wrangling with `dplyr` (`filter`, `mutate`, `group_by`, `summarise`)
- Custom metric engineering (OBP, ERA, tiered scoring)
- Multi-dataset merging with `bind_rows`
- Data visualization with `ggplot2`
