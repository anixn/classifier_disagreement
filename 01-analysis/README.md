# Analysis code and source data (`01-analysis`)

This folder contains the final analysis code and all raw/derived exports used by
the manuscript. It replaces the old `202609_Code_Rectified/` folder.

```
01-analysis/
├── code/
│   ├── gee/      Google Earth Engine JavaScript scripts
│   └── python/   Python analysis scripts
└── data/         CSV exports (copied from the GEE Drive folder `GEE_rectified`)
```

## Final classifier code

The final Naive Bayes model is **Gaussian Naive Bayes on signed continuous
features**. The old `ee.Classifier.smileNaiveBayes` code and outputs are no
longer used and have been removed from the active analysis.

### Google Earth Engine (`code/gee/`)

| Script                                         | Purpose                                                                                                                | Main outputs in `data/`                                |     |                                                    |                       |                                                           |     |                 |
| ---------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------ | --- | -------------------------------------------------- | --------------------- | --------------------------------------------------------- | --- | --------------- |
| `01_reference_point_candidates.js`             | Draw 250 water + 250 non-water candidate reference points from Sentinel-2 (seed 123); final 150 + 150 visually checked | reference-point shapefile (asset `ts_300`)             |     |                                                    |                       |                                                           |     |                 |
| `02_main_classifiers_cart_md_rf.js`            | Common seed-42 split; CART, MD and RF test predictions, metrics and monthly water area at 70% cloud threshold          | `RECTIFIED_point_split_seed42.csv`, `RECTIFIED_<CART   | MD  | RF>_test_predictions_seed42.csv`, `RECTIFIED_<CART | MD                    | RF>_metrics_seed42.csv`, `RECTIFIED_WA_<CART              | MD  | RF>_seed42.csv` |
| `03_gaussian_nb_monthly.js`                    | Gaussian NB monthly water area at 70% cloud threshold (main NB series)                                                 | `RECTIFIED_WA_NB_seed42.csv`                           |     |                                                    |                       |                                                           |     |                 |
| `04_gaussian_nb_sample_export.js`              | Export point-month samples for the Gaussian NB fit                                                                     | `RECTIFIED_NB_point_month_samples_seed42.csv`          |     |                                                    |                       |                                                           |     |                 |
| `05_gaussian_nb_extra.js`                      | Gaussian NB annual median series and cloud-threshold sensitivity (50, 60, 80, 90%)                                     | `RECTIFIED_WA_ANNUAL_NB_seed42.csv`, `RECTIFIED_CS_<50 | 60  | 80                                                 | 90>_WA_NB_seed42.csv` |                                                           |     |                 |
| `06_annual_composite_cart_md_rf.js`            | CART, MD and RF annual median composite series                                                                         | `RECTIFIED_WA_ANNUAL_<CART                             | MD  | RF>_seed42.csv`                                    |                       |                                                           |     |                 |
| `07_cloud_threshold_sensitivity_cart_md_rf.js` | CART, MD and RF cloud-threshold sensitivity (50-90%)                                                                   | `RECTIFIED_CS_<thr>_WA_<CART                           | MD  | RF>_seed42.csv`, `RECTIFIED_CS_<thr>_metrics_<CART | MD                    | RF>_seed42.csv`, `RECTIFIED_CS_<thr>_coverage_seed42.csv` |     |                 |
| `08_cloudmask_coverage.js`                     | Monthly valid-area fraction and scene counts at 70% threshold                                                          | `RECTIFIED_monthly_coverage_seed42.csv`                |     |                                                    |                       |                                                           |     |                 |

Notes:
- `RECTIFIED_CS_70_WA_NB_seed42.csv` is the threshold-70 sensitivity series and
  is identical to the Gaussian NB main series `RECTIFIED_WA_NB_seed42.csv`.
- The GEE scripts export to the Drive folder `GEE_rectified`; copy the CSVs to
  `01-analysis/data/` without changing the file names.

### Python (`code/python/`)

| Script | Purpose |
|---|---|
| `gaussian_nb_fit_predict.py` | Fit Gaussian NB on the seed-42 training samples and write `RECTIFIED_NB_test_predictions_seed42.csv` and `RECTIFIED_NB_metrics_seed42.csv` |
| `compute_rectified_metrics.py` | Recompute confusion matrices, OA, Kappa, PA, UA, F1 and 95% CIs from the four seed-42 test-prediction files |
| `issue11_spatial_block_cv.py` | Issue 11 geographically withheld (five spatial-block) validation; writes `data/RECTIFIED_point_spatial_blocks_seed42.csv`, `data/RECTIFIED_spatial_block_cv_predictions_seed42.csv` and `02-outputs/tables/issue11_spatial_block_cv_*.csv` |

### Issue 11 details

`issue11_spatial_block_cv.py` assigns the 300 reference points to five
contiguous spatial blocks by k-means on their coordinates (seed 42), refits
CART, MD, Gaussian NB and RF with the same settings as the Google Earth Engine
scripts, and writes pooled spatially withheld predictions and summaries.

Run from the project root:

```bash
python 01-analysis/code/python/issue11_spatial_block_cv.py
```

Inputs (`01-analysis/data/`):
- `RECTIFIED_point_split_seed42.csv` (300 points, coordinates, class)
- `RECTIFIED_NB_point_month_samples_seed42.csv` (35,450 point-month rows)
- `RECTIFIED_<CLF>_test_predictions_seed42.csv` (random-split test predictions)

Outputs:
- `01-analysis/data/RECTIFIED_point_spatial_blocks_seed42.csv`
- `01-analysis/data/RECTIFIED_spatial_block_cv_predictions_seed42.csv`
- `02-outputs/tables/issue11_spatial_block_cv_summary.csv`
- `02-outputs/tables/issue11_spatial_block_cv_folds.csv`
- `02-outputs/tables/issue11_spatial_block_cv_blocks.csv`
- `02-outputs/tables/issue11_spatial_block_cv_k_sensitivity.csv`
- `02-outputs/tables/issue11_spatial_block_cv_buffer_0.5km.csv`
- `02-outputs/tables/issue11_spatial_block_cv_buffer_1.0km.csv`

Plotting is in
`02-outputs/figures/FigureS6_spatial_block_validation/FigureS6_spatial_block_validation.R`.

| Classifier | OA (%) | Kappa | Point-majority OA (%) |
|---|---:|---:|---:|
| CART | 94.16 | 0.883 | 97.67 |
| MD | 93.98 | 0.879 | 96.00 |
| NB (Gaussian) | 93.49 | 0.870 | 97.67 |
| RF | 95.02 | 0.900 | 97.67 |

## Analysis scripts in `02-outputs/`

Table and figure source scripts remain beside their outputs in
`02-outputs/tables/` and `02-outputs/figures/Figure*/`, where paths point to
`01-analysis/data/`. Manuscript-ready files are in
`03-writeup/202612_Revision/figures/`.
