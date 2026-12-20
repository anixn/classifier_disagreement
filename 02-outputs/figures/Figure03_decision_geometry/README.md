# Figure 3 — decision-boundary geometry (adapted)

## Files

- `Figure03_decision_geometry.R` — plotting source (R, ggplot2; Roboto only;
  writes editable SVG with real `<text>` nodes, PDF and 300 dpi PNG).
- `Figure03_decision_geometry_prepare.py` — data preparation: fits seed-42
  classifiers from `RECTIFIED_NB_point_month_samples_seed42.csv`, predicts the
  cloud-masked August 2020 composite, computes the diagnostic slice, actual
  model decision boundaries, observed pixel-density contours and
  classified-water samples.
- `fig3_data/aug2020_cloud_masked_composite.tif` — cloud-masked August 2020
  Landsat-8 composite (8 bands: B2–B7, NDWI, MNDWI), fetched from Google Earth
  Engine with the same cloud mask and monthly median as the rectified analysis
  (`fig3_data/fetch_aug2020_cloud_masked_composite.py`).
- `fig3_data/Ward_Ahm.shp` — AOI boundary used to mask pixels.
- `fig3_data/observed_density_contours.csv`, `decision_boundaries.csv`,
  `water_points_sample.csv`, `slice_parameters.csv`, `fig3_summary.json` —
  plotted data (plus `score_grids.csv` for optional gradient rendering).
- `fig3_data/legacy_Step05_Dig_FigureB.Rmd` — original old code section from
  `202610_OldData.zip` for provenance.

## What was adapted from the old code

The old `Step05_Dig.Rmd` section B fitted a 2-D GAM to sampled old model
rasters; that produced curved boundaries even for MD and smoothed the
finite-tree RF boundary (Issue 15). The adapted figure:

1. Uses seed-42 models trained on the common point split (CART, Gaussian NB,
   RF; minimum-distance cosine exactly as the GEE scripts).
2. Evaluates each trained classifier directly on a diagnostic (NDWI, MNDWI)
   grid with B2–B7 fixed at a representative reflectance spectrum; no GAM or
   other smoothing is applied to the boundaries.
3. Uses the cloud-masked August 2020 composite (350,481 valid AOI pixels) for
   the grey pixel-density contours and blue water-classified samples. Local
   seed-42 water areas match the GEE exports (`RECTIFIED_WA_*_seed42.csv`,
   Aug 2020): CART 2314 vs 2358 ha, MD 1520 vs 1520 ha, NB 1666 vs 1667 ha,
   RF 1533 vs 1545 ha.
4. Shows RF as piecewise constant and MD as a straight line (no smoothing).

## Slice definition

Class-conditional B2–B7 band means were computed from the cloud-masked
August 2020 composite using the classifier consensus score (P >= 0.5 votes
water vs P < 0.5). The fixed spectrum is the point on the line joining these
band means where the seed-42 MD cosine discriminant changes sign
(t = 0.0321 along water -> non-water):

B2 = 9308.80, B3 = 10941.16, B4 = 10672.32, B5 = 14420.58, B6 = 11753.19,
B7 = 10232.07.

Exact values are in `fig3_data/slice_parameters.csv`.

## Plot details (combined design)

- Background colour: faded magma water score on the slice (0–1; 0.5 =
  decision boundary; pale yellow = water, dark grey/black = non-water; 25%
  white fade). CART/NB/RF use predicted probability of water; MD uses the
  cosine-similarity margin (water minus non-water) linearly rescaled to 0–1.
- Grey/white contour lines: density of all 350,481 valid cloud-free August
  2020 pixels in the AOI (white halo plus grey core so they stay visible on
  both dark and light background areas).
- Blue points: random sample (1,500) of pixels classified as water by each
  classifier (seed 42).
- Bright red line: classifier decision boundary evaluated on the slice.
- Black dashed line: Otsu MNDWI threshold (-0.091).

## Rerun

From the project root:

```bash
python 02-outputs/figures/Figure03_decision_geometry/Figure03_decision_geometry_prepare.py
Rscript 02-outputs/figures/Figure03_decision_geometry/Figure03_decision_geometry.R
```

Outputs: `Figure03_decision_geometry.svg`, `.pdf`, `.png` in
`02-outputs/figures/Figure03_decision_geometry/`; copies for the manuscript folder are
`03-writeup/202612_Revision/figures/fig5_decision_geometry.svg` and `.pdf`.

## Caption wording when inserting the new SVG

> Algorithmic decision boundaries in the (NDWI, MNDWI) feature space evaluated
> on a diagnostic index-plane slice of the August 2020 Landsat-8 composite.
> Background colour shows each classifier's water score on the slice (0–1;
> 0.5 = decision boundary; pale yellow = water, dark = non-water; probability
> for CART, NB and RF and normalized cosine margin for MD). Grey/white contours
> show the density of all 350,481 valid cloud-free August 2020 pixels. Blue
> points show a random sample of 1,500 pixels classified as water by that
> classifier. Bright red lines trace the decision boundary (no smoothing; MD
> linear, NB conic/quadratic, CART axis-parallel staircase, RF piecewise
> constant). The black dashed line marks the Otsu MNDWI threshold (-0.091),
> shown for visual comparison only. The slice fixes B2–B7 at the reflectance
> values on the segment between the consensus water and non-water
> class-conditional band means where the MD discriminant changes sign; it is a
> diagnostic visualisation of the learned decision surfaces, not an observation
> of physically realised spectral combinations.
