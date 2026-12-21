# Supplementary Figure S4 — hydro-climatic phase-space diagram

Regenerated from the old Figure 8 code in `202610_OldData.zip →
01-analysis/Step04_Climate_Interactions.rmd` (section "Disagreement panel")
using the current seed-42 monthly water-area series.

## Files

- `FigureS4_phase_space.R` — data preparation and plotting (ggplot2; Roboto;
  writes editable SVG with real `<text>` nodes, PDF and 300 dpi PNG).
- `figS4_data/phase_space_points.csv` — one row per month with precipitation,
  temperature, classifier water areas, pairwise differences from RF and the
  pair with the largest absolute difference.
- `FigureS4_phase_space.svg`, `.pdf`, `.png` — outputs.

## Data and definitions

- Inputs are in `202609_Code_Rectified/GEE_rectified/`:
  `GEE_climate_monthly.csv` and
  `RECTIFIED_WA_{CART,MD,NB,RF}_seed42.csv`.
- `precipitation_log = log1p(precipitation_mm_mon)`.
- For each of the 135 months, the figure plots the largest absolute difference
  among RF–CART, RF–MD and RF–NB; point size is the absolute difference (ha)
  and point colour identifies the pair.
- Background shading and contour lines show the bivariate density of the 135
  monthly precipitation–temperature observations.
- Colour scheme: RF–CART deep steel blue (`#1F4E79`), RF–MD burnt orange
  (`#D97706`), RF–NB muted purple (`#7D4E8C`); cool blue-grey density shading
  with visible contour lines; points have a very fine dark outline and
  square-root-scaled sizes to show the range of disagreement magnitudes.

## Rerun

From any working directory:

```bash
Rscript 02-outputs/figures/FigureS4_phase_space/FigureS4_phase_space.R
```

The manuscript copy is
`03-writeup/202612_Revision/figures/figS4_phase_space.pdf`.
