# Supplementary Figure S6 — geographically withheld spatial-block validation

## Files

- `FigureS6_spatial_block_validation.R` — plotting source (R/ggplot2;
  Roboto only; writes editable SVG with real `<text>` nodes, PDF and PNG).
- `FigureS6_spatial_block_validation.svg` — editable SVG.
- `FigureS6_spatial_block_validation.pdf` — vector version for LaTeX.
- `FigureS6_spatial_block_validation.png` — 300 dpi preview.
- `spatial_data/ahmedabad_wards/` — DataMeet named-ward shapefile
  (`Ahmedabad_Wards_DataMeet.shp`, GeoJSON and `README.md` with source/licence).
  The 48 ward polygons are merged into one outer boundary; only the exterior
  ring is drawn (no internal ward lines).
- Analysis and shared tables stay in the project code/output folders:
  - `202609_Code_Rectified/issue11_spatial_block_cv.py`
  - `202609_Code_Rectified/README_Issue11.md`
  - `02-outputs/tables/issue11_spatial_block_cv_*.csv`

## Inputs read by the R script

- `202609_Code_Rectified/GEE_rectified/RECTIFIED_point_spatial_blocks_seed42.csv`
- `202609_Code_Rectified/GEE_rectified/RECTIFIED_<CLF>_test_predictions_seed42.csv`
- `02-outputs/tables/issue11_spatial_block_cv_summary.csv`
- `spatial_data/ahmedabad_wards/Ahmedabad_Wards_DataMeet.shp`

## Rerun

From the project root:

```bash
Rscript 02-outputs/figures/FigureS6_spatial_block_validation/FigureS6_spatial_block_validation.R
```

Main result: pooled spatial-block CV point-month OA 94.16% (CART), 93.98% (MD),
93.49% (NB), 95.02% (RF); point-level majority-vote OA 97.67% (CART, NB, RF)
and 96.00% (MD). See Supplementary Table S9 (p. 35) and Figure S6 (p. 41).
