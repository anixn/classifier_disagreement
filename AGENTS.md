# Project agent notes — 202503_Classifier_Disagreement

## Manuscript and build

- Working folder: `03-writeup/202612_Revision/`
- Manuscript: `main.tex` → `main.pdf`
- Template: `\documentclass[pdflatex,sn-nature]{sn-jnl}` with `sn-jnl.cls` and `sn-nature.bst` (Nature Portfolio numbered references, required for Scientific Reports).
- Build sequence: `pdflatex main.tex` → `bibtex main` → `pdflatex main.tex` → `pdflatex main.tex` (run from the working folder; remove `.aux/.log/.out/.blg/.bbl` when finished to keep the folder clean).
- References: `references.bib` (currently 58 entries). Do not delete `comments/` or `03-writeup/manuscript_bk/`.
- Response working document: `Response_Template_Merged.md` (39 merged issues).

## Revision conventions (updated 21 Dec 2026)

- **Blue ink rule:** every new or changed piece of manuscript text added for a reviewer response must be visibly marked in blue in `main.tex` using `\textcolor{blue}{...}`. Leave unedited text black. This lets the author see all revisions in `main.pdf`.
- **Figure workflow:** figure source scripts and plotted data live in `02-outputs/figures/Figure*/`; regenerate there, copy the manuscript-ready PDF to `03-writeup/202612_Revision/figures/`, and update `main.tex`, caption and response. Old unused figure files have been removed from the manuscript `figures/` folder; historical copies remain in `archive/`.
- **Language rule:** do not use fancy statistical words. Keep the language simple and natural, the way a human would write it. Use technical jargon only when it adds real value and cannot be replaced precisely by a simple word (e.g., say "repeatedly selecting the 60 withheld points at random" instead of "cluster bootstrap"; say "standard 95% confidence interval for a percentage based on 60 points" instead of "Wilson interval").
- After applying a revision, fill **Response**, **Changes**, **Where** (section + page from the rebuilt PDF) in `Response_Template_Merged.md` and add `**Status:** Resolved`.
- Page references in the response file are based on the compiled `main.pdf`.

## Current revision status (21 Dec 2026)

- Resolved in `Response_Template_Merged.md` (marked blue in `main.tex` / `main.pdf`):
  Issues 01, 02, 03, 04, 05, 06, 07, 08, 09, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39.
- **Remaining unresolved issue:** Issue 27 — Code, data and metadata availability. Needs an accessible repository DOI (Zenodo/GitHub) with scripts, derived monthly series, masks, sample metadata and exclusion log; update the manuscript's Data/Code Availability statement and fill the Issue 27 Response/Changes/Where/Status fields.
- Issue 34 resolved: Supplementary Figure S4 (old Figure 8) regenerated from seed-42 monthly series (`02-outputs/figures/FigureS4_phase_space/`, manuscript `figures/figS4_phase_space.pdf`, pp. 40); caption and Results text updated with pair counts and climate-space numbers; Figure 4 already regenerated with enlarged high-disagreement insets (p. 19).
- Issue 15 resolved: Figure 3 regenerated from seed-42 models and cloud-masked August 2020 composite; no GAM smoothing; draft scripts/data in `02-outputs/figures/Figure03_decision_geometry/`; manuscript text/caption updated (Section 2.1.1 pp. 6–7, Section 2.3 p. 10, Figure 3 p. 18).
- Issue 11 resolved: geographically withheld test added (5 k-means spatial blocks, seed 42; pooled n = 35,450 point-month observations; OA 93.49–95.02% across classifiers; 4–10 blocks and 0.5/1 km buffers checked); Supplementary Table S9 added (p. 36) and Supplementary Figure S6 added (p. 42, merged outer Ahmedabad boundary from DataMeet named-ward shapefile); scripts `01-analysis/code/python/issue11_spatial_block_cv.py` (analysis) and `02-outputs/figures/FigureS6_spatial_block_validation/FigureS6_spatial_block_validation.R` (plot).
- Issue 38: three reviewer-recommended Quayson et al. (2026) papers added as refs [56]–[58] and cited in §4.2.3 (p. 25).
- 21 Dec audit: all manuscript numbers recomputed from raw outputs; fixed transcription slips (winter valid fraction 0.99, kappa range max 0.886, Bland–Altman endpoints to match Table S6, CART annual z 3.771, Table S1 NB OA CI 87.25–96.81 per `compute_rectified_metrics.py`); Table 2 caption now states precipitation/temperature rows use the full 144-month climate record while water-area rows use the 135 usable months. These audit edits were rechecked against `Table02.R`, `Issue25_bland_altman.R`, `Issue21_trend_tests.R`, `compute_rectified_metrics.py` and the Issue 11 summary tables.
- 21 Dec code/data cleanup: active analysis moved to `01-analysis/code/{gee,python}/` and `01-analysis/data/`; old `smileNaiveBayes` scripts removed, active CART/MD/RF GEE scripts cleaned of NB code, Gaussian NB test predictions/metrics reproducible with `01-analysis/code/python/gaussian_nb_fit_predict.py`. `RECTIFIED_CS_70_WA_NB_seed42.csv` was regenerated from the Gaussian NB main series (`RECTIFIED_WA_NB_seed42.csv`; 135/135 values match). QGIS versions confirmed from archived projects: Figure 1 `Qgis_f1.qgz` saved with QGIS 3.40.1-Bratislava (28 Apr 2025) and Figure 4 `CART/Project.qgz` saved with QGIS 3.40.4-Bratislava (9 Apr 2025), matching the captions.
- Issue 30 resolved: figure artwork text corrections applied — Supplementary Figure S1 regenerated (`02-outputs/figures/FigureS1_methodology/`, manuscript copy `figures/figS1_workflow.pdf`), caption corrected, Figure 3 legend “Theoritical” removed on regeneration.
- Issue 25 resolved: Supplementary Figure S2 regenerated from the seed-42 monthly water-area series with the original six-panel layout and 8 × 6 inch figure size (mean-bias and zero-difference lines); source/data in `02-outputs/figures/FigureS2_bland_altman/`; manuscript copy `figures/figS2_bland_altman.pdf`; Supplementary Table S6 decimal values corrected.
- Issue 32: text states Collection 2 L2 bands are stored with scale factor 0.0000275 and offset −0.2 (it does not assert that an explicit scaling step was applied).
- Issue 13 resolved: the original `smileNaiveBayes` was replaced by a Gaussian Naive Bayes model on signed continuous features (seed-42 fit, GEE log-likelihood mapping); all NB accuracy, water-area, trend, GAM, Bland–Altman and sensitivity results (Tables S7–S8) updated; dependent figures regenerated from the Gaussian NB seed-42 series.

## Figure status (21 Dec 2026)

- **All main figures and supplementary figures are updated and included in `main.tex`; no `AUTHOR FIGURE EDIT NEEDED` flags remain.**
  - Main: Figure 1 `fig1.png`; Figure 2 `fig4_rectified_seed42.pdf`; Figure 3 `fig5_decision_geometry.pdf`; Figure 4 `fig6_spatial_disagreement.pdf` (p. 20).
  - Supplementary: S1 workflow `figS1_workflow.pdf`; S2 Bland–Altman `figS2_bland_altman.pdf`; S3 GAM smooths `figS3_gam_smooths.pdf` (p. 39); S4 phase-space diagram `figS4_phase_space.pdf` (p. 40); S5 climate-metric dashboard `figS5_climate_metrics.pdf` (p. 41); S6 spatial-block validation `figS6_spatial_blocks.pdf` (p. 42).
- Figure source folders: `Figure02_annual_water_area/`, `Figure03_decision_geometry/`, `Figure04_spatial_disagreement/`, `FigureS1_methodology/`, `FigureS2_bland_altman/`, `FigureS3_gam_smooths/`, `FigureS4_phase_space/`, `FigureS5_climate_metrics/`, `FigureS6_spatial_block_validation/`.
- S3 uses coverage-scaled monthly water area (water area / valid-area fraction); S4 uses the raw seed-42 monthly series with improved colour scheme; S5 uses the raw seed-42 series with `V_trend = σ_s/|s̄| = 0.481`, joint regression coefficients, and grey bars where colour has no meaning.
- **GAM analysis update (Issues 02, 22):** Table 4, Table S5, Supplementary Figure S3 and Results/Discussion text now use the coverage-scaled REML k = 10 fits. `02-outputs/tables/Issue22_gam_diagnostics.R` fits both raw and scaled series and exports `Issue22_gam_model_stats.csv`, `Issue22_gam_diagnostics.csv` and `Issue22_gam_lag_models.csv`.
- **XGBoost removal:** Figures 10–11 and Table 5 were removed with the XGBoost component.
- **Old figure cleanup:** superseded files `fig2.png`, `fig3.pdf`, `fig4.pdf`, `fig5.png`, `fig6.png`, `fig7.png`, `fig8.png`, `fig9.png`, `fig10.png`, `fig11.png` were removed from `03-writeup/202612_Revision/figures/`; historical copies remain in `archive/old_outputs/`.
- **Optional new figure (not created):** monthly valid-area fraction and scene counts by month (Issue 02); currently reported in Table 2 and text only.
