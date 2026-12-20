# Figure 4 — spatial disagreement and classifier consensus maps (adapted)

## Files

- `Figure04_spatial_disagreement.R` — plotting source (R/ggplot2/patchwork;
  Roboto only; writes editable SVG with real `<text>` nodes, PDF and 300 dpi PNG).
- `Figure04_spatial_disagreement_prepare.py` — data preparation: fits seed-42
  classifiers, predicts the cloud-masked August 2020 composite, computes
  disagreement index D(x), consensus score P(x), false-colour and zoom maps.
- `fig4_data/` — prepared maps and metadata:
  - `map_a_false_colour.png`
  - `map_b_rf_water.png`
  - `map_c_disagreement_D.png`
  - `map_d_consensus_P.png`
  - `zoom_c_region1_D.png`, `zoom_c_region2_D.png`
  - `fig4_class_maps.tif` (numeric bands: RF_water, D, P)
  - `fig4_summary.json`
  - `Ward_Ahm.shp` (AOI boundary)
  - `legacy_Step05_Dig_FigureA.Rmd` (old Section A code from
    `202610_OldData.zip` for provenance)
- Input cloud-masked composite is contained in this folder:
  `fig4_data/aug2020_cloud_masked_composite.tif` (same composite as Figure 3,
  copied here so the figure folder is self-contained).

## What changed relative to the old Figure 4

The old figure used old model rasters (`*_2020_08.tif`) and old `UNMASKED`
Landsat values, and labelled panel D as “Ensemble Persistence Score”
with “Stable water (4/4)” classes. The regenerated figure:

1. Uses the current seed-42 models (CART, MD, Gaussian NB, RF) on the
   cloud-masked August 2020 composite (350,481 valid AOI pixels; 193,537
   cloud-masked/outside pixels shown white).
2. Renames panel D to **Classifier consensus score P(x)** and uses three
   zones matching the manuscript: dry consensus (P = 0, grey),
   classifier-dependent/spectrally ambiguous (0 < P < 1, red), and unanimous
   water (P = 1, dark blue).
3. Uses panel-specific legends and a readable warm sequential scale for D
   (0 = pale, 0.50 = orange, 0.67 = dark red).
4. Adds two enlarged high-disagreement views: Region 1 (eastern urban area,
   centre 72.6094 E, 22.9830 N) and Region 2 (central riverfront area,
   centre 72.5494 E, 23.0630 N), each 0.05° × 0.05°, marked with boxes on
   panels (c) and (d).
5. Adds a north arrow and 10 km scale bar to panel (a), and 2 km scale bars to
   the enlarged views.
6. Uses white for cloud-masked pixels and areas outside the AOI.

## Definitions and summary

- \(P(x)=\frac{1}{4}\sum_c \hat y_c\), values 0, 0.25, 0.5, 0.75, 1:
  - P = 0: 308,887 pixels
  - P = 0.25: 21,328
  - P = 0.5: 4,453
  - P = 0.75: 8,194
  - P = 1: 7,619
- \(D(x)=\frac{1}{6}\sum_{a<b}|\hat y_a-\hat y_b|\), values 0, 0.5, 0.6667:
  - D = 0: 316,506 pixels
  - D = 0.5: 29,522
  - D = 0.6667: 4,453
- Seed-42 August 2020 water pixels (match the GEE area exports):
  - CART 28,059 (2,313 ha vs GEE 2,358 ha)
  - MD 18,434 (1,520 vs 1,520 ha)
  - NB 20,205 (1,666 vs 1,667 ha)
  - RF 18,594 (1,533 vs 1,545 ha)

## Rerun

From the project root:

```bash
python 02-outputs/figures/Figure04_spatial_disagreement/Figure04_spatial_disagreement_prepare.py
Rscript 02-outputs/figures/Figure04_spatial_disagreement/Figure04_spatial_disagreement.R
```

Outputs: `Figure04_spatial_disagreement.svg`, `.pdf`, `.png` in
`02-outputs/figures/Figure04_spatial_disagreement/`; manuscript-folder copies are
`03-writeup/202612_Revision/figures/fig6_spatial_disagreement.svg` and `.pdf`.
