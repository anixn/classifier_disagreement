"""Prepare data for Figure 3 (decision-boundary geometry).

This is the adapted version of the old Figure B script
(01-analysis/Step05_Dig.Rmd in 202610_OldData.zip). Unlike the old script,
here the decision boundaries are evaluated directly from the trained seed-42
classifiers on a diagnostic (NDWI, MNDWI) plane slice (no 2-D GAM smoothing);
observed density contours and classified-water pixels are computed from the
cloud-masked August 2020 Landsat-8 monthly composite.

Inputs (all relative to the project root):
  02-outputs/figures/Figure03_decision_geometry/fig3_data/aug2020_cloud_masked_composite.tif
  02-outputs/figures/Figure03_decision_geometry/fig3_data/Ward_Ahm.shp
  202609_Code_Rectified/GEE_rectified/RECTIFIED_NB_point_month_samples_seed42.csv

Outputs (02-outputs/figures/Figure03_decision_geometry/fig3_data/):
  observed_density_contours.csv
  score_grids.csv
  decision_boundaries.csv
  water_points_sample.csv
  slice_parameters.csv
  fig3_summary.json

The cloud-masked composite was fetched from Google Earth Engine by
fig3_data/fetch_aug2020_cloud_masked_composite.py using the same Landsat-8
Collection 2 L2 cloud mask and monthly median as the rectified analysis.
"""

from __future__ import annotations

import json
import os
from pathlib import Path

import geopandas as gpd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import rasterio
from rasterio.features import geometry_mask
from scipy.ndimage import gaussian_filter
from sklearn.ensemble import RandomForestClassifier
from sklearn.naive_bayes import GaussianNB
from sklearn.tree import DecisionTreeClassifier

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
DATA = HERE / "fig3_data"
SAMPLES = ROOT / "202609_Code_Rectified" / "GEE_rectified" / "RECTIFIED_NB_point_month_samples_seed42.csv"
FEATURES = ["SR_B2", "SR_B3", "SR_B4", "SR_B5", "SR_B6", "SR_B7", "NDWI", "MNDWI"]
CLASSIFIERS = ["CART", "MD", "NB", "RF"]
XLIM = (-0.68, 0.16)
YLIM = (-0.48, 0.38)
N_WATER_SAMPLE = 1500
RNG = np.random.default_rng(42)


def load_observed_pixels():
    with rasterio.open(DATA / "aug2020_cloud_masked_composite.tif") as src:
        arr = src.read()
        transform = src.transform
        shape = (src.height, src.width)
    aoi = gpd.read_file(DATA / "Ward_Ahm.shp")
    inside = geometry_mask(aoi.geometry, out_shape=shape, transform=transform, invert=True)
    valid = np.isfinite(arr).all(axis=0) & inside
    X = arr.reshape(8, -1).T[valid.reshape(-1)].astype(float)
    return X, int(valid.sum())


def fit_classifiers():
    df = pd.read_csv(SAMPLES)
    train = df[df["split"] == "train"]
    X = train[FEATURES].to_numpy(float)
    y = train["class"].to_numpy(int)
    models = {
        "CART": DecisionTreeClassifier(min_samples_leaf=15, random_state=42).fit(X, y),
        "NB": GaussianNB().fit(X, y),
        "RF": RandomForestClassifier(
            n_estimators=100, min_samples_leaf=15, random_state=42, n_jobs=-1
        ).fit(X, y),
    }
    means = np.vstack([X[y == c].mean(axis=0) for c in (0, 1)])
    models["_means"] = means
    models["_unit_means"] = means / np.linalg.norm(means, axis=1, keepdims=True)
    return models


def predict_classes(models, Z):
    pred = {
        "CART": models["CART"].predict(Z),
        "NB": models["NB"].predict(Z),
        "RF": models["RF"].predict(Z),
        "MD": np.argmax(
            (Z / np.linalg.norm(Z, axis=1, keepdims=True)) @ models["_unit_means"].T,
            axis=1,
        ),
    }
    return pred


def boundary_score(models, name, Z):
    """Positive = water side; zero is the decision boundary."""
    if name == "CART":
        return models["CART"].predict_proba(Z)[:, 0] - 0.5
    if name == "NB":
        return models["NB"].predict_proba(Z)[:, 0] - 0.5
    if name == "RF":
        return models["RF"].predict_proba(Z)[:, 0] - 0.5
    if name == "MD":
        sim = (Z / np.linalg.norm(Z, axis=1, keepdims=True)) @ models["_unit_means"].T
        return sim[:, 0] - sim[:, 1]
    raise ValueError(name)


def extract_contours(XX, YY, Z, levels):
    fig = plt.figure()
    cs = plt.contour(XX, YY, Z, levels=levels)
    out = []
    for li, level in enumerate(levels):
        segs = cs.allsegs[li] if hasattr(cs, "allsegs") else cs.collections[li].get_paths()
        seg_id = 0
        for seg in segs:
            seg = np.asarray(seg[0] if hasattr(seg, "vertices") else seg, dtype=float)
            if len(seg) < 2:
                continue
            out.append(pd.DataFrame({
                "level": float(level),
                "segment": seg_id,
                "order": np.arange(len(seg)),
                "ndwi": seg[:, 0],
                "mndwi": seg[:, 1],
            }))
            seg_id += 1
    plt.close(fig)
    return pd.concat(out, ignore_index=True) if out else pd.DataFrame()


def main():
    Xv, n_valid = load_observed_pixels()
    models = fit_classifiers()
    preds = predict_classes(models, Xv)
    water_flag = {k: (v == 0) for k, v in preds.items()}

    # Class-conditional band means from the August 2020 composite, using the
    # consensus score P >= 0.5 (at least two of the four classifiers vote water).
    votes = sum(water_flag[k].astype(int) for k in CLASSIFIERS)
    consensus_water = votes >= 2
    Bw = Xv[consensus_water, :6].mean(axis=0)
    Bn = Xv[~consensus_water, :6].mean(axis=0)
    w = models["_unit_means"][0] - models["_unit_means"][1]
    denom = w[:6] @ (Bw - Bn)
    t = float((w[:6] @ Bw) / denom) if denom != 0 else np.nan
    base = (1.0 - t) * Bw + t * Bn

    # Dense grid on the diagnostic index plane for boundary extraction.
    ndwi = np.linspace(XLIM[0], XLIM[1], 401)
    mndwi = np.linspace(YLIM[0], YLIM[1], 401)
    XX, YY = np.meshgrid(ndwi, mndwi)
    grid = np.column_stack([XX.ravel(), YY.ravel()])
    Z = np.column_stack([np.tile(base, (len(grid), 1)), grid])

    # Decision boundaries (contour at zero / half-probability) from actual models.
    boundary_rows = []
    for name in CLASSIFIERS:
        score = boundary_score(models, name, Z).reshape(XX.shape)
        c = extract_contours(XX, YY, score, [0.0])
        c["classifier"] = name
        boundary_rows.append(c)
    boundary_df = pd.concat(boundary_rows, ignore_index=True)[
        ["classifier", "level", "segment", "order", "ndwi", "mndwi"]
    ]
    boundary_df.to_csv(DATA / "decision_boundaries.csv", index=False)

    # Observed pixel-density contours (all valid cloud-free August 2020 pixels).
    xedges = np.linspace(XLIM[0], XLIM[1], 161)
    yedges = np.linspace(YLIM[0], YLIM[1], 141)
    H, xe, ye = np.histogram2d(Xv[:, 6], Xv[:, 7], bins=[xedges, yedges])
    H = gaussian_filter(H, sigma=1.25)
    xc = 0.5 * (xe[:-1] + xe[1:])
    yc = 0.5 * (ye[:-1] + ye[1:])
    dlevels = np.max(H) * np.array([0.03, 0.08, 0.16, 0.30, 0.50])
    dens_df = extract_contours(xc, yc, H.T, dlevels)
    dens_df["level_rel"] = dens_df["level"] / np.max(H)
    dens_df.to_csv(DATA / "observed_density_contours.csv", index=False)

    # Continuous 0-1 water score on the same slice, for gradient background.
    # CART/NB/RF: predicted probability of water. MD: cosine similarity margin
    # (water minus non-water) linearly rescaled to 0-1 so 0.5 is the boundary.
    ndwi_s = np.linspace(XLIM[0], XLIM[1], 201)
    mndwi_s = np.linspace(YLIM[0], YLIM[1], 201)
    XXs, YYs = np.meshgrid(ndwi_s, mndwi_s)
    gs = np.column_stack([XXs.ravel(), YYs.ravel()])
    Zs = np.column_stack([np.tile(base, (len(gs), 1)), gs])
    sim = (Zs / np.linalg.norm(Zs, axis=1, keepdims=True)) @ models["_unit_means"].T
    raw_md = sim[:, 0] - sim[:, 1]
    md_scale = float(np.max(np.abs(raw_md)))
    scores = {
        "CART": models["CART"].predict_proba(Zs)[:, 0],
        "MD": 0.5 + 0.5 * raw_md / md_scale,
        "NB": models["NB"].predict_proba(Zs)[:, 0],
        "RF": models["RF"].predict_proba(Zs)[:, 0],
    }
    score_rows = []
    for name in CLASSIFIERS:
        score_rows.append(pd.DataFrame({
            "classifier": name,
            "ndwi": gs[:, 0],
            "mndwi": gs[:, 1],
            "score": scores[name],
        }))
    pd.concat(score_rows, ignore_index=True).to_csv(DATA / "score_grids.csv", index=False)

    # Blue points: random subsample of pixels classified water by each model.
    point_rows = []
    counts = {}
    for name in CLASSIFIERS:
        idx = np.where(water_flag[name])[0]
        counts[name] = int(len(idx))
        take = RNG.choice(idx, size=min(N_WATER_SAMPLE, len(idx)), replace=False)
        point_rows.append(pd.DataFrame({
            "classifier": name,
            "ndwi": Xv[take, 6],
            "mndwi": Xv[take, 7],
        }))
    pd.concat(point_rows, ignore_index=True).to_csv(DATA / "water_points_sample.csv", index=False)

    # Parameters and summary for reproducibility.
    params = pd.DataFrame({
        "band": FEATURES[:6],
        "fixed_value": base,
    })
    params.loc[len(params)] = ["t_along_water_to_nonwater_class_mean_segment", t]
    params.loc[len(params)] = ["consensus_water_fraction", float(consensus_water.mean())]
    params.to_csv(DATA / "slice_parameters.csv", index=False)

    summary = {
        "valid_pixels_aoi": n_valid,
        "consensus_water_pixels": int(consensus_water.sum()),
        "slice_t": t,
        "slice_bands_B2_to_B7": [float(x) for x in base],
        "md_score_scale": md_scale,
        "water_pixels": counts,
    }
    with open(DATA / "fig3_summary.json", "w") as f:
        json.dump(summary, f, indent=2)
    print(json.dumps(summary, indent=2))
    for name in CLASSIFIERS:
        print(name, "water area ha (~0.08245 ha/pixel):", round(counts[name] * 0.08245, 1))


if __name__ == "__main__":
    main()
