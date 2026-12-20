# Figure S2: Bland-Altman plots for all six classifier pairs
#
# Base script: old Step03_Hypothesis_Test.rmd, section
# "Hypothesis 4: Classifiers agree on water area estimates: Bland-Altman Plot"
# (from 202610_OldData.zip; copy saved in figS2_data/legacy_Step03_Hypothesis_Test.rmd).
# Adapted to use the current seed-42 monthly water-area series and to write
# the Bland-Altman points and statistics used by the plotting script.
#
# Inputs:
#   202609_Code_Rectified/GEE_rectified/GEE_climate_monthly.csv
#   202609_Code_Rectified/GEE_rectified/RECTIFIED_WA_<CLF>_seed42.csv
#
# Outputs in figS2_data/:
#   bland_altman_points.csv    one row per month and classifier pair
#   bland_altman_stats.csv     bias, 95% CI, limits of agreement and trend stats
#   water_area_monthly_seed42.csv  combined monthly series (135 valid months)
#   figS2_summary.json         metadata
#   legacy_Step03_Hypothesis_Test.rmd  old base code (provenance)

from __future__ import annotations

import json
import shutil
from pathlib import Path

import numpy as np
import pandas as pd
from scipy import stats

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
SRC = ROOT / "202609_Code_Rectified" / "GEE_rectified"
DATA = HERE / "figS2_data"
DATA.mkdir(parents=True, exist_ok=True)

CLFS = ["CART", "MD", "NB", "RF"]
PAIRS = [("CART", "MD"), ("CART", "NB"), ("CART", "RF"),
         ("MD", "NB"), ("MD", "RF"), ("NB", "RF")]

base = pd.read_csv(SRC / "GEE_climate_monthly.csv")[["year", "month"]]
dat = base.copy()
for clf in CLFS:
    d = pd.read_csv(SRC / f"RECTIFIED_WA_{clf}_seed42.csv")
    d = d[["year", "month", "waterArea"]].copy()
    d["wa"] = d["waterArea"].astype(str).str.replace(",", "", regex=False).astype(float)
    d = d[["year", "month", "wa"]].rename(columns={"wa": f"wa_{clf}"})
    dat = dat.merge(d, on=["year", "month"], how="left")

valid = dat.dropna(subset=[f"wa_{c}" for c in CLFS]).copy()
assert len(valid) == 135, f"expected 135 valid months, found {len(valid)}"
assert valid["year"].min() == 2013 and valid["year"].max() == 2024

monthly_out = dat.copy()
monthly_out = monthly_out.rename(columns={f"wa_{c}": f"wa_{c}_ha" for c in CLFS})
monthly_out.to_csv(DATA / "water_area_monthly_seed42.csv", index=False)

expected = {
    "CART-MD": dict(bias=874.2, ci_low=745.4, ci_high=1003.1, loa_low=-609.6, loa_high=2358.1),
    "CART-NB": dict(bias=247.7, ci_low=30.0, ci_high=465.3, loa_low=-2258.2, loa_high=2753.6),
    "CART-RF": dict(bias=803.6, ci_low=735.1, ci_high=872.1, loa_low=14.7, loa_high=1592.5),
    "MD-NB": dict(bias=-626.5, ci_low=-775.1, ci_high=-478.0, loa_low=-2336.9, loa_high=1083.8),
    "MD-RF": dict(bias=-70.6, ci_low=-175.8, ci_high=34.6, loa_low=-1281.6, loa_high=1140.4),
    "NB-RF": dict(bias=555.9, ci_low=358.7, ci_high=753.2, loa_low=-1715.4, loa_high=2827.3),
}

stats_rows = []
point_rows = []
for a, b in PAIRS:
    pair = f"{a}-{b}"
    x = valid[f"wa_{a}"].to_numpy()
    y = valid[f"wa_{b}"].to_numpy()
    diff = x - y
    mean_xy = (x + y) / 2.0
    n = len(diff)
    bias = diff.mean()
    sd_diff = diff.std(ddof=1)
    ci = stats.t.ppf(0.975, df=n - 1) * sd_diff / np.sqrt(n)
    loa_low = bias - 1.96 * sd_diff
    loa_high = bias + 1.96 * sd_diff
    pct_bias = 100.0 * bias / mean_xy.mean()
    cor = stats.pearsonr(diff, mean_xy)
    lr = stats.linregress(mean_xy, diff)

    vals = dict(bias=bias, ci_low=bias - ci, ci_high=bias + ci,
                loa_low=loa_low, loa_high=loa_high)
    for k, v in vals.items():
        got = round(float(v), 1)
        if abs(got - expected[pair][k]) > 0.05:
            raise AssertionError(f"{pair} {k}: expected {expected[pair][k]}, got {got}")

    stats_rows.append(dict(
        pair=pair, pair_label=f"{a} vs {b}", first=a, second=b, n=n,
        mean_bias_ha=bias, ci_bias_low=bias - ci, ci_bias_high=bias + ci,
        sd_diff=sd_diff, loa_low=loa_low, loa_high=loa_high,
        pct_bias=pct_bias, cor_diff_mean=float(cor.statistic), cor_p=float(cor.pvalue),
        slope_diff_vs_mean=float(lr.slope), slope_p=float(lr.pvalue),
    ))
    for i in range(n):
        point_rows.append(dict(
            pair=pair, pair_label=f"{a} vs {b}",
            year=int(valid["year"].iloc[i]), month=int(valid["month"].iloc[i]),
            first=a, second=b, mean_ha=mean_xy[i], diff_ha=diff[i],
        ))

stats_df = pd.DataFrame(stats_rows)
points_df = pd.DataFrame(point_rows)
stats_df.to_csv(DATA / "bland_altman_stats.csv", index=False)
points_df.to_csv(DATA / "bland_altman_points.csv", index=False)

legacy_src = Path(
    r"C:\Users\deshm\AppData\Local\Temp\opencode\202610_OldData\01-analysis\Step03_Hypothesis_Test.rmd"
)
if legacy_src.exists():
    shutil.copy2(legacy_src, DATA / "legacy_Step03_Hypothesis_Test.rmd")

valid_sorted = valid.sort_values(["year", "month"])
first_row = valid_sorted.iloc[0]
last_row = valid_sorted.iloc[-1]
summary = dict(
    n_months_total=int(len(dat)),
    n_months_valid=int(len(valid)),
    first_month=f"{int(first_row['year'])}-{int(first_row['month']):02d}",
    last_month=f"{int(last_row['year'])}-{int(last_row['month']):02d}",
    pairs=[f"{a}-{b}" for a, b in PAIRS],
    x_max_ha=float(points_df["mean_ha"].max()),
    y_min_ha=float(points_df["diff_ha"].min()),
    y_max_ha=float(points_df["diff_ha"].max()),
    source_dir="202609_Code_Rectified/GEE_rectified",
)
(DATA / "figS2_summary.json").write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")

print(f"Valid months: {len(valid)} ({summary['first_month']} to {summary['last_month']})")
print(f"Point rows: {len(points_df)}")
print(stats_df[["pair", "mean_bias_ha", "ci_bias_low", "ci_bias_high",
                "loa_low", "loa_high", "pct_bias", "cor_diff_mean", "cor_p"]].to_string(index=False))
print("Saved:", DATA)
