# Supplementary Figure S5 - classifier-induced uncertainty in hydrological metrics

Regenerated from the old Figure 9 dashboard
(`202610_OldData.zip -> 01-analysis/Step05_Dig.Rmd`, section
"C. Trend Vulnerability & Climate Sensitivity Dashboard") using the current
seed-42 monthly water-area and climate series, with the observed-only
`V_trend` definition from Issue 17.

## Panels

- **(a)** Monthly inter-classifier standard deviation, `sigma_DeltaA(t)`,
  across CART, MD, NB and RF; grey shaded area and dark grey line; dotted
  line = mean (662 ha).
- **(b)** Trend vulnerability: grey bars show each classifier's relative
  deviation `|s_c - s_bar| / |s_bar|` from the mean annual Sen slope
  (CART 0.62, MD 0.28, NB 0.46, RF 0.12); dotted line = overall observed
  `V_trend = sigma_s / |s_bar| = 0.481` (mean slope 96.2 ha/yr, SD 46.3;
  annual Sen slopes CART 156.2, MD 69.2, NB 51.8, RF 107.4 ha/yr).
- **(c)** Classifier-specific linear climate coefficients from joint
  regression of monthly water area on precipitation and temperature together
  (matches Supplementary Table S2): beta_precip and beta_temp.
- **(d)** Robustness ratio `rho_clim = |beta_bar| / (Delta beta / 2)`:
  precipitation 0.78 (<1, classifier-dependent/unstable) and temperature
  2.91 (>1, robust).

## Files

- `FigureS5_climate_metrics.R` - data preparation and plotting (ggplot2 /
  patchwork; Roboto; writes editable SVG with real `<text>` nodes, PDF and
  300 dpi PNG).
- `figS5_data/sigma_monthly.csv` - monthly sigma_DeltaA(t) and mean area.
- `figS5_data/trend_vulnerability.csv` - annual Sen slopes, per-classifier
  deviations and overall `V_trend`.
- `figS5_data/climate_coefficients.csv` - beta_precip, beta_temp and p-values.
- `figS5_data/rho_climate.csv` - Delta beta, mean beta and `rho_clim` per driver.
- `FigureS5_climate_metrics.svg`, `.pdf`, `.png` - outputs.

## Colour scheme

- Panels (a), (b) and (d): grey (`#BDBDBD` bars/ribbon, `#4D4D4D` lines)
  because colour would not add information.
- Panel (c) uses the old classifier palette: CART `#66C2A5`, MD `#FC8D62`,
  NB `#8DA0CB`, RF `#E78AC3`.
- Thresholds: dashed red unity line `#D62728`.

## Rerun

From any working directory:

```bash
Rscript 02-outputs/figures/FigureS5_climate_metrics/FigureS5_climate_metrics.R
```

The manuscript copy is
`03-writeup/202612_Revision/figures/figS5_climate_metrics.pdf`.
