"""Fit the final Gaussian Naive Bayes model and reproduce its test outputs.

Reads the exported point-month samples (01-analysis/data/) and fits a
Gaussian Naive Bayes model on signed continuous features using the seed-42
training split. This reproduces the Google Earth Engine Gaussian NB parameters
and writes:

  01-analysis/data/RECTIFIED_NB_test_predictions_seed42.csv
  01-analysis/data/RECTIFIED_NB_metrics_seed42.csv

The fitted per-class means, variances and priors are the constants used in
01-analysis/code/gee/03_gaussian_nb_monthly.js and
01-analysis/code/gee/05_gaussian_nb_extra.js.
"""

from __future__ import annotations

import os

import numpy as np
import pandas as pd
from sklearn.naive_bayes import GaussianNB

FEATURES = ["SR_B2", "SR_B3", "SR_B4", "SR_B5", "SR_B6", "SR_B7", "NDWI", "MNDWI"]


def main() -> None:
    here = os.path.dirname(os.path.abspath(__file__))
    data_dir = os.path.normpath(os.path.join(here, "..", "..", "data"))

    samples = pd.read_csv(os.path.join(data_dir, "RECTIFIED_NB_point_month_samples_seed42.csv"))
    train = samples[samples["split"] == "train"]
    test = samples[samples["split"] == "test"].copy()

    model = GaussianNB().fit(train[FEATURES], train["class"])
    test["classification"] = model.predict(test[FEATURES])

    pred_out = test[["pid", "class", "classification", "year", "month"]].copy()
    for col in ["pid", "class", "classification", "year", "month"]:
        pred_out[col] = pred_out[col].astype(int)
    pred_out.to_csv(
        os.path.join(data_dir, "RECTIFIED_NB_test_predictions_seed42.csv"),
        index=False,
    )

    actual = test["class"].to_numpy(int)
    pred = test["classification"].to_numpy(int)
    cm = np.array([[np.sum((actual == a) & (pred == p)) for p in (0, 1)] for a in (0, 1)], dtype=float)
    n = cm.sum()
    oa = np.trace(cm) / n
    row = cm.sum(axis=1)
    col = cm.sum(axis=0)
    pe = np.sum(row * col) / (n * n)
    kappa = (oa - pe) / (1.0 - pe)

    n_points_train = train["pid"].nunique()
    n_points_test = test["pid"].nunique()
    metrics = pd.DataFrame([{
        "system:index": 0,
        "Kappa": kappa,
        "OA": oa,
        "classifier": "NB",
        "seed": 42,
        "test_points": n_points_test,
        "test_samples": len(test),
        "train_points": n_points_train,
        "train_samples": len(train),
        ".geo": '{"type":"MultiPoint","coordinates":[]}',
    }])
    metrics.to_csv(os.path.join(data_dir, "RECTIFIED_NB_metrics_seed42.csv"), index=False)

    print("Gaussian NB fitted on", len(train), "training point-month rows")
    print("Class priors:", model.class_prior_)
    print("Confusion matrix (rows actual, cols predicted):\n", cm.astype(int))
    print(f"OA = {oa:.6f}, Kappa = {kappa:.6f}")


if __name__ == "__main__":
    main()
