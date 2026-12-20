# Issue 11 — geographically withheld (spatial-block) validation

This folder keeps the analysis and plotting files separate so each step can be
checked or rerun later.

## Files

### Analysis (Python, scikit-learn)
- `issue11_spatial_block_cv.py` — assigns the 300 reference points to five
  contiguous spatial blocks by k-means on their coordinates (seed 42), refits
  CART, MD, Gaussian NB and RF with the same settings as the Google Earth Engine
  scripts, and writes the pooled spatially withheld predictions and summaries.
- Inputs:
  - `GEE_rectified/RECTIFIED_point_split_seed42.csv` (300 points, coordinates, class)
  - `GEE_rectified/RECTIFIED_NB_point_month_samples_seed42.csv` (35,450 point-month rows)
  - `GEE_rectified/RECTIFIED_<CLF>_test_predictions_seed42.csv` (random-split test predictions)
- Outputs:
  - `GEE_rectified/RECTIFIED_point_spatial_blocks_seed42.csv` (point block assignment)
  - `GEE_rectified/RECTIFIED_spatial_block_cv_predictions_seed42.csv` (pooled predictions)
  - `../02-outputs/tables/issue11_spatial_block_cv_summary.csv`
  - `../02-outputs/tables/issue11_spatial_block_cv_folds.csv`
  - `../02-outputs/tables/issue11_spatial_block_cv_blocks.csv`
  - `../02-outputs/tables/issue11_spatial_block_cv_k_sensitivity.csv`
  - `../02-outputs/tables/issue11_spatial_block_cv_buffer_0.5km.csv`
  - `../02-outputs/tables/issue11_spatial_block_cv_buffer_1.0km.csv`

Run from the project root:
```bash
python 202609_Code_Rectified/issue11_spatial_block_cv.py
```

### Plotting (R, ggplot2 + sf)
- `../02-outputs/figures/FigureS6_spatial_block_validation/FigureS6_spatial_block_validation.R`
  - font: Roboto only (registered via systemfonts; showtext is turned off so
    svglite writes editable `<text>` elements rather than glyph paths)
  - panel (a): spatial blocks in colorblind-safe/distinct ColorBrewer Dark2 colors,
    water points = filled circles, non-water points = open triangles, one merged
    Ahmedabad outer boundary (48 DataMeet ward polygons merged; 200 m buffer
    closing closes gaps between generalised polygons and only the exterior ring is
    kept), north arrow and 10 km scale bar
  - panel (b): point-month overall accuracy for the random split (light grey) and
    the spatially withheld test (dark grey); bars are grey only
- Ward boundary data: `../02-outputs/figures/FigureS6_spatial_block_validation/spatial_data/ahmedabad_wards/`
  - `Ahmedabad_Wards_DataMeet.shp` (+ .shx/.dbf/.prj/.cpg) and original `.geojson`
  - `README.md` with source URL and license (DataMeet Municipal Spatial Data, CC BY 4.0)

Outputs (in `02-outputs/figures/FigureS6_spatial_block_validation/`):
- `FigureS6_spatial_block_validation.svg` - editable vector figure (real text, Roboto)
- `FigureS6_spatial_block_validation.pdf` - vector version for LaTeX
- `FigureS6_spatial_block_validation.png` - 300 dpi preview

Copies used in the manuscript:
- `03-writeup/202612_Revision/figures/figS6_spatial_blocks.pdf`
- `03-writeup/202612_Revision/figures/figS6_spatial_blocks.svg`

Run plot from any working directory:
```bash
Rscript 02-outputs/figures/FigureS6_spatial_block_validation/FigureS6_spatial_block_validation.R
```

## Key results (pooled out-of-fold, 35,450 point-month observations, 300 points)

| Classifier | OA (%) | Kappa | Point-majority OA (%) |
|---|---:|---:|---:|
| CART | 94.16 | 0.883 | 97.67 |
| MD | 93.98 | 0.879 | 96.00 |
| NB | 93.49 | 0.870 | 97.67 |
| RF | 95.02 | 0.900 | 97.67 |

Sensitivity: 4–10 spatial blocks gave OA 93.41–95.02%; excluding training points
within 0.5 km or 1 km of the withheld block gave 93.46–95.05%.

## Manuscript
- Supplementary Table S9 (p. 35)
- Supplementary Figure S6 (p. 41)
- Methods Section 2.3 (p. 10) and Results Section 3.1 (p. 13)
