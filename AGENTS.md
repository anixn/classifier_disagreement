# Project agent notes — 202503_Classifier_Disagreement

## Manuscript and build

- Working folder: `03-writeup/202612_Revision/`
- Manuscript: `main.tex` → `main.pdf`
- Template: `\documentclass[pdflatex,sn-nature]{sn-jnl}` with `sn-jnl.cls` and `sn-nature.bst` (Nature Portfolio numbered references, required for Scientific Reports).
- Build sequence: `pdflatex main.tex` → `bibtex main` → `pdflatex main.tex` → `pdflatex main.tex` (run from the working folder; remove `.aux/.log/.out/.blg/.bbl` when finished to keep the folder clean).
- References: `references.bib` (currently 58 entries). Do not delete `comments/` or `03-writeup/manuscript_bk/`.
- Response working document: `Response_Template_Merged.md` (39 merged issues).

## Revision conventions (updated 19 Dec 2026)

- **Blue ink rule:** every new or changed piece of manuscript text added for a reviewer response must be visibly marked in blue in `main.tex` using `\textcolor{blue}{...}`. Leave unedited text black. This lets the author see all revisions in `main.pdf`.
- **Figure edits:** do NOT modify the figure image files for reviewer responses. If a figure needs changing, put the required wording/change in the caption or leave a `% AUTHOR FIGURE EDIT NEEDED` comment next to the figure in `main.tex`; the author edits the figures.
- **Language rule:** do not use fancy statistical words. Keep the language simple and natural, the way a human would write it. Use technical jargon only when it adds real value and cannot be replaced precisely by a simple word (e.g., say "repeatedly selecting the 60 withheld points at random" instead of "cluster bootstrap"; say "standard 95% confidence interval for a percentage based on 60 points" instead of "Wilson interval").
- After applying a revision, fill **Response**, **Changes**, **Where** (section + page from the rebuilt PDF) in `Response_Template_Merged.md` and add `**Status:** Resolved`.
- Page references in the response file are based on the compiled `main.pdf`.

## Current revision status (20 Dec 2026)

- Resolved in `Response_Template_Merged.md` (marked blue in `main.tex` / `main.pdf`):
  Issues 01, 02, 03, 04, 05, 06, 07, 08, 09, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 28, 29, 30, 31, 32, 33, 35, 36, 37, 38, 39.
- Issue 15 resolved: Figure 3 regenerated from seed-42 models and cloud-masked August 2020 composite; no GAM smoothing; draft scripts/data in `02-outputs/figures/Figure03_decision_geometry/`; manuscript text/caption updated (Section 2.1.1 pp. 6–7, Section 2.3 p. 10, Figure 3 p. 18).
- Issue 11 resolved: geographically withheld test added (5 k-means spatial blocks, seed 42; pooled n = 35,450 point-month observations; OA 93.49–95.02% across classifiers; 4–10 blocks and 0.5/1 km buffers checked); Supplementary Table S9 added (p. 35) and Supplementary Figure S6 added (p. 41, merged outer Ahmedabad boundary from DataMeet named-ward shapefile); scripts `202609_Code_Rectified/issue11_spatial_block_cv.py` (analysis) and `02-outputs/figures/FigureS6_spatial_block_validation/FigureS6_spatial_block_validation.R` (plot).
- Issue 38: three reviewer-recommended Quayson et al. (2026) papers added as refs [56]–[58] and cited in §4.2.3 (p. 30).
- Issue 30 resolved: figure artwork text corrections applied — Supplementary Figure S1 regenerated (`02-outputs/figures/FigureS1_methodology/`, manuscript copy `figures/figS1_workflow.pdf`), caption corrected, Figure 3 legend “Theoritical” removed on regeneration.
- Issue 25 resolved: Supplementary Figure S2 regenerated from the seed-42 monthly water-area series with the original six-panel layout and 8 × 6 inch figure size (mean-bias and zero-difference lines); source/data in `02-outputs/figures/FigureS2_bland_altman/`; manuscript copy `figures/figS2_bland_altman.pdf`; Supplementary Table S6 decimal values corrected.
- Issue 32: text states Collection 2 L2 bands are stored with scale factor 0.0000275 and offset −0.2 (it does not assert that an explicit scaling step was applied).
- Issue 13 resolved: the original `smileNaiveBayes` was replaced by a Gaussian Naive Bayes model on signed continuous features (seed-42 fit, GEE log-likelihood mapping); all NB accuracy, water-area, trend, GAM, Bland--Altman and sensitivity results (Tables S7-S8) updated.
- Remaining 2 issues in `Response_Template_Merged.md` are not resolved yet: Issues 27, 34.
- **TODO (Dr. Ankit Deshmukh): figures to update or create later (current manuscript numbering):**
  - **Figure 4** (old Figure 6): regenerate disagreement and consensus maps from the seed-42 data; rename panel (d) label from "Ensemble persistence score" to "Classifier consensus score"; update legend; consider enlarged high-disagreement insets (Issue 34).
  - **Supplementary Figure S3** (old Figure 7): regenerate GAM smooths from the REML k = 10 seed-42 / coverage-checked fits (Issue 22).
  - **Supplementary Figure S4** (old Figure 8): regenerate hydro-climatic phase-space plot from the seed-42 water-area series.
  - **Supplementary Figure S5** (old Figure 9): regenerate climate coefficients and trend vulnerability using the new \(V_{\text{trend}}=\sigma_s/|\bar{s}|\) definition and seed-42 slopes (Issues 17, 21).
  - **Optional new figure:** monthly valid-area fraction and scene counts by month (Issue 02); currently reported in Table 2 and text only.
  - Figures 10--11 and Table 5 were removed with the XGBoost component.
