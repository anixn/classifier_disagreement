# Figure working folders

Each figure has its own folder, containing the plotting source, data-preparation
source (where applicable), plotted data and output files (SVG, PDF, PNG).
Manuscript-ready copies are kept in `03-writeup/202612_Revision/figures/`.

| Folder | Manuscript item | Status |
|---|---|---|
| `Figure02_annual_water_area/` | Main Figure 2 (annual water-area time series) | Current (was old `Figure04.R`); source + PDF |
| `Figure03_decision_geometry/` | Main Figure 3 (decision-boundary geometry) | Regenerated 20 Dec 2026; source + data + SVG/PDF/PNG |
| `Figure04_spatial_disagreement/` | Main Figure 4 (disagreement and consensus maps) | Regenerated 20 Dec 2026; source + data + SVG/PDF/PNG |
| `FigureS1_methodology/` | Supplementary Figure S1 (workflow diagram) | Updated 20 Dec 2026 (labels/caption corrected, Issue 30); SVG edited, PDF/PNG exported |
| `FigureS2_bland_altman/` | Supplementary Figure S2 (Bland–Altman plots, six classifier pairs) | Regenerated 20 Dec 2026 from seed-42 monthly series, original six-panel 8 × 6 inch design (Issue 25); source + data + SVG/PDF/PNG |
| `FigureS3_gam_smooths/` | Supplementary Figure S3 (GAM smooth functions) | Regenerated 21 Dec 2026 from coverage-scaled seed-42 series, original 4 × 3 classifier-by-smooth layout (Issues 02, 22); source + data + SVG/PDF/PNG |
| `FigureS4_phase_space/` | Supplementary Figure S4 (hydro-climatic phase-space diagram) | Regenerated 21 Dec 2026 from seed-42 monthly series, old Figure 8 layout with cleaner colour scheme; source + data + SVG/PDF/PNG |
| `FigureS5_climate_metrics/` | Supplementary Figure S5 (classifier-induced uncertainty dashboard) | Regenerated 21 Dec 2026 from seed-42 monthly series, old Figure 9 layout with cleaner colour scheme; source + data + SVG/PDF/PNG |
| `FigureS6_spatial_block_validation/` | Supplementary Figure S6 (geographically withheld validation) | Current; source + outputs + ward shapefile |

Notes:
- `Figure03_decision_geometry/fig3_data/` contains the cloud-masked August 2020
  composite (`aug2020_cloud_masked_composite.tif`), AOI shapefile, prepared
  contours/boundaries/points and legacy old Rmd code.
- `Figure04_spatial_disagreement/fig4_data/` is self-contained (it includes its
  own copy of the cloud-masked composite, map PNGs, numeric GeoTIFF and
  metadata).
- `Figure02_annual_water_area/` was previously named `Figure04.R` under the old
  figure numbering; it now writes `Figure02_annual_water_area.pdf`.
- `01-analysis/code/python/issue11_spatial_block_cv.py` is the analysis script for
  Figure S6 (it also writes tables in `02-outputs/tables/`).
