# Supplementary Figure S2 — Bland–Altman plots for all six classifier pairs

## Files

- `FigureS2_bland_altman_prepare.py` — data preparation: reads the seed-42
  monthly water-area series and computes the Bland–Altman points and
  statistics (bias, 95% CI of bias, 95% limits of agreement, `%` bias and
  trend statistics).
- `FigureS2_bland_altman.R` — plotting source (R/ggplot2/patchwork; Roboto
  only; writes editable SVG with real `<text>` nodes, PDF and 300 dpi PNG).
- `FigureS2_bland_altman.svg` — editable vector figure.
- `FigureS2_bland_altman.pdf` — vector version for LaTeX.
- `FigureS2_bland_altman.png` — 300 dpi preview.
- `figS2_data/` — plotted data and provenance:
  - `bland_altman_points.csv` — 810 rows (135 months × 6 pairs)
  - `bland_altman_stats.csv` — bias, CI, LoA, `%` bias, correlation and slope
  - `water_area_monthly_seed42.csv` — combined monthly series (144 rows with 9 missing)
  - `figS2_summary.json` — metadata (135 valid months, 2013-04 to 2024-12)
  - `legacy_Step03_Hypothesis_Test.rmd` — old base code from
    `202610_OldData.zip` (Hypothesis 4, Bland–Altman section)

## Base file and changes

The base script is the old `Step03_Hypothesis_Test.rmd` (section
“Hypothesis 4: Classifiers agree on water area estimates: Bland–Altman Plot”)
from `202610_OldData.zip`. The regenerated figure keeps the same design and
size as the original (8 × 6 inches): six panels in two rows of three, the
figure title, points with `alpha = 0.6`, a solid red mean-bias line, a dashed
zero-difference line, shared axis limits and `theme_minimal(base_size = 10)`.
Only the data are updated to the current seed-42 monthly water-area estimates
(135 valid months, 2013-04 to 2024-12) and Roboto is used as the font.

## Key statistics (reported in Supplementary Table S6 and Issue 25)

| Pair | Bias (ha) | 95% CI | LoA (ha) |
|---|---:|---|---|
| CART–MD | 874.2 | 745.4 to 1003.1 | -609.6 to 2358.1 |
| CART–NB | 247.7 | 30.0 to 465.3 | -2258.2 to 2753.6 |
| CART–RF | 803.6 | 735.1 to 872.1 | 14.7 to 1592.5 |
| MD–NB | -626.5 | -775.1 to -478.0 | -2336.9 to 1083.8 |
| MD–RF | -70.6 | -175.8 to 34.6 | -1281.6 to 1140.4 |
| NB–RF | 555.9 | 358.7 to 753.2 | -1715.4 to 2827.3 |

## Rerun

From the project root:

```bash
python 02-outputs/figures/FigureS2_bland_altman/FigureS2_bland_altman_prepare.py
Rscript 02-outputs/figures/FigureS2_bland_altman/FigureS2_bland_altman.R
```

Outputs in `02-outputs/figures/FigureS2_bland_altman/`; manuscript copies are
`03-writeup/202612_Revision/figures/figS2_bland_altman.svg` and `.pdf`.
