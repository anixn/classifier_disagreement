"""Prepare maps for Figure 4 (spatial disagreement and classifier consensus).

Adapted from the old Step05_Dig.Rmd Section A, but using the current seed-42
models evaluated on the cloud-masked August 2020 Landsat-8 composite instead
of the old model rasters.  The same cloud-masked composite as Figure 3 is used.

Inputs (all relative to this folder):
  fig4_data/aug2020_cloud_masked_composite.tif
  fig4_data/Ward_Ahm.shp
  202609_Code_Rectified/GEE_rectified/RECTIFIED_NB_point_month_samples_seed42.csv

Outputs (02-outputs/figures/Figure04_spatial_disagreement/fig4_data/):
  map_a_false_colour.png
  map_b_rf_water.png
  map_c_disagreement_D.png
  map_d_consensus_P.png
  zoom_c_region1_D.png
  zoom_c_region2_D.png
  fig4_class_maps.tif        (bands: RF_water, D, P)
  fig4_summary.json
"""

from __future__ import annotations

import json
import os
from pathlib import Path

import geopandas as gpd
import numpy as np
import pandas as pd
import rasterio
from PIL import Image
from rasterio.features import geometry_mask
from sklearn.ensemble import RandomForestClassifier
from sklearn.naive_bayes import GaussianNB
from sklearn.tree import DecisionTreeClassifier

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
DATA = HERE / "fig4_data"
SAMPLES = ROOT / "202609_Code_Rectified" / "GEE_rectified" / "RECTIFIED_NB_point_month_samples_seed42.csv"
FEATURES = ["SR_B2", "SR_B3", "SR_B4", "SR_B5", "SR_B6", "SR_B7", "NDWI", "MNDWI"]
CLASSIFIERS = ["CART", "MD", "NB", "RF"]

# Focus regions for the enlarged high-disagreement views (lon/lat centres and
# half-widths).  Selected as two high-disagreement areas with good valid-pixel
# coverage in the cloud-masked August 2020 composite.
REGIONS = {
    "region1": {"lon": 72.6094, "lat": 22.9830, "half": 0.025, "title": "Region 1 (eastern urban area)"},
    "region2": {"lon": 72.5494, "lat": 23.0630, "half": 0.025, "title": "Region 2 (central riverfront area)"},
}

# Colours (RGB hex) shared with the R plotting script.
COL_RF_NONWATER = "#E6E6E6"
COL_RF_WATER = "#2B8CBE"
COL_P_DRY = "#D9D9D9"
COL_P_AMBIG = "#D73027"
COL_P_UNANIMOUS = "#08306B"
D_COLOURS = ["#FFFFCC", "#FED976", "#FD8D3C", "#E31A1C", "#7F0000"]  # 0 -> 2/3


def hex2rgb(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)])


def save_png(path, rgb):
    arr = np.clip(rgb, 0, 1)
    Image.fromarray((arr * 255 + 0.5).astype(np.uint8), "RGB").save(path)


def colour_ramp(values, cmap_hex, vmin, vmax):
    stops = np.array([hex2rgb(c) for c in cmap_hex])
    x = np.clip((values - vmin) / (vmax - vmin), 0, 1) * (len(stops) - 1)
    i0 = np.floor(x).astype(int)
    i0 = np.clip(i0, 0, len(stops) - 2)
    frac = (x - i0)[..., None]
    return stops[i0] * (1 - frac) + stops[i0 + 1] * frac


def main():
    DATA.mkdir(parents=True, exist_ok=True)
    with rasterio.open(DATA / "aug2020_cloud_masked_composite.tif") as src:
        arr = src.read().astype(float)
        transform = src.transform
        H, W = src.height, src.width
        crs = src.crs
    points_aoi = gpd.read_file(DATA / "Ward_Ahm.shp")
    inside = geometry_mask(points_aoi.geometry, out_shape=(H, W), transform=transform, invert=True)
    valid = np.isfinite(arr).all(axis=0) & inside

    Xv = arr[:, valid].T
    df = pd.read_csv(SAMPLES)
    tr = df[df["split"] == "train"]
    X = tr[FEATURES].to_numpy(float)
    y = tr["class"].to_numpy(int)
    cart = DecisionTreeClassifier(min_samples_leaf=15, random_state=42).fit(X, y)
    nb = GaussianNB().fit(X, y)
    rf = RandomForestClassifier(n_estimators=100, min_samples_leaf=15, random_state=42, n_jobs=-1).fit(X, y)
    means = np.vstack([X[y == c].mean(0) for c in (0, 1)])
    unit_means = means / np.linalg.norm(means, axis=1, keepdims=True)
    preds = {
        "CART": cart.predict(Xv),
        "MD": np.argmax((Xv / np.linalg.norm(Xv, axis=1, keepdims=True)) @ unit_means.T, axis=1),
        "NB": nb.predict(Xv),
        "RF": rf.predict(Xv),
    }
    water = {k: (v == 0).astype(float) for k, v in preds.items()}
    vote_cols = np.column_stack([water[k] for k in CLASSIFIERS])
    P = vote_cols.mean(axis=1)
    D = np.zeros(len(Xv), dtype=float)
    for i in range(4):
        for j in range(i + 1, 4):
            D += np.abs(vote_cols[:, i] - vote_cols[:, j])
    D /= 6.0
    rf_water = water["RF"]

    # fill raster arrays (NaN outside valid data)
    P_full = np.full((H, W), np.nan)
    D_full = np.full((H, W), np.nan)
    RF_full = np.full((H, W), np.nan)
    P_full[valid] = P
    D_full[valid] = D
    RF_full[valid] = rf_water

    white = np.ones((H, W, 3))

    # Panel A: false colour (R = SWIR1/B6, G = NIR/B5, B = Red/B4), robust stretch
    def stretch(band, lo=2, hi=98):
        v = band[valid]
        a, b = np.percentile(v, [lo, hi])
        return np.clip((band - a) / (b - a), 0, 1)

    rgb = np.stack([
        stretch(arr[5].astype(float)),
        stretch(arr[4].astype(float)),
        stretch(arr[3].astype(float)),
    ], axis=-1)
    rgb[~valid] = 1.0
    save_png(DATA / "map_a_false_colour.png", rgb)

    # Panel B: RF water map
    img_b = white.copy()
    img_b[valid & (RF_full == 0)] = hex2rgb(COL_RF_NONWATER)
    img_b[valid & (RF_full == 1)] = hex2rgb(COL_RF_WATER)
    save_png(DATA / "map_b_rf_water.png", img_b)

    # Panel C: disagreement index D (0, 0.5, 2/3)
    dmax = 2.0 / 3.0
    img_c = white.copy()
    img_c[valid] = colour_ramp(D_full[valid], D_COLOURS, 0, dmax)
    save_png(DATA / "map_c_disagreement_D.png", img_c)

    # Panel D: consensus score P in three classes: 0, 0<P<1, 1
    img_d = white.copy()
    img_d[valid & (P_full == 0)] = hex2rgb(COL_P_DRY)
    img_d[valid & (P_full > 0) & (P_full < 1)] = hex2rgb(COL_P_AMBIG)
    img_d[valid & (P_full == 1)] = hex2rgb(COL_P_UNANIMOUS)
    save_png(DATA / "map_d_consensus_P.png", img_d)

    # Enlarged D views for two high-disagreement regions
    for rname, r in REGIONS.items():
        x0, x1 = r["lon"] - r["half"], r["lon"] + r["half"]
        y0, y1 = r["lat"] - r["half"], r["lat"] + r["half"]
        cols = np.where((transform.c + (np.arange(W) + 0.5) * transform.a >= x0) &
                        (transform.c + (np.arange(W) + 0.5) * transform.a <= x1))[0]
        rows = np.where((transform.f + (np.arange(H) + 0.5) * transform.e >= y0) &
                        (transform.f + (np.arange(H) + 0.5) * transform.e <= y1))[0]
        sub_img = img_c[np.ix_(rows, cols)]
        save_png(DATA / f"zoom_c_{rname}_D.png", sub_img)

    # Save numeric maps (RF_water, D, P) as compressed GeoTIFF
    with rasterio.open(
        DATA / "fig4_class_maps.tif", "w", driver="GTiff", height=H, width=W, count=3,
        dtype="float32", crs=crs, transform=transform, compress="deflate", predictor=2,
        tiled=True, blockxsize=256, blockysize=256, nodata=np.nan,
    ) as dst:
        dst.write(RF_full.astype("float32"), 1)
        dst.write(D_full.astype("float32"), 2)
        dst.write(P_full.astype("float32"), 3)
        dst.descriptions = ("RF_water", "Disagreement_D", "Consensus_P")

    summary = {
        "valid_pixels_aoi": int(valid.sum()),
        "outside_or_cloud_masked_pixels_aoi": int(inside.sum() - valid.sum()),
        "aoi_pixels": int(inside.sum()),
        "water_pixels": {k: int(water[k].sum()) for k in CLASSIFIERS},
        "P_counts": {str(float(k)): int((P == k).sum()) for k in np.unique(P)},
        "D_counts": {str(round(float(k), 4)): int((D == k).sum()) for k in np.unique(D)},
        "regions": REGIONS,
        "colours": {
            "RF_nonwater": COL_RF_NONWATER, "RF_water": COL_RF_WATER,
            "P_dry": COL_P_DRY, "P_ambiguous": COL_P_AMBIG, "P_unanimous": COL_P_UNANIMOUS,
            "D_ramp": D_COLOURS,
        },
        "raster_extent": {
            "lon_min": transform.c, "lon_max": transform.c + W * transform.a,
            "lat_max": transform.f, "lat_min": transform.f + H * transform.e,
        },
    }
    with open(DATA / "fig4_summary.json", "w") as f:
        json.dump(summary, f, indent=2)
    print(json.dumps(summary, indent=2))
    print("P counts:", summary["P_counts"])
    print("D counts:", summary["D_counts"])


if __name__ == "__main__":
    main()
