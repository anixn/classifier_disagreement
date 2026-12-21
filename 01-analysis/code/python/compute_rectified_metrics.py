"""Compute Issue 10 accuracy metrics from the rectified GEE test-prediction exports.

Expected inputs in 01-analysis/data/:
    RECTIFIED_<CLF>_test_predictions_seed<SEED>.csv
Columns: pid, class, classification, year, month
    class: 0 = water, 1 = non-water
    classification: predicted 0 = water, 1 = non-water

Outputs:
    rectified_metrics_summary.csv
    rectified_point_level_confusion_matrices.csv

Metrics reported for each classifier:
  - Point-month level (n = test point-months, clustered by test point):
    confusion matrix, OA, Kappa, PA (recall), UA (precision), F1 per class,
    and 95% CIs by cluster bootstrap over the 60 held-out points.
  - Point level (n = 60 held-out points; majority vote over months):
    confusion matrix, OA, Kappa, PA, UA, F1, Wilson 95% CIs for proportions.
"""

from __future__ import annotations

import glob
import os
import re
from typing import Dict, Tuple

import numpy as np
import pandas as pd

WATER = 0
NONWATER = 1
CLASSES = [WATER, NONWATER]
N_BOOT = 2000


def confusion_matrix(actual: np.ndarray, predicted: np.ndarray, labels=CLASSES) -> np.ndarray:
    cm = np.zeros((len(labels), len(labels)), dtype=float)
    for i, a in enumerate(labels):
        for j, p in enumerate(labels):
            cm[i, j] = np.sum((actual == a) & (predicted == p))
    return cm


def metrics_from_cm(cm: np.ndarray) -> Dict[str, float]:
    n = cm.sum()
    oa = np.trace(cm) / n if n else np.nan
    row = cm.sum(axis=1)
    col = cm.sum(axis=0)
    pa = np.divide(np.diag(cm), row, out=np.zeros_like(row, dtype=float), where=row > 0)
    ua = np.divide(np.diag(cm), col, out=np.zeros_like(col, dtype=float), where=col > 0)
    f1 = np.divide(2 * pa * ua, pa + ua, out=np.zeros_like(pa, dtype=float), where=(pa + ua) > 0)
    # Cohen's kappa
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


def cluster_bootstrap_ci(df: pd.DataFrame, rng: np.random.Generator) -> Dict[str, Tuple[float, float]]:
    pids = df["pid"].unique()
    point_groups = {pid: g for pid, g in df.groupby("pid")}
    metric_names = ["OA", "Kappa", "PA_water", "PA_nonwater", "UA_water", "UA_nonwater", "F1_water", "F1_nonwater"]
    samples = {k: [] for k in metric_names}
    for _ in range(N_BOOT):
        chosen = rng.choice(pids, size=len(pids), replace=True)
        boot = pd.concat([point_groups[p] for p in chosen], ignore_index=True)
        m = metrics_from_cm(confusion_matrix(boot["class"].to_numpy(), boot["classification"].to_numpy()))
        for k in metric_names:
            samples[k].append(m[k])
    ci = {}
    for k in metric_names:
        arr = np.asarray(samples[k], dtype=float)
        ci[k] = (float(np.nanpercentile(arr, 2.5)), float(np.nanpercentile(arr, 97.5)))
    return ci


def wilson_interval(k: float, n: float, z: float = 1.959963984540054) -> Tuple[float, float]:
    if n == 0:
        return (np.nan, np.nan)
    p = k / n
    denom = 1 + z * z / n
    centre = (p + z * z / (2 * n)) / denom
    half = z * np.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / denom
    return (max(0.0, centre - half), min(1.0, centre + half))


def point_level(df: pd.DataFrame) -> pd.DataFrame:
    rows = []
    for pid, g in df.groupby("pid"):
        actual = int(g["class"].iloc[0])
        # majority vote: predicted water if at least half of monthly observations are water
        pred = WATER if (g["classification"] == WATER).mean() >= 0.5 else NONWATER
        rows.append({"pid": pid, "class": actual, "classification": pred})
    return pd.DataFrame(rows)


def main() -> None:
    folder = os.path.dirname(os.path.abspath(__file__))
    data_dir = os.path.normpath(os.path.join(folder, "..", "..", "data"))
    search_dirs = [data_dir]
    files = []
    for search_dir in search_dirs:
        files.extend(glob.glob(os.path.join(search_dir, "RECTIFIED_*_test_predictions_seed*.csv")))
    files = sorted(files)
    if not files:
        raise SystemExit(f"No RECTIFIED_*_test_predictions_seed*.csv files found in {search_dirs}")

    rng = np.random.default_rng(12345)
    summary_rows = []
    point_cm_rows = []

    for path in files:
        m = re.search(r"RECTIFIED_([A-Za-z]+)_test_predictions_seed(\d+)\.csv", os.path.basename(path))
        name = m.group(1) if m else os.path.basename(path)
        seed = m.group(2) if m else ""
        df = pd.read_csv(path)
        df = df.rename(columns={c: c.strip().lower() for c in df.columns})
        for col in ["pid", "class", "classification"]:
            df[col] = pd.to_numeric(df[col], errors="coerce")
        df = df.dropna(subset=["pid", "class", "classification"]).copy()
        df[["pid", "class", "classification"]] = df[["pid", "class", "classification"]].astype(int)

        cm = confusion_matrix(df["class"].to_numpy(), df["classification"].to_numpy())
        met = metrics_from_cm(cm)
        ci = cluster_bootstrap_ci(df, rng)

        row = {"classifier": name, "seed": seed, "level": "point-month"}
        row.update(met)
        for k, (lo, hi) in ci.items():
            row[f"{k}_lo95"] = lo
            row[f"{k}_hi95"] = hi
        summary_rows.append(row)

        pl = point_level(df)
        cm_pl = confusion_matrix(pl["class"].to_numpy(), pl["classification"].to_numpy())
        met_pl = metrics_from_cm(cm_pl)
        row_pl = {"classifier": name, "seed": seed, "level": "point (majority vote)"}
        row_pl.update(met_pl)
        n = cm_pl.sum()
        # Wilson CIs for OA and class-wise PA/UA
        oa_lo, oa_hi = wilson_interval(np.trace(cm_pl), n)
        row_pl["OA_lo95"], row_pl["OA_hi95"] = oa_lo, oa_hi
        for cls_name, idx in [("water", 0), ("nonwater", 1)]:
            pa_lo, pa_hi = wilson_interval(cm_pl[idx, idx], cm_pl[idx, :].sum())
            ua_lo, ua_hi = wilson_interval(cm_pl[idx, idx], cm_pl[:, idx].sum())
            row_pl[f"PA_{cls_name}_lo95"], row_pl[f"PA_{cls_name}_hi95"] = pa_lo, pa_hi
            row_pl[f"UA_{cls_name}_lo95"], row_pl[f"UA_{cls_name}_hi95"] = ua_lo, ua_hi
        summary_rows.append(row_pl)

        for level, cmx in [("point-month", cm), ("point_majority", cm_pl)]:
            point_cm_rows.append({
                "classifier": name,
                "seed": seed,
                "level": level,
                "TP_water": int(cmx[0, 0]),
                "FN_water_as_nonwater": int(cmx[0, 1]),
                "FP_nonwater_as_water": int(cmx[1, 0]),
                "TN_nonwater": int(cmx[1, 1]),
                "n": int(cmx.sum()),
            })

    # Print results only; no intermediate CSV files are written.
    print(pd.DataFrame(summary_rows)[["classifier", "level", "n", "OA", "OA_lo95", "OA_hi95", "Kappa"]].to_string(index=False))
    print(pd.DataFrame(point_cm_rows).to_string(index=False))


if __name__ == "__main__":
    main()
