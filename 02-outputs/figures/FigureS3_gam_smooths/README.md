# Supplementary Figure S3 — GAM smooth functions (coverage-scaled series)

Regenerated from the old Figure 7 layout (4 classifier rows × 3 smooth columns:
precipitation, temperature, time) using the current seed-42 monthly series.

## Files

- `FigureS3_gam_smooths.R` — fits the four GAMs and draws the figure (ggplot2 /
  patchwork; Roboto; writes editable SVG with real `<text>` nodes, PDF and
  300 dpi PNG).
- `figS3_data/gam_partial_effects.csv` — plotted partial effects with 95%
  confidence limits for each classifier and smooth term.
- `figS3_data/gam_term_stats.csv` — EDF, reference df, F, p-value, deviance
  explained and number of months for each smooth term.
- `FigureS3_gam_smooths.svg`, `.pdf`, `.png` — outputs.

## Data and model

- Inputs are in `202609_Code_Rectified/GEE_rectified/`:
  `GEE_climate_monthly.csv`, `RECTIFIED_monthly_coverage_seed42.csv` and
  `RECTIFIED_WA_{CART,MD,NB,RF}_seed42.csv`.
- Water area is rescaled to full AOI coverage by dividing by the monthly
  valid-area fraction (coverage correction, Issue 02).
- GAMs: Gaussian errors, REML, thin-plate regression splines, `k = 10` for
  precipitation, temperature and time (time = calendar-month index, 1–144,
  with the nine missing months omitted), matching the Issue 22 / Table 4
  settings.
- Lines are fitted partial effects; dashed lines are 95% confidence intervals
  (±1.96 SE); bottom tick marks show observed monthly values.

## Rerun

From any working directory:

```bash
Rscript 02-outputs/figures/FigureS3_gam_smooths/FigureS3_gam_smooths.R
```

The manuscript copy is
`03-writeup/202612_Revision/figures/figS3_gam_smooths.pdf`.
