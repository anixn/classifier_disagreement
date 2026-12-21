"""Issue 11: geographically withheld (spatial-block) validation.

The 300 reference points are grouped into contiguous spatial blocks by k-means
clustering of their projected coordinates (km, fixed seed 42).  Each block is
withheld in turn (~1/5 of the points = the same 20% proportion as the random
split); the remaining points and all of their monthly observations are used to
train the four classifiers, and the withheld block is tested.  Pooled
out-of-fold predictions therefore give one prediction per point (and per
point-month observation) with no reference point appearing in both training
and testing.

Classifier settings reproduce the Google Earth Engine scripts:
  CART : smileCart(minLeafPopulation = 15) -> sklearn DecisionTreeClassifier(min_samples_leaf=15)
  MD   : minimumDistance(cosine, kNearest = 1) -> nearest class mean, cosine distance
  NB   : Gaussian Naive Bayes -> sklearn GaussianNB
  RF   : smileRandomForest(100 trees, minLeafPopulation = 15, seed 42)
         -> sklearn RandomForestClassifier(n_estimators=100, min_samples_leaf=15, random_state=42)

Inputs (01-analysis/data/):
  RECTIFIED_point_split_seed42.csv            (point coordinates, class)
  RECTIFIED_NB_point_month_samples_seed42.csv (point-month feature samples)

Outputs:
  02-outputs/tables/issue11_spatial_block_cv_summary.csv
  02-outputs/tables/issue11_spatial_block_cv_folds.csv
  02-outputs/tables/issue11_spatial_block_cv_blocks.csv
  01-analysis/data/RECTIFIED_point_spatial_blocks_seed42.csv
"""

from __future__ import annotations

import json
import os

import numpy as np
import pandas as pd
from scipy.spatial import cKDTree
from sklearn.cluster import KMeans
from sklearn.ensemble import RandomForestClassifier
from sklearn.naive_bayes import GaussianNB
from sklearn.tree import DecisionTreeClassifier

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
GEE_DIR = os.path.join(ROOT, "01-analysis", "data")
OUT_TABLES = os.path.join(ROOT, "02-outputs", "tables")

FEATURES = ["SR_B2", "SR_B3", "SR_B4", "SR_B5", "SR_B6", "SR_B7", "NDWI", "MNDWI"]
CLASSIFIERS = ["CART", "MD", "NB", "RF"]
K_PRIMARY = 5
N_BOOT = 2000
RNG_SEED = 12345


def load_points():
    pts = pd.read_csv(os.path.join(GEE_DIR, "RECTIFIED_point_split_seed42.csv"))
    coords = pts[".geo"].apply(lambda s: json.loads(s)["coordinates"])
    lon = coords.str[0].to_numpy(float)
    lat = coords.str[1].to_numpy(float)
    lat0 = lat.mean()
    pts["lon"] = lon
    pts["lat"] = lat
    pts["x_km"] = (lon - lon.min()) * 111.32 * np.cos(np.radians(lat0))
    pts["y_km"] = (lat - lat.min()) * 110.57
    return pts


def load_samples():
    df = pd.read_csv(os.path.join(GEE_DIR, "RECTIFIED_NB_point_month_samples_seed42.csv"))
    return df


def assign_blocks(pts, k, seed=42):
    km = KMeans(n_clusters=k, random_state=seed, n_init=50)
    labels = km.fit_predict(pts[["x_km", "y_km"]].to_numpy())
    return labels


def fit_predict(name, Xtr, ytr, Xte):
    if name == "CART":
        model = DecisionTreeClassifier(min_samples_leaf=15, random_state=42)
        model.fit(Xtr, ytr)
        return model.predict(Xte)
    if name == "NB":
        model = GaussianNB()
        model.fit(Xtr, ytr)
        return model.predict(Xte)
    if name == "RF":
        model = RandomForestClassifier(
            n_estimators=100, min_samples_leaf=15, random_state=42, n_jobs=-1
        )
        model.fit(Xtr, ytr)
        return model.predict(Xte)
    if name == "MD":
        means = np.vstack([Xtr[ytr == c].mean(axis=0) for c in (0, 1)])
        xnorm = Xte / np.linalg.norm(Xte, axis=1, keepdims=True)
        mnorm = means / np.linalg.norm(means, axis=1, keepdims=True)
        return np.argmin(1.0 - xnorm @ mnorm.T, axis=1)
    raise ValueError(name)


def confusion(actual, predicted):
    cm = np.zeros((2, 2), dtype=float)
    for i, a in enumerate((0, 1)):
        for j, p in enumerate((0, 1)):
            cm[i, j] = np.sum((actual == a) & (predicted == p))
    return cm


def metrics(cm):
    n = cm.sum()
    oa = np.trace(cm) / n if n else np.nan
    row = cm.sum(axis=1)
    col = cm.sum(axis=0)
    pa = np.divide(np.diag(cm), row, out=np.zeros_like(row), where=row > 0)
    ua = np.divide(np.diag(cm), col, out=np.zeros_like(col), where=col > 0)
    f1 = np.divide(2 * pa * ua, pa + ua, out=np.zeros_like(pa), where=(pa + ua) > 0)
    pe = np.sum(row * col) / (n * n) if n else np.nan
    kappa = (oa - pe) / (1 - pe) if n and (1 - pe) != 0 else np.nan
    return {
        "n": int(n),
        "OA": oa,
        "Kappa": kappa,
        "PA_water": pa[0],
        "PA_nonwater": pa[1],
        "UA_water": ua[0],
        "UA_nonwater": ua[1],
        "F1_water": f1[0],
        "F1_nonwater": f1[1],
    }


def wilson(k, n, z=1.959963984540054):
    if n == 0:
        return np.nan, np.nan
    p = k / n
    denom = 1 + z * z / n
    centre = (p + z * z / (2 * n)) / denom
    half = z * np.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / denom
    return max(0.0, centre - half), min(1.0, centre + half)


def cluster_bootstrap_ci(df, rng):
    pids = df["pid"].unique()
    groups = {pid: g for pid, g in df.groupby("pid")}
    names = ["OA", "Kappa", "PA_water", "PA_nonwater", "UA_water", "UA_nonwater", "F1_water", "F1_nonwater"]
    vals = {k: [] for k in names}
    for _ in range(N_BOOT):
        chosen = rng.choice(pids, size=len(pids), replace=True)
        boot = pd.concat([groups[p] for p in chosen], ignore_index=True)
        m = metrics(confusion(boot["class"].to_numpy(), boot["pred"].to_numpy()))
        for k in names:
            vals[k].append(m[k])
    return {k: (float(np.nanpercentile(v, 2.5)), float(np.nanpercentile(v, 97.5))) for k, v in vals.items()}


def point_majority(df):
    rows = []
    for pid, g in df.groupby("pid"):
        actual = int(g["class"].iloc[0])
        pred = 0 if (g["pred"] == 0).mean() >= 0.5 else 1
        rows.append({"pid": pid, "class": actual, "pred": pred})
    return pd.DataFrame(rows)


def run_grouped_cv(samples, pts, labels, point_filter=None, return_preds=False):
    """Leave-one-block-out CV.

    point_filter: optional dict fold_block -> set of training pids to exclude
    (used for the buffer sensitivity analysis).
    """
    work = samples.merge(pts[["pid", "x_km", "y_km"]], on="pid", how="left")
    work["block"] = work["pid"].map(dict(zip(pts["pid"], labels)))
    class_by_pid = pts.set_index("pid")["class"]
    fold_rows = []
    all_pred = []
    for fold in sorted(np.unique(labels)):
        test_pids = set(pts.loc[labels == fold, "pid"])
        train_pids = set(pts.loc[labels != fold, "pid"])
        if point_filter and fold in point_filter:
            train_pids -= point_filter[fold]
        train = samples[samples["pid"].isin(train_pids)]
        test = samples[samples["pid"].isin(test_pids)]
        Xtr = train[FEATURES].to_numpy(float)
        ytr = train["class"].to_numpy(int)
        Xte = test[FEATURES].to_numpy(float)
        yte = test["class"].to_numpy(int)
        fold_out = test[["pid", "year", "month", "class"]].copy()
        for name in CLASSIFIERS:
            pred = fit_predict(name, Xtr, ytr, Xte)
            fold_out[f"pred_{name}"] = pred
            cm = confusion(yte, pred)
            m = metrics(cm)
            row = {
                "classifier": name,
                "fold": int(fold),
                "train_points": len(train_pids),
                "train_samples": len(train),
                "test_points": len(test_pids),
                "test_samples": len(test),
                "test_water_points": int((class_by_pid.loc[list(test_pids)] == 0).sum()),
            }
            row.update({f"fold_{k}": v for k, v in m.items()})
            fold_rows.append(row)
        all_pred.append(fold_out)
    preds = pd.concat(all_pred, ignore_index=True)
    if return_preds:
        return preds, pd.DataFrame(fold_rows)
    return pd.DataFrame(fold_rows)


def summarize(preds, name, rng):
    df = preds[["pid", "class", f"pred_{name}"]].rename(columns={f"pred_{name}": "pred"})
    df["class"] = df["class"].astype(int)
    df["pred"] = df["pred"].astype(int)
    cm_pm = confusion(df["class"].to_numpy(), df["pred"].to_numpy())
    pm = metrics(cm_pm)
    ci = cluster_bootstrap_ci(df, rng)
    row_pm = {"classifier": name, "level": "point-month", "validation": "spatial-block",
              "TP": int(cm_pm[0, 0]), "FN": int(cm_pm[0, 1]), "FP": int(cm_pm[1, 0]), "TN": int(cm_pm[1, 1]),
              **{k: pm[k] for k in ["n", "OA", "Kappa", "PA_water", "PA_nonwater", "UA_water", "UA_nonwater", "F1_water", "F1_nonwater"]}}
    for k in ["OA", "Kappa", "PA_water", "UA_water", "F1_water"]:
        row_pm[f"{k}_lo95"], row_pm[f"{k}_hi95"] = ci[k]

    maj = point_majority(df)
    cm_pl = confusion(maj["class"].to_numpy(), maj["pred"].to_numpy())
    pl = metrics(cm_pl)
    row_pl = {"classifier": name, "level": "point-majority", "validation": "spatial-block",
              "TP": int(cm_pl[0, 0]), "FN": int(cm_pl[0, 1]), "FP": int(cm_pl[1, 0]), "TN": int(cm_pl[1, 1]),
              **{k: pl[k] for k in ["n", "OA", "Kappa", "PA_water", "PA_nonwater", "UA_water", "UA_nonwater", "F1_water", "F1_nonwater"]}}
    lo, hi = wilson(cm_pl[0, 0] + cm_pl[1, 1], cm_pl.sum())
    row_pl["OA_lo95"], row_pl["OA_hi95"] = lo, hi
    return row_pm, row_pl, cm_pm, cm_pl


def main():
    os.makedirs(OUT_TABLES, exist_ok=True)
    pts = load_points()
    samples = load_samples()
    rng = np.random.default_rng(RNG_SEED)

    # primary K = 5 blocks
    labels5 = assign_blocks(pts, K_PRIMARY)
    pts_out = pts.copy()
    pts_out["spatial_block"] = labels5
    pts_out[["pid", "class", "split", "lon", "lat", "x_km", "y_km", "spatial_block"]].to_csv(
        os.path.join(GEE_DIR, "RECTIFIED_point_spatial_blocks_seed42.csv"), index=False
    )

    block_rows = []
    for b in sorted(np.unique(labels5)):
        m = labels5 == b
        block_rows.append({
            "block": int(b), "n_points": int(m.sum()),
            "n_water": int((pts.loc[m, "class"] == 0).sum()),
            "n_nonwater": int((pts.loc[m, "class"] == 1).sum()),
            "lon_min": pts.loc[m, "lon"].min(), "lon_max": pts.loc[m, "lon"].max(),
            "lat_min": pts.loc[m, "lat"].min(), "lat_max": pts.loc[m, "lat"].max(),
        })
    blocks_df = pd.DataFrame(block_rows)
    blocks_df.to_csv(os.path.join(OUT_TABLES, "issue11_spatial_block_cv_blocks.csv"), index=False)
    print("Spatial blocks (k = %d)" % K_PRIMARY)
    print(blocks_df.to_string(index=False))

    # distance of each point to nearest point outside its own block
    print("\nDistance to nearest training point when the block is withheld:")
    dist_rows = []
    xy = pts[["x_km", "y_km"]].to_numpy()
    for b in sorted(np.unique(labels5)):
        te = np.where(labels5 == b)[0]
        tr = np.where(labels5 != b)[0]
        tree = cKDTree(xy[tr])
        d, _ = tree.query(xy[te], k=1)
        dist_rows.append({"block": int(b), "min_km": d.min(), "median_km": float(np.median(d)), "max_km": d.max()})
    dist_df = pd.DataFrame(dist_rows)
    print(dist_df.to_string(index=False))

    preds, folds = run_grouped_cv(samples, pts, labels5, return_preds=True)
    preds.to_csv(os.path.join(GEE_DIR, "RECTIFIED_spatial_block_cv_predictions_seed42.csv"), index=False)
    folds.to_csv(os.path.join(OUT_TABLES, "issue11_spatial_block_cv_folds.csv"), index=False)

    summary_rows = []
    print("\nPrimary spatial-block CV (k = %d), pooled out-of-fold predictions:" % K_PRIMARY)
    for name in CLASSIFIERS:
        row_pm, row_pl, cm_pm, cm_pl = summarize(preds, name, rng)
        summary_rows.extend([row_pm, row_pl])
        print(f"{name}: point-month OA={row_pm['OA']*100:.2f}% Kappa={row_pm['Kappa']:.3f} "
              f"water PA={row_pm['PA_water']*100:.2f} UA={row_pm['UA_water']*100:.2f} "
              f"| point majority OA={row_pl['OA']*100:.2f}% Kappa={row_pl['Kappa']:.3f} "
              f"CM_pl={cm_pl.astype(int).tolist()}")
        print("   fold OA range: %.2f%% - %.2f%%" % (folds.loc[folds.classifier == name, "fold_OA"].min() * 100,
                                                    folds.loc[folds.classifier == name, "fold_OA"].max() * 100))
    pd.DataFrame(summary_rows).to_csv(os.path.join(OUT_TABLES, "issue11_spatial_block_cv_summary.csv"), index=False)

    # sensitivity 1: number of spatial blocks
    print("\nSensitivity to number of spatial blocks (pooled point-month OA / Kappa):")
    k_rows = []
    for k in [4, 5, 6, 8, 10]:
        lab = assign_blocks(pts, k)
        pr, _ = run_grouped_cv(samples, pts, lab, return_preds=True)
        for name in CLASSIFIERS:
            df = pr[["class", f"pred_{name}"]].rename(columns={f"pred_{name}": "pred"})
            m = metrics(confusion(df["class"].to_numpy(), df["pred"].to_numpy()))
            k_rows.append({"k_blocks": k, "classifier": name, "point_month_OA": m["OA"], "point_month_Kappa": m["Kappa"]})
    k_df = pd.DataFrame(k_rows)
    print(k_df.pivot(index="k_blocks", columns="classifier", values="point_month_OA").round(4).to_string())
    k_df.to_csv(os.path.join(OUT_TABLES, "issue11_spatial_block_cv_k_sensitivity.csv"), index=False)

    # sensitivity 2: exclusion buffer around withheld block (k = 5)
    for buf_km in [0.5, 1.0]:
        filt = {}
        for b in sorted(np.unique(labels5)):
            tree = cKDTree(xy[labels5 == b])
            other = pts[labels5 != b]
            d, _ = tree.query(other[["x_km", "y_km"]].to_numpy(), k=1)
            filt[b] = set(other.loc[d < buf_km, "pid"])
        pr, _ = run_grouped_cv(samples, pts, labels5, point_filter=filt, return_preds=True)
        print(f"\nExclusion buffer {buf_km} km around withheld block (k = {K_PRIMARY}):")
        rows = []
        for name in CLASSIFIERS:
            df = pr[["class", f"pred_{name}"]].rename(columns={f"pred_{name}": "pred"})
            m = metrics(confusion(df["class"].to_numpy(), df["pred"].to_numpy()))
            rows.append({"buffer_km": buf_km, "classifier": name, "point_month_OA": m["OA"], "point_month_Kappa": m["Kappa"]})
            print(f"  {name}: OA={m['OA']*100:.2f}% Kappa={m['Kappa']:.3f}")
        out = pd.DataFrame(rows)
        out.to_csv(os.path.join(OUT_TABLES, f"issue11_spatial_block_cv_buffer_{buf_km}km.csv"), index=False)


if __name__ == "__main__":
    main()
