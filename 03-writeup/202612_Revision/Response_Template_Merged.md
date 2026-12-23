# Response to Reviewers — merged working document

**Manuscript:** Machine Learning Classifier-Dependent Uncertainty in Satellite-Based Urban Surface Water Monitoring and Hydrological Interpretation  
**Journal:** Scientific Reports — Submission 78735e03  
**Version:** R0 → R1  
**Deadline:** 24 December 2026

---

## How to use this document

Every comment from the Editor, Reviewer 1, Reviewer 2 and Reviewer 3 has been merged into a single issue wherever the *ask* was the same. You write one response per issue. All quotes are verbatim.

- **Do not re-read the four source documents.** Work down this file top to bottom.
- Each issue is answered in three slots: `**Response:**` (prose for the reviewer), `**Changes:**` (what you actually did), `**Where:**` (section/page/line in the revised manuscript).
- Issues are ordered by priority: the first six decide the paper.
- `*Must answer:*` is a one-line checklist — if your response does not contain that, it is incomplete.
- `Cross-ref` points to issues that share an answer, so you do not contradict yourself.
- **At the end**, use §Coverage to confirm every reviewer comment number has an issue, then split this file per reviewer for the final submission.

---

## Issue 01 — Otsu–MNDWI as reference: independence, “Otsu truth” terminology, and what the ensemble actually improves

*Must answer:* Why Otsu-MNDWI is usable as a training-free *baseline* but not as observational truth; what independent, date-matched validation you now provide; and that 40.4 % / 52.4 % are restated as improved agreement with Otsu.

*Cross-ref:* Issue 02, Issue 06, Issue 37

**The comments:**

**Reviewer 1 — comment 1**

> Independent validation. Sections 2.4 and 3.4 train the ensemble on Otsu-derived water area and evaluate it against the same reference method at later dates. Temporal separation is useful, but Otsu uses MNDWI from the same imagery, and MNDWI is also a classifier input. A training-free algorithm is not independent observational truth. Replace the “Otsu truth” terminology in Figure 11 and validate both Otsu and the ensemble against independently interpreted, date-matched observations spanning seasons, shadows and shoreline transitions. Until then, describe the reported 40-52% error reductions as improved agreement with Otsu, rather than demonstrated correction of hydrological bias.

**Reviewer 2 — §3.2 Independent Validation Benchmark**

> Independent Validation Benchmark. Using an unsupervised Otsu-thresholded MNDWI benchmark to validate the XGBoost stacked ensemble is a strong methodological choice that prevents circularity. However, Otsu thresholding on MNDWI is itself sensitive to scene-level water-to-land class proportions and urban shadow contamination in semi-arid cities. The authors should explicitly justify why Otsu-MNDWI serves as a reliable proxy for "Otsu Truth" (Figure 11a) rather than simply a consistent, training-free baseline.

**Reviewer 2 — Summary — Major Corrections, item 4**

> Address XGBoost Extrapolation Limits and Otsu Reference Assumptions (Section 3.4). Explain how the XGBoost meta-learner handles upward water-area trends given that it was trained only on the early period (2013–2015), and temper the label "Otsu Truth" in Figure 11a to "Otsu Reference" to acknowledge that Otsu thresholding is an unsupervised benchmark rather than absolute ground truth.

**Reviewer 3 — Major 4**

> Can the Otsu-MNDWI estimates be considered an independent reference for validation? (Page 7, Lines 15-20; Page 10, Lines 23-26; Page 22, Lines 27-39; Page 23, Figure 11) Both the individual classifiers and the Otsu method use the same Landsat imagery, and MNDWI is also an input variable for the four classifiers. Therefore, although Otsu is a different classification method, it cannot necessarily be considered independent observational ground truth. Can the authors validate the Otsu-derived estimates against independent observations or higher-resolution satellite imagery? Otherwise, the claims regarding improved hydrological accuracy should be reconsidered.

**Reviewer 3 — Major 7**

> What is the actual scientific benefit of training another machine learning model using the outputs of the four individual classifiers? (Page 22, Lines 18-39; Page 23, Lines 11-19; Page 24, Lines 11-22) I understand the general concept of stacked ensemble learning. However, the XGBoost model is trained and evaluated against Otsu-derived water-area estimates. If the Otsu method is sufficiently reliable to serve as the reference, why not directly use it for water monitoring? Conversely, if Otsu contains systematic errors, how can the authors ensure that XGBoost does not inherit those errors? The authors should clearly explain whether the proposed ensemble reduces actual hydrological uncertainty or simply improves agreement with Otsu.

**Response:**

We agree with the reviewers that Otsu-MNDWI uses the same Landsat imagery and the same MNDWI input as the four classifiers, so it cannot be treated as independent observational truth. We also do not have independent, date-matched field or high-resolution observations for validation.

To keep the paper focused and scientifically defensible, we removed the XGBoost stacked ensemble and all Otsu-based validation claims from the manuscript. This includes Hypothesis 2, all 40.4% and 52.4% improvement statements, Section 2.1.3, Section 3.4, Section 4.3.1, Figures 10-11, Table 5, and the related text in the Abstract, Introduction, Discussion and Conclusion. The paper now focuses on the first hypothesis: how classifier choice creates structured disagreement and how that disagreement affects hydrological interpretation.

Otsu is no longer used as a reference or truth. It appears only as a visual threshold line in Figure 3, and its caption now states that it is shown for visual comparison only. The term "ensemble persistence score" was renamed "classifier consensus persistence score" to avoid confusion with the removed XGBoost ensemble.

**Changes:**

- Removed the XGBoost stacked ensemble, Hypothesis 2, Section 2.1.3, Section 3.4, the XGBoost subsection in Section 4.3, Figures 10-11, Table 5, and all 40.4%/52.4% improvement claims.
- Removed ensemble/Otsu-benchmark text from the Abstract, Introduction, Methods, Results, Discussion and Conclusion, and renumbered the GAM equation.
- Renamed "ensemble persistence score" to "classifier consensus persistence score" throughout.
- Changed Figure 3 caption and text to state that the Otsu threshold line is shown for visual comparison only, not as an independent reference.
- The manuscript now closes on classifier disagreement (the first hypothesis) rather than an ensemble solution.

**Where:** Abstract, pp. 1-2, lines 17-36; Introduction, pp. 2-4, lines 40-157; Methods, pp. 5-12, lines 158-445; Results, pp. 12-23, lines 446-741; Discussion, pp. 23-27, lines 742-913; Conclusion, pp. 27-28, lines 914-954; Figure 3, p. 18

**Status:** Resolved

---

## Issue 02 — Null pixels set to zero: cloud-masking bias, monsoon deficit and the negative rainfall slope

*Must answer:* How area is now computed on a valid-pixel denominator; monthly valid-area fractions; and the trend and climate analyses repeated under a coverage threshold.

*Cross-ref:* Issue 03, Issue 04, Issue 31

**The comments:**

**Reviewer 1 — comment 2**

> Section 2.3 sets null pixels to zero before area aggregation. Retain a missing-data mask, report monthly valid-area fractions and observation counts, and compare classifiers and references on identical spatial support. Repeat the trend and climate analyses under defensible coverage thresholds.

**Reviewer 2 — §4.3 Seasonality vs. Cloud Cover Artifacts**

> Seasonality vs. Cloud Cover Artifacts. Table 2 shows that mapped water area peaks in winter (1,218–1,620 ha) when rainfall is minimal (1.66 mm/month) and is substantially lower during the monsoon (797–1,016 ha) when rainfall averages 211.15 mm/month. While the authors attribute this to monsoon cloud masking, they should verify whether this pattern is also driven by post-monsoon reservoir/river storage (e.g., Sabarmati Riverfront water retention) versus missing pixels within partially cloud-masked scenes (where null pixels are set to zero in Section 2.3). Setting cloud-masked null pixels to zero directly depresses apparent water area during cloudy months!

**Reviewer 2 — Summary — Major Corrections, item 2**

> Account for Null-Pixel Bias in Cloud-Masked Scenes (Section 2.3 & Table 2). Clarify how partial cloud masking affects monthly area sums. Because null pixels are set to zero prior to spatial summation (ee.Image.pixelArea()), scenes with up to 70% cloud cover inherently underestimate water area. Either normalize water area by valid (cloud-free) observation area per month or explicitly quantify how cloud-cover fraction correlates with the apparent monsoon water deficit and negative precipitation slopes.

**Reviewer 3 — Major 3**

> How do the authors ensure that cloud masking does not introduce systematic errors into water-area estimation? (Page 8, Lines 16-21; Page 9, Lines 12-20; Page 12, Lines 9-15) In Section 2.3, the authors state that null pixels are assigned zero values before calculating water area. Does this mean that cloud-masked pixels are effectively treated as non-water pixels? If so, this could lead to considerable underestimation during the monsoon season and may partly explain the negative relationship between precipitation and water area. The authors should investigate this issue and report the percentage of valid pixels for each monthly composite.

**Response:**

We thank the reviewer for this important comment. We corrected the Methods statement: cloud-masked pixels are not counted as water or non-water; they are excluded from the sum. However, because the cloud-free share of the study area changes from month to month, raw monthly water areas cover different observed areas, so the concern is valid.

We computed the monthly valid-area fraction (cloud-free area divided by the total AOI area of 44,851 ha) and the number of Landsat scenes used for each monthly composite. The mean valid-area fraction was 0.97 in summer, 0.70 in monsoon and 0.99 in winter; mean scenes per month were 3.5, 2.3 and 3.6. Seventeen months had less than 50% valid area (15 in monsoon) and 21 had less than 80% (19 in monsoon). The monthly valid fraction was negatively correlated with precipitation (r = -0.67).

We repeated the seasonal, trend and climate analyses in two ways: (i) using only months with at least 70% valid area (115 months; 50% and 80% thresholds gave the same conclusions), and (ii) rescaling water area to full AOI coverage by dividing by the valid-area fraction. Excluding months with less than 70% valid area raised mean monsoon water area from 1,060-2,271 ha to 1,314-2,742 ha, while winter remained highest (2,551-3,855 ha). Scaling to full coverage raised mean monsoon area to 1,589-4,156 ha, exceeding winter for CART and RF but remaining below winter for MD and NB. Thus the raw monsoon deficit is partly a cloud-masking effect, while the winter peak remains partly real and is consistent with post-monsoon storage. Annual trends remained significant for all four classifiers under coverage checks (p <= 0.034); monthly trends remained significant for CART, MD and RF, while the Gaussian NB monthly trend was non-significant in raw and >=70% data (p = 0.171 and 0.299) and became significant under coverage scaling (p = 0.037).

The climate analysis changed most. In the raw series, precipitation effects were weak and non-significant in the GAMs for CART, MD and RF (p = 0.230-0.541), while Gaussian NB showed a significant negative raw precipitation term (p = 0.0011; linear slope -1.99 ha per mm). After excluding months with less than 70% valid area, NB precipitation became non-significant (+1.15, p = 0.352); after scaling to full coverage, all linear slopes were positive and significant (+2.00 to +10.92 ha per mm, p <= 0.0001) and all GAM precipitation terms were significant (p < 0.001). Temperature remained negative and significant in every check. The apparent negative precipitation response is therefore largely a cloud-masking artifact, not a real hydro-climatic signal. Table 4, Supplementary Table S5 and Supplementary Figure S3 now report the coverage-scaled GAM fits. All four classifiers were already compared on the same monthly composites and masks.

**Changes:**

- Corrected the Methods description of masked-pixel handling and added the coverage-fraction, rescaling and threshold procedure (Section 2.3, pp. 10-11, lines 365-386).
- Added valid-area fraction and scenes-per-month rows to Table 2 and added the coverage results to Results Section 3.1.
- Updated Table 3 and the trend text with the seed-42 values; added the Gaussian NB qualification under number of significant trends.
- Updated Table 4, the GAM/climate text, Supplementary Table S5 and Supplementary Figure S3 to the coverage-scaled fits; added Supplementary Table S2 with climate slopes for raw, >=70% valid-area and coverage-scaled data.
- Updated the Abstract, Discussion and Conclusion; regenerated Supplementary Figures S3 (GAM smooths), S4 (hydro-climatic phase-space diagram) and S5 (classifier-induced uncertainty dashboard) from the seed-42 monthly series.

**Where:** Section 2.3, pp. 10-11, lines 365-386; Section 3.1, pp. 14-15, lines 508-533; Table 2, p. 16; Section 3.1, pp. 15-16, lines 534-544; Table 3, p. 16; Section 3.3, pp. 19-23, lines 616-739; Table 4, p. 21; Discussion, pp. 24-25, lines 774-827; Supplementary Table S2, p. 8; Supplementary Table S5, p. 9; Supplementary Figure S3, p. 3; Supplementary Figure S4, p. 3; Supplementary Figure S5, p. 4

**Status:** Resolved

---

## Issue 03 — Annual water area: annual composite or average of monthly values?

*Must answer:* State explicitly which one, and show that the trend conclusions are not an artefact of the choice.

*Cross-ref:* Issue 02, Issue 04

**The comments:**

**Reviewer 1 — comment 2**

> Explain whether annual values come from annual composites or averages of monthly areas; these quantities are not equivalent.

**Reviewer 3 — Minor 4**

> Page 7, Lines 37-44; Page 8, Lines 16-21 - Annual water-area estimation Please clarify whether annual water-area estimates were obtained directly from annual median composites or calculated from monthly estimates. These two approaches may produce different results.

**Response:**

We now state explicitly in Methods that the main annual water-area values are the mean of available monthly water areas for each year. To test whether trend conclusions depend on this choice, we classified annual median composites for 2013-2024 with the same seed-42 trained models (Supplementary Table S7).

Annual median composites gave lower absolute water areas than the mean of monthly values (mean ratio 0.70-0.82), because annual median compositing suppresses ephemeral and short-lived water. Trends remained positive for all classifiers; CART (p = 0.003) and MD (p = 0.020) remained significant, whereas Gaussian NB (p = 0.373) and RF (p = 0.115) had positive but non-significant trends (Supplementary Table S7). The main analysis remains based on the monthly-average series, which uses all 135 available months. The Abstract, Results and Conclusion now qualify the trend statements for the annual-composite sensitivity.

**Changes:**

- Added the annual-averaging statement and annual-composite sensitivity design to Methods (p. 11, lines 383-385).
- Added the annual-composite results and qualifications to Discussion (p. 24, lines 788-797), Abstract (p. 1, lines 24-27) and Conclusion (p. 27, lines 924-925).
- Added Supplementary Table S7 with annual-composite versus monthly-average means, ratios and Mann-Kendall results for all four classifiers including Gaussian NB.

**Where:** Methods, p. 11, lines 383-385; Abstract, p. 1, lines 24-27; Discussion, p. 24, lines 788-797; Conclusion, p. 27, lines 924-925; Supplementary Table S7, p. 10

**Status:** Resolved

---

## Issue 04 — Valid-month reconciliation: 135 usable vs. 34 training vs. 82 holdout

*Must answer:* A month-level inclusion table with a stated reason for every excluded month, reconciling all three counts.

*Cross-ref:* Issue 02, Issue 05

**The comments:**

**Reviewer 1 — comment 3**

> Reconcile the 135 usable months in Section 3.1 with the first 34 calendar months used for training and the 82 valid holdout months in Section 3.4. January-March 2013 are unavailable, while November 2015-December 2024 spans 110 calendar months. Provide a month-level inclusion table and reasons for every exclusion.

**Reviewer 3 — Minor 5**

> Page 10, Lines 30-34; Page 22, Lines 31-35 - Inconsistency in the number of valid months The manuscript reports 135 valid months for the individual classifier analysis but only 82 valid months for ensemble validation within the 110-month holdout period. If only nine months are missing from the entire 144-month record, the holdout period should contain at least 101 valid months, assuming the same missing-data criteria. Please clarify the reasons for these additional missing observations.

**Response:**

We removed the XGBoost stacked ensemble, so the 34-month training period and 82-month holdout no longer exist; the mismatch between 135, 34 and 82 valid months is therefore resolved. All analyses now use the same 135 usable monthly median composites from the 144-month record. The 9 excluded months are January-March 2013 (no Landsat-8 data yet), July 2013, July-August 2016, July-August 2018 and July 2023 (no Landsat-8 scenes passed the 70% cloud-cover filter). This list is now stated in Results Section 3.1. The separate 60-point / 7,074 point-month accuracy assessment uses the same 135 months and does not depend on a 34/82-month split.

**Changes:**

- Removed the ensemble training/holdout split and all references to 34 and 82 months.
- Added the explicit list of the nine missing months and their reasons in Results Section 3.1.

**Where:** Section 3.1, pp. 12-13, lines 448-453

**Status:** Resolved

---

## Issue 05 — Ensemble evaluation: rolling-origin, leakage controls, alternative splits

*Must answer:* Rolling-origin evaluation with training-only tuning and out-of-fold base predictions; a statement of where leakage was possible and how it was blocked.

*Cross-ref:* Issue 01, Issue 04, Issue 06

**The comments:**

**Reviewer 1 — comment 3**

> Document base-model training dates, stacking features, tuning and leakage controls. Use rolling-origin evaluation with training-only tuning and appropriate out-of-fold base predictions. Add a classifier-only stack and a simple calibrated baseline; estimate paired error differences using a temporal block bootstrap rather than relying on separate RMSE intervals.

**Reviewer 3 — Major 8**

> Is the ensemble training and validation strategy sufficiently robust? (Page 10, Lines 14-19 and Lines 30-38; Page 22, Lines 31-39) The XGBoost model is trained using a period of only 34 calendar months and eight input variables. Considering the missing satellite observations, the actual training sample size may be even smaller. Is this sufficient to train a complex nonlinear model reliably? I suggest evaluating the ensemble using alternative temporal splits or rolling-window validation. The authors should also clarify whether the individual classifiers were trained independently of the ensemble validation period to avoid potential information leakage.

**Response:**

We removed the XGBoost stacked ensemble and the entire ensemble evaluation from the manuscript. Therefore rolling-origin validation, stacking features, leakage controls and alternative temporal splits for an ensemble are no longer part of the study. The four base classifiers are trained and tested on the same fixed seed-42 point-level split, described in Methods Section 2.3, and all water-area, trend and climate analyses use the same 135 monthly composites.

**Changes:**

- Removed Section 2.1.3, Section 3.4, the ensemble discussion, Figures 10-11 and Table 5.
- Documented the common seed-42 classifier split in Methods Section 2.3.

**Where:** N/A - ensemble removed; see Section 2.3, p. 10, lines 332-358

**Status:** Resolved

---

## Issue 06 — XGBoost cannot extrapolate beyond the low-water training period

*Must answer:* Acknowledge the limit; state what you did (target transform, trend feature, wider training window); quantify residual bias in the later years.

*Cross-ref:* Issue 01, Issue 05, Issue 07

**The comments:**

**Reviewer 2 — §3.3 Ensemble Temporal Split**

> Ensemble Temporal Split. Training the meta-learner on the first 34 months (Jan 2013-Oct 2015) and testing on the subsequent 82 valid months (Nov 2015-Dec 2024) is an honest out-of-sample test. However, because the study notes a significant long-term upward trend in water area over 2013-2024, training exclusively on the lowest-water early years (2013-2015) forces the tree-based XGBoost model which cannot extrapolate beyond the target range of its training set to predict higher water extents in later years. This structural limitation of tree-based meta-learners requires explanation.

**Response:**

We removed the XGBoost stacked ensemble and its 34-month training / 82-month holdout experiment from the manuscript. There is no longer an XGBoost meta-learner that must extrapolate beyond its low-water training period. Trend and climate analyses now use the full 135-month record for all four classifiers, with coverage checks as described in Sections 3.1-3.2.

**Changes:**

- Removed the XGBoost stacked ensemble, Section 3.4, Figures 10-11 and Table 5.
- Retained trend and climate analyses on the full 135-month record with cloud-cover checks.

**Where:** N/A - ensemble removed; trend analyses in Section 3.1, pp. 15-16, lines 534-544

**Status:** Resolved

---

## Issue 07 — Justify XGBoost; add simpler and classifier-only baselines

*Must answer:* Why XGBoost over weighted averaging or regularised linear regression, with a classifier-only stack and a calibrated baseline compared on the same holdout.

*Cross-ref:* Issue 01, Issue 06, Issue 08

**The comments:**

**Reviewer 1 — comment 3**

> Add a classifier-only stack and a simple calibrated baseline; estimate paired error differences using a temporal block bootstrap rather than relying on separate RMSE intervals.

**Reviewer 3 — Major 5**

> Why was XGBoost selected as the ensemble model? (Page 7, Lines 2-20, Section 2.1.3; Page 10, Lines 12-19; Page 24, Table 5) The main objective of this study is to reduce classifier-dependent uncertainty. However, XGBoost itself introduces additional uncertainties associated with model structure, training data, and hyperparameter selection. How are these uncertainties addressed in the proposed framework? Considering the limited training dataset, could simpler approaches, such as weighted averaging or regularized linear regression, achieve comparable performance? The authors should better justify the selection of XGBoost.

**Response:**

We removed XGBoost and the stacked ensemble, so no justification for XGBoost over simpler meta-learners is needed and no ensemble baselines are presented. The paper now focuses on comparing four base classifiers under identical features, training points, masks and months, as described in Methods Sections 2.1 and 2.3.

**Changes:**

- Removed XGBoost, the ensemble comparison, Table 5 and all ensemble baseline claims.
- Kept the four-classifier comparison on common inputs and masks.

**Where:** N/A - ensemble removed; four-classifier comparison in Sections 2.1 and 2.3, pp. 5-8 and 10-12, lines 159-287 and 322-420

**Status:** Resolved

---

## Issue 08 — Why CART, MD, NB and RF — and why an ensemble at all

*Must answer:* A stated design rationale (one classifier per decision-geometry family) and a scientific justification for stacking.

*Cross-ref:* Issue 07, Issue 09

**The comments:**

**Reviewer 3 — Major 2**

> What is the scientific motivation for selecting the four classifiers and the proposed ensemble framework? (Page 2, Lines 38-49; Page 3, Lines 1-17 and Lines 39-46; Page 4, Lines 1-12) The Introduction discusses several classification methods but does not clearly explain why CART, MD, NB, and RF were specifically selected. Similarly, the motivation for using XGBoost as the ensemble model does not clearly emerge from the literature review. I suggest discussing the strengths and limitations of existing approaches to provide a stronger scientific justification for the selected methodology.

**Response:**

We thank the reviewer for this comment. The Introduction now states the rationale for the four classifiers as representatives of distinct decision-boundary geometries: Minimum Distance as a linear centroid hyperplane, Naive Bayes as a quadratic/conic boundary, CART as an axis-parallel staircase, and Random Forest as a smooth non-parametric surface. We removed the XGBoost ensemble entirely, so the question of why an ensemble was used no longer applies; the paper now focuses on the disagreement among the four classifiers.

**Changes:**

- Kept and cite the paragraph at the end of Section 1 motivating the four classifiers by decision-boundary geometry (p. 4, lines 148-155, blue text).
- Removed all XGBoost and ensemble rationale, sections, figures and claims.

**Where:** Section 1 Introduction, p. 4, lines 148-155

**Status:** Resolved

---

## Issue 09 — Feature redundancy and overfitting; ablation analysis

*Must answer:* Correlation matrix among the eight inputs, a collinearity measure, and a feature-ablation table.

*Cross-ref:* Issue 07, Issue 35

**The comments:**

**Reviewer 3 — Major 6**

> Could the ensemble input variables introduce redundancy and increase the risk of overfitting? (Page 7, Lines 5-11, Eq. (10); Page 10, Lines 12-19; Page 22, Lines 14-29, Figure 10) All four classifiers use the same satellite-derived spectral bands and water indices. Therefore, their water-area estimates may contain strongly correlated information. These outputs are then combined with precipitation, temperature, seasonality, and the year index to train XGBoost. Given the small number of training observations, I am concerned about potential feature redundancy and overfitting. The authors should examine the relationships among these variables and investigate their individual contributions through a feature ablation analysis.

**Response:**

We removed the XGBoost stacked ensemble and all of its meta-features (the four classifier outputs, precipitation, temperature, season, and year index) from the manuscript. Therefore the concerns about redundancy and overfitting among combined model inputs no longer apply, and a feature-ablation analysis of an ensemble is no longer needed.

The four classifiers are now kept separate and use the same eight spectral features by design, so that differences in their decision boundaries and water-area estimates can be compared. Their water-area series are study outcomes, not predictors in a combined model.

**Changes:**

- Removed the XGBoost ensemble, its meta-feature inputs and the overfitting discussion.
- Kept the four-classifier comparison on the same eight inputs and the same training/test data.

**Where:** N/A - ensemble removed; four-classifier design in Section 2.3, p. 10, lines 332-365

**Status:** Resolved

---

## Issue 10 — Classification accuracy vs. a 60-observation test set

*Must answer:* Actual denominators, confusion matrices, class-wise recall/precision with intervals, and exactly how 96.0 % arises from 60 observations.

*Cross-ref:* Issue 11, Issue 12

**The comments:**

**Reviewer 1 — comment 4**

> An exact 80/20 split of 300 samples leaves 60 test observations. Several Table 1 accuracies, including 96.0%, cannot arise from a single unweighted test set of that size. Report actual denominators, confusion matrices, any repeated-split averaging, class-specific recall and precision, and uncertainty intervals.

**Reviewer 3 — Minor 6**

> Page 10, Lines 34-47; Page 11, Table 1 - Classification accuracy Please include confusion matrices, producer accuracy, and F1 scores to provide a more complete assessment of water classification performance. The reported accuracy values should also be reconciled with the stated test sample size.

**Response:**

We thank the reviewer for pointing this out. The original Table 1 values came from separate random 80/20 splits for each classifier (CART seed 643, MD seed 12345, NB seed 777, and an unseeded split for RF), not from one common test set, and no repeated-split averaging was used. Therefore those numbers were not comparable across classifiers and could not all arise from a single 60-observation test set.

We re-ran all four classifiers on one common point-level split with a fixed seed of 42: 240 training points (120 water, 120 non-water) and 60 withheld test points (30 water, 30 non-water). Each withheld point was sampled from the 135 monthly median composites, giving 7,074 point-month test observations (3,454 water and 3,620 non-water). These 7,074 observations are repeated monthly measurements of the same 60 points.

Table 1 now gives n = 7,074 point-month test observations (Panel A) and one majority-vote result per withheld point (n = 60; Panel B), with TP, FN, FP, TN, overall accuracy, Kappa, water-class producer accuracy, user accuracy and F1. Point-month overall accuracy ranges from 92.68% (Gaussian NB) to 94.33% (RF); RF (94.33%) and MD (94.18%) are similar, while CART (92.93%) and Gaussian NB (92.68%) are lower. Point-level majority-vote overall accuracy ranges from 95.00% (CART and Gaussian NB) to 98.33% (MD); CART and Gaussian NB give the same Panel B result because they differ on 322 of the 7,074 monthly predictions (52 points), which is too few to change any point majority label. Supplementary Table S1 gives the full metrics for both classes. The old 96.0% value no longer appears. The OA 95% confidence interval was obtained by repeatedly selecting the 60 withheld points at random, allowing points to be selected more than once (2,000 times); for the 60-point majority vote it is the standard 95% confidence interval for a percentage based on 60 points.

**Changes:**

- Replaced Table 1 with the common seed-42 split results (TP, FN, FP, TN, OA, Kappa, PA water, UA water, F1 water) for point-month observations and point-level majority vote.
- Added the split, seed, sampling and denominator details to Methods Section 2.3 and Results Section 3.1.
- Added Supplementary Table S1 with full metrics for water and non-water classes and the OA 95% confidence interval.
- Updated all accuracy values and statements in the Abstract, Results, Discussion and Conclusion.

**Where:** Section 2.3, p. 10, lines 332-357; Section 3.1, p. 13, lines 459-493; Table 1, p. 14; Supplementary Table S1, p. 7

**Status:** Resolved

---

## Issue 11 — Sampling design: label dates, sampling unit, spatial and temporal independence

*Must answer:* When and where the 300 points were labelled, the sampling unit, the buffering applied, and a geographically withheld test.

*Cross-ref:* Issue 10, Issue 12

**The comments:**

**Reviewer 1 — comment 4**

> Explain label dates, sampling units and spatial independence, and evaluate geographically withheld samples.

**Reviewer 2 — §3.1 Sampling Design and Spatial Autocorrelation**

> Sampling Design and Spatial Autocorrelation. Section 3.1 states that 300 reference samples (150 water, 150 non-water) were split 80/20 via stratified random sampling. However, the manuscript does not specify how these 300 points were distributed across the 12-year record (e.g., sampled from a single composite or pooled across multiple years/seasons) or whether spatial/temporal buffering was applied to prevent data leakage between training and testing pixels.

**Reviewer 2 — Summary — Major Corrections, item 3**

> Clarify Training/Validation Sampling Design (Section 2.3 & 3.1). Specify the temporal distribution of the 300 reference points (single composite vs. multi-year stratified sampling) and confirm that spatial/temporal independence was maintained between training and test sets.

**Response:**

We thank the reviewer for these comments. The reference points, sampling unit and split level are now described in Section 2.3. The 300 points were drawn from a cloud-free Sentinel-2 median composite for January 2021 to December 2023 over Ahmedabad: stratified random sampling at 10 m (seed 123) produced 250 water and 250 non-water candidates, spatially overcrowded candidates were removed, and the remaining points were checked visually and against local knowledge of permanent water bodies, leaving 150 water and 150 non-water points. The sampling unit is the reference point. Each point was then sampled from the 135 monthly Landsat composites (2013--2024), giving 35,450 point-month observations in total. Because monthly observations of the same point are not independent, the split was made at the point level (common seed 42: 240 training points and 60 test points), so monthly observations of a test point never entered training. Confidence intervals for point-month accuracy were obtained by resampling the withheld points (Issue 10), and the point-level vote gives one result per point.

The common split was random in space and no distance buffer was applied. To check whether nearby points in the training set made accuracy look too high, we added a geographically withheld test. The 300 reference points were grouped into five contiguous geographic blocks from their coordinates (k-means clustering, seed 42; 34--94 points per block). Each block was withheld in turn, all four classifiers were refitted on the monthly observations of the remaining points with the same settings, and the withheld block was predicted. Pooling the five runs tested every point exactly once (35,450 point-month observations). Pooled point-month overall accuracy was 94.16% (CART), 93.98% (MD), 93.49% (NB) and 95.02% (RF), with Kappa between 0.870 and 0.900; point-level majority-vote accuracy was 97.67% for CART, NB and RF and 96.00% for MD. These values are similar to the random-split results in Table 1 (92.68--94.33% point-month; 95.00--98.33% point majority), so the accuracy conclusions do not depend on random splitting or on nearby training points. The results changed by less than 0.7 percentage points when 4, 6, 8 or 10 blocks were used, or when training points within 0.5 km or 1 km of the withheld block were also excluded (Supplementary Table S9). The spatial blocks, the merged city boundary and the comparison of random-split and spatially withheld accuracy are shown in Supplementary Figure S6.

**Changes:**

- Added reference-point generation dates, sampling unit, split level and the geographically withheld test to Section 2.3 (blue).
- Added the geographically withheld test results to Section 3.1 (blue).
- Added Supplementary Table S9 with confusion matrices, OA (95% CI), Kappa and water-class metrics for the geographically withheld test (blue).
- Added Supplementary Figure S6 showing the five spatial blocks within the merged Ahmedabad boundary, the named-ward shapefile used to build the outer boundary, and the random-split versus spatially withheld accuracy (blue).
- Added the analysis script `01-analysis/code/python/issue11_spatial_block_cv.py`, the plotting script `02-outputs/figures/FigureS6_spatial_block_validation/FigureS6_spatial_block_validation.R`, the ward shapefile in `02-outputs/figures/FigureS6_spatial_block_validation/spatial_data/ahmedabad_wards/` and their output tables for reproducibility (to be deposited with the code, Issue 27).

**Where:** Section 2.3, pp. 9-10, lines 320-358; Section 3.1, p. 13, lines 483-493; Supplementary Table S9, p. 11; Supplementary Figure S6, p. 5

**Status:** Resolved

---

## Issue 12 — Software, distance metrics, feature scaling, hyperparameters and seeds

*Must answer:* Function names, versions, distance metrics, scaling, hyperparameters and random seeds for every model.

*Cross-ref:* Issue 10

**The comments:**

**Reviewer 1 — comment 4**

> Specify software functions, distance metrics, feature scaling, hyperparameters and seeds.

**Reviewer 3 — Minor 11**

> Page 8, Lines 7-15; Page 10, Lines 12-19 - Model reproducibility Please provide the hyperparameters, training configurations, random seeds, and software implementations of all machine learning models, particularly Random Forest and XGBoost.

**Response:**

We added the software, function names, hyperparameters, feature scaling and random seeds to Methods Section 2.3. CART used ee.Classifier.smileCart with minLeafPopulation = 15; MD used ee.Classifier.minimumDistance with cosine metric and kNearest = 1; RF used ee.Classifier.smileRandomForest with numberOfTrees = 100, minLeafPopulation = 15 and seed = 42. Naive Bayes is now a Gaussian Naive Bayes model fitted on the signed continuous training features (per-class means, variances and priors) with its log-likelihood applied in Google Earth Engine. The common point-level split used seed 42. No additional feature scaling was applied; the eight inputs (B2-B7, NDWI, MNDWI) were used as supplied by Google Earth Engine. Figures and statistical analyses were produced in R version 4.4.1. XGBoost is no longer used.

**Changes:**

- Added a Methods paragraph giving the exact functions, hyperparameters, seeds, Gaussian NB implementation and feature-scaling statement (blue text).
- Removed XGBoost because the ensemble was removed.

**Where:** Section 2.3, p. 11, lines 387-397

**Status:** Resolved

---

## Issue 13 — `smileNaiveBayes` and signed, continuous indices

*Must answer:* Whether `smileNaiveBayes` was used at all, and if so how negative index values were accommodated.

*Cross-ref:* Issue 12

**The comments:**

**Reviewer 1 — comment 4**

> If Earth Engine smileNaiveBayes was used, explain how signed, continuous indices were accommodated: its documented positive-integer assumption differs from the Gaussian formulation presented.

**Response:**

We confirm that the original analysis used Google Earth Engine smileNaiveBayes on signed continuous features (including NDWI/MNDWI), which was inconsistent with its documented positive-integer feature assumption. We replaced it with a proper Gaussian Naive Bayes classifier fitted on the same signed continuous features and the same seed-42 training split (28,376 training rows, 7,074 test rows).

On the common test set, Gaussian NB gives confusion matrix [[3077, 377], [141, 3479]], overall accuracy 92.68%, Kappa 0.853, producer accuracy 89.09% (water) and 96.10% (non-water), user accuracy 95.62% (water) and 90.22% (non-water), and F1 92.24% (water) and 93.07% (non-water). At the point level (n = 60 majority-vote points), Gaussian NB gives OA 95.00%, Kappa 0.900 and confusion matrix [[28, 2], [1, 29]]. All NB accuracy values in Table 1 and Supplementary Table S1, and the NB monthly water-area series and dependent analyses, have been updated to Gaussian NB.

**Changes:**

- Replaced smileNaiveBayes with a Gaussian Naive Bayes implementation on signed continuous features in Methods Section 2.3.
- Updated Table 1 and Supplementary Table S1 NB rows with Gaussian NB metrics and confusion matrices.
- Updated the NB monthly water-area series and all NB-dependent tables/figures (Table 2, Tables 3-4, Supplementary Tables S2-S9); dependent figures were regenerated from the Gaussian NB seed-42 series (Main Figures 2-4; Supplementary Figures S2-S6).

**Where:** Section 2.3, p. 11, lines 391-394; Table 1, p. 14; Results, pp. 12-23, lines 446-741; Discussion and Conclusion, pp. 23-28, lines 742-954

**Status:** Resolved

---

## Issue 14 — Decision geometry: fixing reflectance bands while varying NDWI/MNDWI is physically inconsistent

*Must answer:* That the NDWI–MNDWI slice is a visualisation of the decision surface, not observed spectral behaviour.

*Cross-ref:* Issue 15, Issue 16

**The comments:**

**Reviewer 1 — comment 5**

> Varying NDWI and MNDWI while fixing their source reflectance bands creates physically inconsistent feature combinations; explain the visualization and distinguish such a slice from observed spectral behavior.

**Response:**

We agree that varying NDWI and MNDWI while holding B2–B7 fixed is a diagnostic device rather than a sample of physically realised spectra. We have added explicit statements in §2.1.1 and the Figure 3 caption that the (NDWI, MNDWI) slice is a geometric visualisation of each learned decision surface obtained by fixing the six reflectance bands at their class-conditional means; it does not represent observed spectral populations, and all classifications and areal estimates use the full eight-dimensional feature space.

**Changes:**

- Added a clarifying paragraph in §2.1.1 stating that the (NDWI, MNDWI) slice is a geometric visualisation of the learned decision surfaces, not observed spectra (blue text).
- Added a matching clarifying sentence to the Figure 3 caption (blue text).

**Where:** §2.1.1, p. 6, lines 215-229; Figure 3 caption, p. 18

**Status:** Resolved

---

## Issue 15 — Figure 3 (reviewer’s Figure 5): curved MD boundary, piecewise-constant RF, caption mismatch

*Must answer:* Why the MD boundary appears curved when the framework predicts a straight line; why RF is piecewise constant and whether smoothing was applied; a corrected caption.

*Cross-ref:* Issue 14, Issue 17

**The comments:**

**Reviewer 1 — comment 5**

> Figure 5 also shows a curved MD boundary despite the claimed straight-line geometry. A finite standard random forest is piecewise constant; any smoothing must be disclosed.

**Reviewer 1 — comment 8**

> Figure 5’s caption does not match its displayed colors and contours, and Figure 3 needs numerical bias and limits of agreement with an explanation of magnitude-dependent variation.

**Response:**

We thank the reviewer for these comments. The curved MD boundary and the smooth RF boundary in the previous figure were artefacts of a 2-D GAM fitted to sampled pixels for display; that smoothing is no longer used. Figure 3 now shows the actual decision surface of each seed-42 trained eight-band classifier evaluated directly on a diagnostic (NDWI, MNDWI) slice with B2–B7 fixed at a representative August 2020 reflectance spectrum (Section 2.1.1). Boundaries are computed from model predictions on a 401 × 401 grid without any smoothing: MD is linear; Gaussian NB is quadratic (conic), although it appears nearly linear over this slice because the class variances of NDWI and MNDWI are similar; CART is an axis-parallel staircase; and RF is piecewise constant because the average of a finite number of trees is piecewise constant. The background gradient shows the classifier water score on the slice, grey/white contours show the density of all valid pixels, blue points sample classified-water pixels, bright red lines trace the decision boundary, and the black dashed line marks the Otsu threshold. The caption has been rewritten to match the displayed colours, contours and symbols. The numerical bias and limits-of-agreement request in the second comment is addressed by Supplementary Table S6 and Supplementary Figure S2 (Issue 25).

**Changes:**

- Replaced Figure 3 with a newly generated figure using the actual seed-42 models and the cloud-masked August 2020 composite; no smoothing is applied to the boundaries.
- Rewrote the Figure 3 caption and the Results/Methods text to describe the displayed water-score gradient, density contours, classified-water sample, decision boundaries and threshold, and to state the slice definition.
- Added an explicit explanation of how MD differs from Gaussian NB (centroids only vs class-specific variances and priors) and why the NB boundary is quadratic but only mildly curved on this slice.
- Removed the old “Theoritical/Classifier Theoritical Geometry” legend error by regenerating the figure; source and plotted data are in `02-outputs/figures/Figure03_decision_geometry/` (R script and data).

**Where:** Section 2.1.1, pp. 6-7, lines 197-242; Section 2.3, p. 10, lines 358-363; Section 3.2, pp. 16-17, lines 546-572; Figure 3, p. 18

**Status:** Resolved

---

## Issue 16 — Equation 4: index-space distance cannot be converted to geographical area

*Must answer:* The explicit mapping from index-space to area, with units.

*Cross-ref:* Issue 17

**The comments:**

**Reviewer 1 — comment 5**

> Equation 4 cannot translate index-space distances into geographical area without a justified mapping or spatial measure.

**Response:**

We corrected Eq. (4) and the surrounding text. The pairwise areal discrepancy is now defined directly in geographic space as the area of the set of pixels where two classifiers disagree:

Delta A_ab(t) = integral over Omega of |y_a(x,t) - y_b(x,t)| dx

with units of m2 (or km2). It is computed by summing the geographic pixel areas of disagreeing pixels. We removed the previous boundary-integral approximation that appeared to convert index-space distance into area. The two-dimensional NDWI-MNDWI picture is now described only as a visual explanation; distances in index units are not converted into geographic area. Any boundary-length statement now refers only to the geographic boundary in metres, not to distance in index units.

**Changes:**

- Replaced Eq. (4) with the exact geographic-area integral and stated its units.
- Removed the unsupported index-space-to-area boundary-integral approximation.
- Rewrote the following paragraph to clarify that the index-plane view is qualitative only.

**Where:** Section 2.1.1, pp. 6-7, lines 207-242

**Status:** Resolved

---

## Issue 17 — Symmetric-difference vs. net area; Eq. 6 denominator; trend-vulnerability metric

*Must answer:* Separate the two area-difference definitions; give Eq. 6 an observable, dimensionally consistent denominator; explain how the trend-vulnerability metric was estimated in practice.

*Cross-ref:* Issue 16, Issue 18, Issue 19

**The comments:**

**Reviewer 1 — comment 5**

> Distinguish symmetric-difference area from net area difference.

**Reviewer 1 — comment 6**

> Define an observable, dimensionally consistent denominator for Equation 6 and reconcile it with the different expression in Figure 9b.

**Reviewer 3 — Minor 9**

> Page 6, Lines 1-8, Eq. (6); Page 10, Lines 3-6; Page 21, Figure 9(b) - Trend vulnerability metric The trend vulnerability metric is theoretically defined using the unknown true water-area change. Please clarify how this quantity was estimated in practice.

**Response:**

We separated the two area quantities and corrected Eq. (6). Eq. (4) defines the symmetric-difference area Delta A^sym_ab(t): the geographic area of pixels where two classifiers disagree, with units m2/km2. We added the net area difference Delta A^net_ab(t) = A_a(t) - A_b(t) (signed, ha); opposite errors can cancel in the net difference, so |Delta A^net| can be much smaller than Delta A^sym. Eq. (4) and pixel disagreement maps use Delta A^sym; monthly area comparisons and Bland-Altman analysis use Delta A^net.

Equation (6) now uses only observed quantities: V_trend = sigma_s / |s_bar|, where s_c is the Sen slope of classifier c (ha/yr), s_bar is the mean of the four classifier slopes and sigma_s is their standard deviation. Using the updated annual Sen slopes (CART 156.2, MD 69.2, Gaussian NB 51.8, RF 107.4 ha/yr; mean 96.2, SD 46.3) gives V_trend = 0.481. Supplementary Figure S5 was regenerated from the seed-42 series and now shows this single observed ratio (0.481) against the unity threshold, together with the updated classifier-specific climate coefficients and robustness ratios.

**Changes:**

- Renamed Eq. (4) to symmetric-difference area and added the net-area-difference definition and usage (Section 2.1.1, pp. 6-7).
- Replaced Eq. (6) with the observed slope-spread ratio V_trend = sigma_s/|s_bar| (p. 7).
- Added V_trend = 0.481 in Results and regenerated Supplementary Figure S5 from the seed-42 series.
- Added Supplementary Table S3 with annual Sen slopes for all classifiers.

**Where:** Sections 2.1.1-2.1.2, pp. 6-8, lines 207-285; Results §3.3, p. 23, lines 719-725; Discussion §4.2.1, p. 24, line 788; Supplementary Table S3, p. 9; Supplementary Figure S5, p. 4

**Status:** Resolved

---

## Issue 18 — Equation 11: equal-weight averaging gives no variance guarantee for a nonlinear stack

*Must answer:* Either a correct variance argument for the linear case only, or removal of the guarantee.

*Cross-ref:* Issue 17

**The comments:**

**Reviewer 1 — comment 5**

> Equation 11 describes equal-weight averaging and does not establish a variance guarantee for a nonlinear XGBoost stack.

**Response:**

We removed Section 2.1.3 and the old ensemble Equations 10-11 together with the XGBoost stacked ensemble, so the variance guarantee issue no longer applies. No equation about equal-weight averaging or ensemble variance remains in the manuscript. The GAM equation is now Eq. (12).

**Changes:**

- Removed Section 2.1.3, the old ensemble Equations 10-11 and the ensemble text.
- Renumbered the GAM equation to Eq. (12).

**Where:** N/A - removed with Section 2.1.3

**Status:** Resolved

---

## Issue 19 — Consensus is not temporal persistence

*Must answer:* Rename the score and the “stable water” class, and/or compute persistence from detections across valid dates.

*Cross-ref:* Issue 01, Issue 20

**The comments:**

**Reviewer 1 — comment 6**

> Equation 7 averages four classifier votes at one date; it measures algorithmic agreement, not water persistence through time. Rename this score and the “stable water” class accordingly, or calculate persistence from water detections across valid dates. Unanimous classifiers can share an error, so agreement should not be interpreted as calibrated reliability.

**Reviewer 3 — Major 11**

> Does agreement among classifiers necessarily indicate hydrological persistence or reliability? (Page 6, Lines 9-24, Eqs. (7) and (8); Page 16, Figure 6; Page 26, Lines 26-30) The proposed persistence score measures agreement among four classifiers at a particular time rather than the persistence of water over time. Furthermore, unanimous agreement does not necessarily mean that a pixel has been correctly classified, particularly when all classifiers use the same satellite observations. I suggest distinguishing classifier consensus, temporal water persistence, and actual classification uncertainty more clearly.

**Response:**

We renamed the score and the related classes throughout the manuscript. The former "ensemble/classifier persistence score" is now the classifier consensus score P(x,t): it is the fraction of the four classifiers that label a pixel as water at a given time. Pixels with P = 1 are called unanimous water, and pixels with 0 < P < 1 are called classifier-dependent or uncertain. The old "stable water" label has been removed.

We now state explicitly that this score measures agreement among classifiers at one date, not how long water persists over time, and that unanimous agreement does not prove correctness because all classifiers use the same imagery. The score is not presented as calibrated reliability.

**Changes:**

- Renamed the score to classifier consensus score and the stable-water class to unanimous water in the text, equations and Figure 4 caption.
- Added an explicit statement that the score is one-date classifier agreement, not temporal persistence or proven accuracy.

**Where:** Section 2.1.2, pp. 7-8, lines 243-285; Figure 4 caption, p. 20; Discussion, pp. 23-24, lines 759-768

**Status:** Resolved

---

## Issue 20 — Pixel-level diagnostic maps vs. area-level ensemble

*Must answer:* Make explicit that the ensemble operates at area level and does not generate a corrected spatial classification.

*Cross-ref:* Issue 19

**The comments:**

**Reviewer 1 — comment 6**

> Also distinguish the pixel-level diagnostic maps from the area-level ensemble, which does not itself generate a corrected spatial classification.

**Response:**

We removed the stacked ensemble, so the distinction between an area-level ensemble and pixel-level maps no longer arises. Figure 4 now presents only pixel-level classifier disagreement and classifier consensus maps; there is no area-level ensemble.

**Changes:**

- Removed the ensemble sections and claims.
- Renamed the persistence score to classifier consensus score and updated the Figure 4 caption.

**Where:** Figure 4, p. 20; Section 2.3, pp. 10-11, lines 358-406

**Status:** Resolved

---

## Issue 21 — Mann–Kendall: seasonality, serial dependence, Sen confidence intervals, testing differences

*Must answer:* Seasonal or autocorrelation-adjusted MK; Sen slopes with CIs; a direct test of classifier differences.

*Cross-ref:* Issue 22

**The comments:**

**Reviewer 1 — comment 7**

> Account for seasonality and serial dependence in the monthly Mann-Kendall analysis, report Sen slopes with confidence intervals, and test classifier differences directly. A significant trend in one series and a nonsignificant trend in another do not establish a significant difference between them.

**Reviewer 3 — Major 10**

> Is the conventional Mann-Kendall test appropriate for the monthly water-area time series? (Page 10, Lines 3-6; Page 13, Lines 6-14; Page 14, Lines 1-12, Table 3) The monthly water-area series exhibits considerable seasonality and potentially temporal autocorrelation. These characteristics may affect the significance of the conventional Mann-Kendall test. Have the authors investigated these effects? I suggest investigating whether the reported trend significance remains consistent when using a seasonal or autocorrelation-adjusted Mann-Kendall test, as appropriate. Furthermore, a significant trend in one classifier and a non-significant trend in another does not necessarily indicate that their trends are significantly different. Reporting and comparing Sen's slopes with confidence intervals would strengthen this interpretation.

**Response:**

We repeated the trend analysis with checks for seasonality, serial dependence and classifier differences. Annual Mann-Kendall and Sen slopes (ha/yr, 95% CI): CART 156.2 (112.0-209.3), p = 0.0002; MD 69.2 (48.9-108.7), p = 0.0008; Gaussian NB 51.8 (4.1-123.1), p = 0.0335; RF 107.4 (73.2-150.1), p = 0.0005. Conventional monthly trends were significant for CART (p < 0.0001), MD (p = 0.0101) and RF (p = 0.0022); Gaussian NB monthly tau was 0.080, p = 0.1708 (positive but non-significant).

Seasonal Mann-Kendall tests were significant for CART (p = 3.1e-14), MD (p = 8.5e-10), Gaussian NB (p = 0.0069) and RF (p = 1.7e-8). Seasonal anomalies had lag-1 ACF of 0.39-0.50 (Ljung-Box p < 0.001). After lag-1 prewhitening, trends remained significant for CART (p = 0.00074), MD (p = 8.9e-5) and RF (p = 0.0035), but not for Gaussian NB (p = 0.142). Seasonal Sen slopes were positive for all classifiers (31.7-113.4 ha/yr).

Direct tests on annual difference series showed CART had a steeper trend than MD (+83.5 ha/yr, 95% CI 49.0-109.6), Gaussian NB (+122.3, 44.5-166.3) and RF (+50.9, 25.8-77.8); MD, NB and RF did not differ significantly from each other (MD-NB +28.8, -21.5 to 68.5; MD-RF -31.4, -74.1 to 0.7; NB-RF -71.6, -117.1 to 10.6 ha/yr).

**Changes:**

- Added seasonal Mann-Kendall, lag-1 prewhitened tests, Sen slopes with 95% CIs and pairwise difference tests to Methods/Results.
- Added Supplementary Table S3 (trend robustness) and Supplementary Table S4 (pairwise differences).

**Where:** Methods Section 2.4, p. 12, lines 419-443; Results Section 3.1, pp. 15-16, lines 534-544; Discussion Section 4.2.1, p. 24, lines 774-797; Supplementary Tables S3-S4, p. 9

**Status:** Resolved

---

## Issue 22 — GAM diagnostics: fitting settings, residual dependence, concurvity, rainfall lags

*Must answer:* Fitting settings, concurvity statistics, residual diagnostics and a rainfall-lag analysis.

*Cross-ref:* Issue 21, Issue 23

**The comments:**

**Reviewer 1 — comment 7**

> For the GAMs, report fitting settings, residual dependence, concurvity and model diagnostics; examine rainfall lags and seasonal anomalies.

**Response:**

We reported the GAM fitting settings and diagnostics and added a rainfall-lag analysis. All four GAMs were fitted in R 4.4.1 (mgcv 1.9-1) with Gaussian errors, REML smoothing selection, thin-plate splines and k = 10. The main analysis, Table 4, Supplementary Table S5 and Supplementary Figure S3 use the coverage-scaled monthly series; raw-series fits were retained as a sensitivity comparison.

Diagnostics for the coverage-scaled fits: all smooth terms passed k.check (minimum p = 0.45). Worst concurvity was modest (0.42; maximum smooth-pair value 0.37). Residual lag-1 ACF was -0.08 (CART), -0.003 (MD), -0.05 (Gaussian NB) and -0.02 (RF); Ljung-Box(12) p-values were 0.265, 0.958, 0.957 and 0.562, so residual dependence was not significant. After coverage scaling, rainfall at lag 0 had the lowest AIC for all four classifiers (precipitation p < 0.001); in the raw series the strongest lag was 2 months (CART p = 0.0015, MD p = 0.016, NB p < 0.001, RF p = 0.039). Seasonal-anomaly correlations with precipitation were positive (r = 0.49-0.53, p < 0.001) and correlations with temperature were near zero (r = -0.11 to -0.05, p = 0.211-0.586).

Table 4 and Supplementary Figure S3 were updated to the coverage-scaled REML k = 10 fits. Temperature was significant and negative for all classifiers (F = 19.85-61.06, p < 0.001; EDF = 1.00-2.93) and precipitation terms were significant for all classifiers (F = 10.26-67.59, p < 0.001; EDF = 1.00-7.87). In the raw series, precipitation was non-significant for CART/MD/RF (p = 0.230-0.541) and significantly negative for Gaussian NB (p = 0.0011).

**Changes:**

- Added GAM settings, diagnostics and rainfall-lag results to Methods and Results, and updated them to the coverage-scaled fits.
- Updated Table 4, Supplementary Table S5 and Supplementary Figure S3 to the coverage-scaled REML k = 10 fits (Gaussian NB row and diagnostics updated).
- Updated the GAM analysis script `02-outputs/tables/Issue22_gam_diagnostics.R` to fit both raw and coverage-scaled series and export the model statistics and diagnostics.

**Where:** Results §3.3, pp. 19-23, lines 616-739; Table 4, p. 21; Discussion §4.2.2, p. 25, lines 810-827; Supplementary Table S5, p. 9; Supplementary Figure S3, p. 3

**Status:** Resolved

---

## Issue 23 — Temperature association is not a causal driver; river regulation and inflows

*Must answer:* Rewrite from “driver” to “association”, and add river regulation, inflows and urban water management as candidate explanations.

*Cross-ref:* Issue 21, Issue 22

**The comments:**

**Reviewer 1 — comment 7**

> Consequently, consistent negative temperature associations do not demonstrate temperature-driven evaporative loss. Consider river regulation, inflows and urban water management, and temper causal and generalization claims.

**Reviewer 3 — Major 9**

> Can temperature alone be identified as the dominant hydrological driver based on the current analysis? (Page 12, Lines 9-18; Page 17, Lines 15-31; Page 18, Lines 2-15; Page 27, Lines 22-30) The reported statistical relationship between temperature and water area does not necessarily establish a causal relationship. Seasonal effects, cloud contamination, antecedent rainfall, evaporation, and human water-management activities may also influence the observed patterns. In particular, the potential influence of barrage operations and upstream water releases deserves attention. I suggest distinguishing statistical climate associations from actual hydrological drivers.

**Response:**

We agree that observational regression and GAM results do not establish temperature as a causal hydrological driver. We have replaced “driver/control” language with “association/covariate” throughout the manuscript, renamed the relevant subsubsection “Climate Sensitivity and Covariate Attribution”, and added explicit caveats that seasonal effects, cloud contamination, antecedent rainfall, barrage and reservoir regulation, upstream inflows and urban water management are plausible alternative explanations that cannot be separated with the available data.

**Changes:**

- Replaced causal “driver/control” wording with “association/covariate” in the Abstract (pp. 1-2), §2.1.2 (p. 8), §3.3 (pp. 19-23), Supplementary Figure S5 caption (p. 4), §4.2.2 (p. 25) and §5 (pp. 27-28) (blue text).
- Renamed §4.2.2 to “Climate Sensitivity and Covariate Attribution” (blue text).
- Added non-causality caveats in §3.3 and §4.2.2 naming seasonal effects, cloud contamination, antecedent rainfall, barrage/reservoir regulation, upstream inflows and urban water management as plausible alternatives (blue text).

**Where:** Abstract, pp. 1-2, lines 27-34; §2.1.2, pp. 7-8, lines 243-285; §3.3, pp. 19-23, lines 616-739; Supplementary Figure S5 caption, p. 4; §4.2.2, p. 25, lines 809-827; §5, pp. 27-28, lines 914-954

**Status:** Resolved

---

## Issue 24 — Temperature coefficient discrepancy: Supplementary Figure S5c (−65 to −100) vs. §3.3 (−0.60 to −1.05)

*Must answer:* Resolve the units and scaling, and correct the text or the figure.

*Cross-ref:* Issue 37

**The comments:**

**Reviewer 1 — comment 8**

> Figure 9c plots temperature coefficients of approximately −60 to −100, whereas Section 3.3 reports −0.60 to −1.05 ha per degree Celsius.

**Reviewer 2 — §4.2 Contradiction in Climate Sensitivity Values**

> Contradiction in Climate Sensitivity Values. There is a notable discrepancy between Figure 9c and the text in Section 3.3. In Section 3.3, the text reports linear regression coefficients as "evaporative loss for temperature (−0.60 to −1.05 ha °C⁻¹) and... negative precipitation responses (−0.17 to −1.00 ha per mm month⁻¹)". However, looking at Figure 9c, the Temperature y-axis spans from 0 to -100 (with bars around -65 to -100 ha °C⁻¹), whereas the Precipitation y-axis spans 0.00 to -1.00 (with bars around -0.21 to -1.05 ha per mm month⁻¹). The authors appears to have misquoted the temperature slope values by two orders of magnitude.

**Reviewer 2 — Summary — Major Corrections, item 1**

> Resolve the Temperature Regression Coefficient Discrepancy (Section 3.3 vs. Figure 9c). Correct the text in Section 3.3 where temperature coefficients are reported as −0.60 to −1.05 ha °C⁻¹, which contradicts Figure 9c (~ −65 to −100 ha °C⁻¹).

**Response:**

We thank the reviewer for identifying this discrepancy. We re-checked the fitted linear coefficients and corrected §3.3 to match Supplementary Figure S5c. In the regenerated figure, based on the seed-42 monthly series, the temperature coefficients range from −154.7 to −291.4 ha °C⁻¹ (p < 0.001) and the precipitation coefficients from −1.99 to −0.02 ha per mm month⁻¹, all on the same plotted units as the text. The negative precipitation coefficients in the raw series became positive after coverage correction (Supplementary Table S2).

**Changes:**

- Corrected temperature coefficients in §3.3 to −154.7 to −291.4 ha °C⁻¹ (blue text).
- Corrected precipitation coefficients in §3.3 to −1.99 to −0.02 ha per mm month⁻¹ (blue text) and added the coverage-check results.
- Regenerated Supplementary Figure S5 from the seed-42 series with the corrected coefficient units and values; precipitation robustness (ρ = 0.78) and temperature robustness (ρ = 2.91) are now shown.

**Where:** §3.3, p. 23, lines 725-739; Supplementary Figure S5, p. 4

**Status:** Resolved

---

## Issue 25 — Bland–Altman: numerical bias and limits of agreement

*Must answer:* Report mean bias and LoA for every classifier pair, with an explanation of the magnitude-dependent pattern.

*Cross-ref:* Issue 15

**The comments:**

**Reviewer 1 — comment 8**

> Figure 5’s caption does not match its displayed colors and contours, and Figure 3 needs numerical bias and limits of agreement with an explanation of magnitude-dependent variation.

**Reviewer 3 — Minor 7**

> Page 11, Lines 6-18; Page 12, Figure 3 - Bland-Altman analysis Please report the numerical mean bias and limits of agreement for each classifier pair in the Bland-Altman analysis.

**Response:**

We computed Bland-Altman statistics for all six classifier pairs from the 135 monthly values (Supplementary Table S6):

- CART-MD: bias 874.2 ha (95% CI 745.4-1003.1), limits of agreement -609.6 to 2358.1 ha, 44.1% bias.
- CART-NB: bias 247.7 ha (30.0-465.3), limits -2258.2 to 2753.6 ha, 10.79% bias.
- CART-RF: bias 803.6 ha (735.1-872.1), limits 14.7 to 1592.5 ha, 39.8% bias.
- MD-NB: bias -626.5 ha (-775.1 to -478.0), limits -2336.9 to 1083.8 ha, -33.70% bias.
- MD-RF: bias -70.6 ha (-175.8 to 34.6), limits -1281.6 to 1140.4 ha, -4.46% bias.
- NB-RF: bias 555.9 ha (358.7-753.2), limits -1715.4 to 2827.3 ha, 29.34% bias.

Bias depended on water-area magnitude: correlation between difference and pair mean was 0.49, -0.11, 0.27, -0.58, -0.42 and 0.22 for CART-MD, CART-NB, CART-RF, MD-NB, MD-RF and NB-RF (all p < 0.05 except CART-NB p = 0.202). The slopes of difference against pair mean were 0.32, -0.11, 0.08, -0.42, -0.23 and 0.20. The text reports these values and explains the magnitude-dependent pattern. Supplementary Figure S2 was regenerated from the seed-42 monthly water-area series using the same six-panel layout and figure size as the original; the bias and limits of agreement are reported in Supplementary Table S6.

**Changes:**

- Replaced the generic Bland-Altman paragraph with numerical bias, 95% CI, limits of agreement, % bias and magnitude-dependence results.
- Updated the Discussion interpretation with the new biases and magnitude trends.
- Added Supplementary Table S6 with all six pairs.
- Regenerated Supplementary Figure S2 from the seed-42 monthly series using the original six-panel layout and 8 × 6 inch figure size; source and plotted data are in `02-outputs/figures/FigureS2_bland_altman/`.

**Where:** Results Section 3.1, pp. 13-14, lines 494-507; Discussion Section 4.2.1, pp. 24-25, lines 798-808; Supplementary Table S6, p. 9; Supplementary Figure S2, p. 2

**Status:** Resolved

---

## Issue 26 — Duplicate equation numbering

*Must answer:* Renumber, and restore the missing operators (summation, integral, fractions, subscripts).

**The comments:**

**Reviewer 1 — comment 8**

> Correct the duplicated equation numbering and provide the analysis code, sample metadata, monthly series, masks and exclusion log in an accessible repository.

**Reviewer 2 — §4.1 Equation Numbering Mismatch**

> Equation Numbering Mismatch. In Section 3.3, the GAM model formula is labeled as (11), duplicating Equation (11) (ensemble error variance) in Section 2.1.3. All subsequent equation references must be checked for consistency.

**Reviewer 2 — Summary — Minor Corrections, item 2**

> Fix Equation Numbering and Typesetting. Renumber the duplicate Equation (11) in Section 3.3 to Equation (12) and restore missing mathematical operators (summation \(\sum \), integral \(\int \), fractions, and subscripts) across Sections 2.1.1–2.1.3.

**Reviewer 3 — Minor 12**

> Page 7, Eq. (11); Page 17, Lines 8-14 - Equation numbering Please check the equation numbering, mathematical notation, and consistency of variable definitions throughout the manuscript. For example, the GAM formulation on Page 17 is also numbered Eq. (11), although this equation number has already been used on Page 7.

**Response:**

We have checked the equation numbering and mathematical notation throughout. The classifier-specific GAM in §3.3 is now numbered Eq. (12); the earlier equations in §2.1.1–§2.1.2 are numbered sequentially (1–11); and the summation, integral, fraction and subscript operators have been restored in the typeset equations. All in-text equation references were rechecked against the numbered equations.

**Changes:**

- GAM formulation in §3.3 numbered Eq. (12); sequential numbering of Eqs. (1)-(12) verified (p. 19, line 620).
- Restored summation, integral, fraction and subscript notation in Eqs. (1)–(12) in the LaTeX manuscript.
- Rechecked in-text equation cross-references.

**Where:** §2.1.1-§2.1.2, pp. 5-8, lines 167-287 (Eqs. 1-11); §3.3, p. 19, line 620 (Eq. 12)

**Status:** Resolved

---

## Issue 27 — Code, data and metadata availability

*Must answer:* A repository DOI containing scripts, monthly series, masks, sample metadata and the exclusion log.

*Cross-ref:* Issue 29

**The comments:**

**Reviewer 1 — comment 8**

> Correct the duplicated equation numbering and provide the analysis code, sample metadata, monthly series, masks and exclusion log in an accessible repository.

**Reviewer 2 — Summary — Minor Corrections, item 4**

> Ensure Data and Code Availability Compliance. Scientific Reports enforces strict reproducibility standards; consider depositing the Google Earth Engine scripts and derived monthly time series in an open repository (e.g., Zenodo or GitHub) rather than stating they are available only upon request.

**Response:**

We deposited the analysis code and derived data in a public Zenodo repository at https://doi.org/10.5281/zenodo.25557047. The archive contains the Google Earth Engine and Python analysis scripts, derived monthly water-area series, monthly valid-area coverage data, sample metadata, spatial-validation data and the exclusion log. We also updated the Data availability statement in the manuscript to cite the repository DOI.

**Changes:**

- Added a public Zenodo repository (https://doi.org/10.5281/zenodo.25557047) containing the analysis scripts, derived monthly water-area series, valid-area coverage data, sample metadata, spatial-validation data and exclusion log.
- Updated the Data availability statement in the Declarations to cite the repository DOI.

**Where:** Declarations, Data availability, p. 28, lines 962-968; Zenodo repository DOI: https://doi.org/10.5281/zenodo.25557047

---

## Issue 28 — Currency of the literature

*Must answer:* Add recent work on surface-water classification, classifier uncertainty and ensemble learning, and make the review critical rather than descriptive.

*Cross-ref:* Issue 08, Issue 38

**The comments:**

**Reviewer 2 — §6.1 Up-to-Date Literature**

> Up-to-Date Literature. The reference list is thorough and well-aligned with current trends in geospatial hydrology and machine learning uncertainty. Out of 56 references, 25 were published between 2020 and 2026 (including recent works such as Gaines et al., 2026; Shi et al., 2025; Scornet, 2023; Li et al., 2022; Saharwardi et al., 2022; Ullah et al., 2022), alongside foundational papers in remote sensing indices (McFeeters, 1996; Xu, 2006) and machine learning (Breiman, 2001; Otsu, 1979).

**Reviewer 3 — Major 1**

> Does the Introduction adequately reflect recent developments in satellite-based surface water monitoring and uncertainty quantification? (Page 2, Lines 15-49; Page 3, Lines 1-38) Although the authors provide a reasonable scientific background, much of the methodological discussion relies on relatively old literature. While foundational references should be retained, I suggest reviewing more recent studies on surface water classification, classifier uncertainty, and ensemble learning. The current literature review is largely descriptive and would benefit from a more critical discussion of existing methods and their limitations.

**Response:**

We added recent and more critical literature to the Introduction. The revised text cites recent studies on why classification accuracy depends on model choice and spatial resolution (Shi et al., 2025; Gaines et al., 2026), why product-derived trends can differ among plausible methods even when each product is internally consistent (Quayson et al., 2026), and why spatial validation against simple baselines and cautious use of spectral-threshold proxies are needed (Quayson et al., 2026). The paragraph now states clearly that these studies rarely connect model choice to downstream hydrological indicators, which is the gap addressed here.

**Changes:**

- Added a critical paragraph/sentences with recent references in the Introduction (blue text).
- Kept the existing foundational references and the three recent references added earlier.

**Where:** Section 1 Introduction, p. 3, lines 111-116

**Status:** Resolved

---

## Issue 29 — Journal formatting: numbered references, abstract length, display-item cap, section numbers

*Must answer:* Convert to numbered Nature style, trim the abstract to ≤ 200 words, reduce to ≤ 8 display items, remove section numbers.

*Cross-ref:* Issue 30

**The comments:**

**Reviewer 2 — §2 (abstract length)**

> The current abstract is ≈235 words (+35 words) .

**Reviewer 2 — §2 (supplementary figures)**

> Moving several supplementary diagnostic plots (e.g., Figures 2, 3, 8, or 10) to a Supplementary Information file is strongly advised.

**Reviewer 2 — §2 (citation style)**

> The manuscript currently uses author-year (APA-style) inline citations. Scientific Reports strictly requires Nature-style numbered citations (superscript or square brackets, ordered sequentially by appearance) and caps references at roughly 60.

**Reviewer 2 — §6.2 Formatting**

> Formatting. As noted above, the entire reference list and in-text citations must be converted from APA style to Scientific Reports' mandatory numbered square-bracket style.

**Reviewer 2 — Summary — Minor Corrections, item 1**

> Conform to Scientific Reports Formatting Guidelines. Convert citations and references to numbered Nature style (≤ 60 references), trim the Abstract to ≤ 200 words, remove section numbers, and consolidate display items to ≤ 8 in the main manuscript by moving supporting figures/tables to Supplementary Information.

**Response:**

We addressed the formatting points. The abstract has been shortened from 236 to 152 words (below the 200-word limit). Section numbering has been removed with secnumdepth = 0. Citations already use the numbered Nature-style sn-nature format and the reference count remains below the journal limit. The main text now has 8 display items: Figures 1-4 and Tables 1-4. Diagnostic plots are in the Supplementary Material as Supplementary Figures S1-S6 (workflow schematic, Bland-Altman plots, GAM smooths, phase-space plot, climate-metric summary and the geographically withheld validation), and supporting tables are Supplementary Tables S1-S9.

**Changes:**

- Shortened the Abstract to 152 words.
- Removed section numbers.
- Placed diagnostic figures in Supplementary Figures S1-S6 and supporting tables in Supplementary Tables S1-S9, leaving Figures 1-4 and Tables 1-4 in the main text (8 display items).
- Confirmed numbered citations and reference count within the limit.

**Where:** Abstract, pp. 1-2, lines 17-36; Introduction, p. 3, lines 111-116; Supplementary Tables S1-S9, pp. 7-11; Supplementary Figures S1-S6, pp. 2-5; References, pp. 29-33, lines 974-1132

**Status:** Resolved

---

## Issue 30 — Typographical and grammatical corrections

*Must answer:* A fixed list, item by item.

**The comments:**

**Reviewer 2 — §1 (item 1)**

> In Section 3.1, "Restrict the record to Landsat-8 ensures sensor homogeneity" should be "Restricting the record to Landsat-8...".

**Reviewer 2 — §1 (item 2)**

> In Section 3.1, "On other hand, the Random Forest (RF) classifier..." should be "On the other hand...".

**Reviewer 2 — §1 (item 3)**

> In Section 3.2, "Classifier Theoritical Geometry" in the Figure 5 legend contains a spelling error ("Theoretical").

**Reviewer 2 — §1 (item 4)**

> In Figure 2, "Classifiter Specific Climate Sensitivity" contains a spelling error ("Classifier-Specific") and a stray quotation mark appears after "Stack Bands B2-B7"".

**Reviewer 2 — Summary — Minor Corrections, item 3**

> Correct Typographical Errors in Figures and Text. Fix "Theoritical" in Figure 5, "Classifiter" and the stray quotation mark in Figure 2, and minor grammatical slips in Section 3.1.

**Response:**

We corrected the grammatical slip in §3.1 (“Restrict the record…” changed to “Restricting the record…”) and reworded the sentence noted for “On other hand”. We also corrected the figure artwork. Supplementary Figure S1 was regenerated: “Classifiter Specific Climate Sensitivity” is corrected to “Classifier-Specific Climate Sensitivity”, the stray quotation mark after “Stack Bands B2–B7” is removed, and the outdated “Ensemble Prediction” box is replaced with “Disagreement & Consensus Maps” to match the current manuscript. The Figure 3 legend was corrected when the figure was regenerated from the seed-42 models (“Theoritical” removed). The Supplementary Figure S1 caption now reads “The diagram shows the four machine-learning classifiers used.”

**Changes:**

- §3.1: “Restrict the record…” changed to “Restricting the record…” (blue text, p. 13, lines 453-454); the sentence noted for “On other hand” was reworded.
- Supplementary Figure S1 regenerated with corrected labels and terminology (p. 2); caption corrected (blue text, p. 2).
- Figure 3 regenerated from the seed-42 models; the old “Theoritical” legend error is removed (p. 18).

**Where:** §3.1, p. 13, lines 453-454; Figure 3, p. 18; Supplementary Figure S1, p. 2

**Status:** Resolved

---

## Issue 31 — The 70 % cloud-cover threshold: justification and sensitivity

*Must answer:* Why 70 %, and a sensitivity analysis across thresholds.

*Cross-ref:* Issue 02

**The comments:**

**Reviewer 3 — Minor 2**

> Page 9, Lines 12-20; Page 26, Lines 32-36 - Cloud-cover threshold How was the 70% cloud-cover threshold selected? Has the sensitivity of water-area estimation to this threshold been investigated?

**Response:**

We added a justification for the 70% cloud-cover threshold and tested sensitivity across 50%, 60%, 70%, 80% and 90%. The 70% threshold balances retaining enough scenes for monthly composites against excluding heavily clouded scenes. For each threshold we rebuilt monthly composites, resampled point-month observations with the same seed-42 split, retrained the classifiers and recomputed monthly water-area series, accuracy and coverage (Supplementary Table S8).

Mean water areas changed by less than about 4% relative to the 70% threshold: CART 2392-2502 ha, MD 1521-1602 ha, Gaussian NB 2129-2252 ha, RF 1572-1673 ha. Overall accuracy for CART, MD and RF remained 92.9-94.3% and annual trends for all four classifiers remained significant at every threshold (annual p = 0.0001-0.0335); the Gaussian NB monthly trend stayed positive but non-significant (p = 0.153-0.185). Thus the main conclusions are not sensitive to the 70% choice.

**Changes:**

- Added the threshold justification and sensitivity design to Methods (p. 11, lines 383-386).
- Added the 50%-90% sensitivity results to the Discussion (p. 24, lines 788-797); added Supplementary Table S8 with mean water areas for all four classifiers, valid fractions, accuracy ranges and annual trend p-value ranges across thresholds.

**Where:** Methods, p. 11, lines 383-386; Discussion, p. 24, lines 788-797; Supplementary Table S8, p. 10

**Status:** Resolved

---

## Issue 32 — Landsat preprocessing: reflectance scaling, cloud masking, index formulas

*Must answer:* Full preprocessing chain with the actual index formulas used.

*Cross-ref:* Issue 02

**The comments:**

**Reviewer 3 — Minor 1**

> Page 7, Lines 37-44; Page 8, Lines 1-2 - Landsat preprocessing Please provide more details regarding the Landsat preprocessing procedure, including reflectance scaling, cloud masking, and the calculation of water indices.

**Response:**

We have expanded §2.2 to describe the preprocessing chain explicitly: Landsat 8 OLI/TIRS Collection 2 Level 2 Tier 1 surface reflectance; scene filtering at cloud cover below 70%; QA_PIXEL cloud (bit 3) and cloud-shadow (bit 4) masking; Collection 2 reflectance scaling (multiplicative factor 0.0000275, additive offset −0.2); and the index formulas NDWI = (B3 − B5)/(B3 + B5) and MNDWI = (B3 − B6)/(B3 + B6).

**Changes:**

- Added preprocessing details to §2.2: cloud-cover filtering, QA_PIXEL bit masks 3 and 4, Collection 2 reflectance scaling factors, and explicit NDWI/MNDWI formulas (blue text).

**Where:** §2.2, pp. 8-9, lines 304-319

**Status:** Resolved

---

## Issue 33 — Manual quality control and image-exclusion criteria

*Must answer:* The QC procedure, the criteria, and how many scenes were rejected at each step.

*Cross-ref:* Issue 04

**The comments:**

**Reviewer 3 — Minor 3**

> Page 9, Lines 17-20 - Manual quality control Please provide further details regarding the manual quality-control procedure and the criteria used to exclude satellite images.

**Response:**

We clarified the quality-control procedure and corrected the sentence that implied subjective manual scene exclusion.

Manual visual checking was applied to the reference points. The points were generated from a Sentinel-2 median composite for 2021-2023 (scenes with cloud cover below 20%; SCL classes 4-7 retained), using MNDWI thresholds of >0.0 for water and <-0.1 for non-water, stratified sampling at 10 m with seed 123, and 250 water + 250 non-water candidates. After plotting, spatially overcrowded candidates were removed; remaining points were checked visually against the imagery and local knowledge of Ahmedabad water bodies. The final set has 150 water and 150 non-water points (300 of the 500 candidates). Local knowledge included the Sabarmati Riverfront (built from 2005 and opened in phases from August 2012), which holds water year-round even when the river itself is dry.

Image/scene exclusion was rule-based and reproducible: Landsat-8 scenes with cloud cover of 70% or more were excluded, cloud and cloud-shadow pixels were masked using QA_PIXEL bits 3 and 4, and months with no remaining scenes were omitted. A total of 427 Landsat-8 scenes passed the scene-level filter and produced the 135 monthly median composites used in the analysis. The nine excluded months are January-March 2013 (before Landsat-8 data were available), July 2013, July-August 2016, July-August 2018 and July 2023 (no scenes passed the cloud-cover filter).

**Changes:**

- Replaced the manual-QC sentence in Section 2.3 with the actual reproducible scene/cloud screening procedure (blue text).
- Added the reference-point generation, visual checking and local-knowledge description to Section 2.3 (blue text, pp. 9-10, lines 320-331).

**Where:** Section 2.3, pp. 9-10, lines 320-331

**Status:** Resolved

---

## Issue 34 — Map readability and enlarged insets of high-disagreement areas

*Must answer:* Improved legends plus insets for selected high-disagreement zones.

*Cross-ref:* Issue 15

**The comments:**

**Reviewer 3 — Minor 8**

> Page 16, Figure 6 - Spatial disagreement maps Please improve the readability of the maps and legends. Including enlarged views of selected high-disagreement areas would help readers understand the spatial characteristics of classifier disagreement.

**Response:**

We thank the reviewer for this suggestion. We regenerated the disagreement and consensus map figure from the seed-42 classifiers on the cloud-masked August 2020 composite and improved its readability. Each panel now has its own legend, and panel (a) includes a north arrow and a 10 km scale bar. Panel (d) is labelled "Classifier consensus score P(x)" and uses a three-class legend (dry consensus, classifier-dependent 0 < P < 1, and unanimous water). We also added two enlarged views of selected high-disagreement areas: region 1 in the eastern urban area and region 2 in the central riverfront area, each 0.05° × 0.05°. The boxes are marked on both maps (panels c and d), and the enlarged disagreement maps are shown in panels (e) and (f) with 2 km scale bars. The caption now describes all panels, the legends, the white cloud-masked areas and the enlarged views.

**Changes:**

- Replaced Figure 4 with a new version built from the seed-42 classifiers on the cloud-masked August 2020 composite.
- Renamed panel (d) and its legend to "Classifier consensus score P(x)" with dry consensus, classifier-dependent (0 < P < 1) and unanimous water classes.
- Added panel-specific legends, a north arrow and a 10 km scale bar in panel (a), and 2 km scale bars in the enlarged views.
- Added enlarged high-disagreement views for region 1 (eastern urban area) and region 2 (central riverfront area), marked with boxes on panels (c) and (d).
- Updated the Figure 4 caption and the Section 3.2 description to match the new panels, legends, colours and insets.

**Where:** Section 3.2, pp. 17-19, lines 587-606; Figure 4 and caption, p. 20

**Status:** Resolved

---

## Issue 35 — XGBoost feature importance is not physical importance

*Must answer:* Temper the interpretation of Figure 11c.

*Cross-ref:* Issue 09

**The comments:**

**Reviewer 3 — Minor 10**

> Page 23, Figure 11(c); Page 24, Lines 3-7 - Feature importance A high XGBoost feature importance does not necessarily indicate greater physical importance. Please interpret the feature importance results more cautiously.

**Response:**

We removed the XGBoost stacked ensemble, Figure 11 and the feature-importance analysis from the manuscript. No XGBoost feature-importance result or interpretation remains.

**Changes:**

- Removed the XGBoost feature-importance discussion, Figure 11 and Table 5.

**Where:** N/A - ensemble and Figure 11 removed

**Status:** Resolved

---

## Issue 36 — Deep learning (U-Net/CNN) and GEOBIA were not compared

*Must answer:* Why they were omitted, and a Discussion paragraph on what they would and would not change.

**The comments:**

**Reviewer 2 — §5.2 Missing Methodological Context**

> Missing Methodological Context. Given the paper's focus on classifier-dependent uncertainty, the Discussion should briefly address why modern deep learning segmentation architectures (e.g., U-Net, CNNs) or object-based methods (GEOBIA)—which are introduced in Section 1 as superior at handling urban shadows and mixed 30 m pixels—were omitted from the experimental comparison.

**Response:**

We added a Discussion paragraph explaining why U-Net/CNN architectures and GEOBIA were not included in the empirical comparison: they alter the representation and spatial support of classification and require larger training sets or segmentation tuning, so differences would conflate decision-boundary geometry with representation, contextual information and training-data effects. The paragraph notes that such methods would plausibly improve shadow and mixed-pixel handling and absolute accuracy but would not eliminate classifier-dependent uncertainty among plausible models, and identifies their evaluation within the same framework as future work.

**Changes:**

- Added a Discussion paragraph in §4.3 on the omission of deep-learning and object-based classifiers and what they would and would not change (blue text, p. 26).

**Where:** §4.3, p. 26, lines 875-887

**Status:** Resolved

---

## Issue 37 — Conclusions are stronger than the evidence supports

*Must answer:* Rewrite the conclusions around reduced uncertainty, dominant drivers and hydrological reliability.

*Cross-ref:* Issue 01, Issue 23

**The comments:**

**Reviewer 3 — Minor 13**

> Page 27, Lines 10-40 - Conclusions Several conclusions appear stronger than the available evidence supports. In particular, claims regarding reduced hydrological uncertainty, dominant climatic drivers, and improved hydrological reliability should be reconsidered.

**Editor — Decision letter**

> We invite you to revise your paper, carefully addressing the comments from the reviewers and the editor. Please ensure the results are accurately reported, any overstated conclusions are rewritten and the limitations of the work fully explained.

**Response:**

We rewrote the Conclusions to match the evidence now presented. The XGBoost ensemble, the second hypothesis and all claims about reduced hydrological uncertainty or improved hydrological reliability have been removed. The Conclusion now states that the results support the single classifier-disagreement hypothesis, reports all four significant increasing trends after cloud-cover checks, describes the negative precipitation response as a cloud-masking artifact, and presents the temperature association as statistical rather than causal, with the limitations retained.

**Changes:**

- Removed the second hypothesis, ensemble claims and 40.4%/52.4% improvements from the Conclusion and Abstract.
- Rewrote the Conclusion around classifier disagreement, coverage correction and observational limitations.
- Kept the caution that reservoir/barrage operations, upstream inflows, urban water management and seasonal effects cannot be separated.

**Where:** Conclusion, pp. 27-28, lines 914-954; Section 4.3, pp. 26-27, lines 869-913

**Status:** Resolved

---

## Issue 38 — Three recommended publications

*Must answer:* Where each was cited, if at all, and why — or why not.

**The comments:**

**Reviewer 1 — comment 9**

> Relevant literature. Please strengthen the discussion of validation, structural uncertainty and hydrological interpretation. The following publications are relevant candidates for those specific issues; consider citing them where they substantively support the revised discussion. Spatially Validated Machine Learning Flood Susceptibility Assessment in the Volta River Basin Using Extreme Rainfall and Multi-Source Geospatial Data. Hydrology, 13(10), 268. https://doi.org/10.3390/hydrology13100268 (Spatial validation and comparison with a parsimonious baseline.) Spatiotemporal Evaluation and Uncertainty Assessment of Multi-Source Evapotranspiration Products Across Hong Kong: Implications for Mai Po Wetland Water-Balance Monitoring. Water, 18(15), 1897. https://doi.org/10.3390/w18151897 (Product-dependent trends and the distinction between consistency and accuracy.) Environmental Stress and Relative Hydrological Connectivity Across the Mai Po-Inner Deep Bay Wetland System Using Multi-Source Remote Sensing. Geomatics, 6(5), 121. https://doi.org/10.3390/geomatics6050121 (Water-threshold sensitivity and cautious interpretation of hydrological proxies.)

**Response:**

We have added the three recommended publications and cited them in the Introduction (p. 3) and Discussion §4.2.3 (p. 26) where they substantively support the discussion: the evapotranspiration study for product-dependent trends and the distinction between consistency and accuracy [47], the flood-susceptibility study for spatial validation and comparison with parsimonious baselines [48], and the wetland-connectivity study for threshold sensitivity and cautious interpretation of hydrological proxies [49].

**Changes:**

- Added three references to references.bib and cited them in the Introduction (p. 3, lines 111-116) and Discussion §4.2.3 (blue text, p. 26, lines 862-865): [47] Quayson et al., Water 18, 1897 (2026); [48] Quayson et al., Hydrology 13, 268 (2026); [49] Quayson et al., Geomatics 6, 121 (2026).
- The compiled reference list contains 57 cited entries (pp. 29-33).

**Where:** Introduction, p. 3, lines 111-116; §4.2.3, p. 26, lines 852-868; references [47]-[49], p. 32, lines 1103-1112

**Status:** Resolved

---

## Issue 39 — Figure 1 and Figure 4 map provenance and permissions

*Must answer:* Software citation with version and URL, or a CC BY permission statement.

**The comments:**

**Editor — In-house Editor Comments, point 1**

> Please can you clarify how the maps in figure FIGURE NUMBER 1 and 6 were generated? Please cite the software used to create the maps in the figure legend (including version number and URL link) if you or one of your co-authors created them. Alternatively, please cite the sources the maps have been modified from in your figure legend and provide permissions, in English, from the copyright holders, to publish the maps under a CC BY open access license.

**Response:**

We thank the editor for the clarification. The maps in Figures 1 and 4 were created by the authors rather than reproduced or modified from external copyrighted sources. We have added the software, version and URL to each figure caption: Figure 1 was created with QGIS 3.40.1-Bratislava (https://qgis.org) and Figure 4 with QGIS 3.40.4-Bratislava (https://qgis.org).

**Changes:**

- Added QGIS 3.40.1-Bratislava (https://qgis.org) provenance to the Figure 1 caption (blue text, p. 9).
- Added QGIS 3.40.4-Bratislava (https://qgis.org) provenance to the Figure 4 caption (blue text, p. 20).

**Where:** Figure 1 caption, p. 9; Figure 4 caption, p. 20

**Status:** Resolved

---

## Coverage check

Confirm nothing is missing before you split this file. Every source comment must appear here.

- **Editor** → Issue 37, Issue 39
- **R1 comment 1** → Issue 01
- **R1 comment 2** → Issue 02, Issue 03
- **R1 comment 3** → Issue 04, Issue 05, Issue 07
- **R1 comment 4** → Issue 10, Issue 11, Issue 12, Issue 13
- **R1 comment 5** → Issue 14, Issue 15, Issue 16, Issue 17, Issue 18
- **R1 comment 6** → Issue 17, Issue 19, Issue 20
- **R1 comment 7** → Issue 21, Issue 22, Issue 23
- **R1 comment 8** → Issue 15, Issue 24, Issue 25, Issue 26, Issue 27
- **R1 comment 9** → Issue 38
- **R2 §1 (item 1)** → Issue 30
- **R2 §1 (item 2)** → Issue 30
- **R2 §1 (item 3)** → Issue 30
- **R2 §1 (item 4)** → Issue 30
- **R2 §2 (abstract length)** → Issue 29
- **R2 §2 (supplementary figures)** → Issue 29
- **R2 §2 (citation style)** → Issue 29
- **R2 §3.1 Sampling Design and Spatial Autocorrelation** → Issue 11
- **R2 §3.2 Independent Validation Benchmark** → Issue 01
- **R2 §3.3 Ensemble Temporal Split** → Issue 06
- **R2 §4.1 Equation Numbering Mismatch** → Issue 26
- **R2 §4.2 Contradiction in Climate Sensitivity Values** → Issue 24
- **R2 §4.3 Seasonality vs. Cloud Cover Artifacts** → Issue 02
- **R2 §5.2 Missing Methodological Context** → Issue 36
- **R2 §6.1 Up-to-Date Literature** → Issue 28
- **R2 §6.2 Formatting** → Issue 29
- **R2 Summary — Major Corrections, item 1** → Issue 24
- **R2 Summary — Major Corrections, item 2** → Issue 02
- **R2 Summary — Major Corrections, item 3** → Issue 11
- **R2 Summary — Major Corrections, item 4** → Issue 01
- **R2 Summary — Minor Corrections, item 1** → Issue 29
- **R2 Summary — Minor Corrections, item 2** → Issue 26
- **R2 Summary — Minor Corrections, item 3** → Issue 30
- **R2 Summary — Minor Corrections, item 4** → Issue 27
- **R3 Major 1** → Issue 28
- **R3 Major 2** → Issue 08
- **R3 Major 3** → Issue 02
- **R3 Major 4** → Issue 01
- **R3 Major 5** → Issue 07
- **R3 Major 6** → Issue 09
- **R3 Major 7** → Issue 01
- **R3 Major 8** → Issue 05
- **R3 Major 9** → Issue 23
- **R3 Major 10** → Issue 21
- **R3 Major 11** → Issue 19
- **R3 Minor 1** → Issue 32
- **R3 Minor 2** → Issue 31
- **R3 Minor 3** → Issue 33
- **R3 Minor 4** → Issue 03
- **R3 Minor 5** → Issue 04
- **R3 Minor 6** → Issue 10
- **R3 Minor 7** → Issue 25
- **R3 Minor 8** → Issue 34
- **R3 Minor 9** → Issue 17
- **R3 Minor 10** → Issue 35
- **R3 Minor 11** → Issue 12
- **R3 Minor 12** → Issue 26
- **R3 Minor 13** → Issue 37

---

## Appendix A — Reviewer framing statements

Not issues; these set the tone the response letter has to answer. Reproduce them in the cover letter.

**Reviewer 2 — Confidential note to the Editor** (received by you as the author-facing attachment)

> Problematic: Existing satellite-based urban surface water studies prioritize static pixel-level accuracy metrics while neglecting how the structural biases of different machine learning classifiers distort downstream hydrological interpretations.
>
> Goal: This study aims to quantify how classifier selection alters long-term trend detection, water persistence, and climate-sensitivity attribution in a semi-arid urban environment, and to test whether a stacked ensemble can reconcile these algorithmic discrepancies.
>
> Core Methodology: Using a 12-year (2013–2024) Landsat-8 optical reflectance and water index dataset over Ahmedabad, India, the authors map monthly and annual surface water using four structurally distinct classifiers (CART, Minimum Distance, Naïve Bayes, and Random Forest). They evaluate geometric decision boundaries in the NDWI–MNDWI feature space, quantify spatial disagreement and climate sensitivity via Generalized Additive Models (GAMs) and linear regressions, and train an XGBoost stacked ensemble validated against an independent, training-free Otsu-thresholded MNDWI benchmark.
>
> Results: Although all four classifiers exceed 93% overall accuracy, they yield divergent hydrological conclusions—such as Random Forest failing to detect a statistically significant upward water trend while the other three algorithms do, and precipitation sensitivity proving highly algorithm-dependent compared to robust temperature-driven evaporation signals. Furthermore, the XGBoost stacked ensemble reduces out-of-sample prediction RMSE by 40.4% relative to an environmental-only baseline and by 52.4% relative to the best individual classifier (Random Forest).
>
> Strengths: The manuscript presents an original, mathematically grounded conceptual framework that shifts remote sensing hydrology from seeking a single "best" classifier toward classifier-robust uncertainty quantification. The validation strategy—using an algorithmically independent, training-free Otsu benchmark on a strict temporal holdout—effectively avoids circularity and demonstrates genuine predictive stabilization.
>
> Overall, the manuscript is technically sound, timely, and aligns well with the scope of Scientific Reports. However, several methodological clarifications, statistical inconsistencies, and formatting adjustments to meet Scientific Reports submission standards are necessary before the manuscript can be accepted for publication.
>
**Reviewer 3 — Overall assessment**

> Overall assessment The manuscript addresses an interesting and practically important research question: how the selection of machine learning classifiers affects the hydrological interpretation of satellite-derived surface water estimates. I appreciate the authors' attempt to move beyond conventional classification accuracy and investigate how classifier disagreement influences water-area estimation, temporal trends, and climate sensitivity. However, I have several concerns regarding the methodology, validation strategy, ensemble framework, and interpretation of the results. In particular, I am not fully convinced that the proposed ensemble framework reduces actual hydrological uncertainty rather than simply improving agreement with another classification method. Several methodological choices also require further clarification. I recommend addressing the following comments before the manuscript can be considered for publication.

**Reviewer 2 — Final recommendation**

> Revise (Major Revision required prior to acceptance).

---

## Appendix B — Things to settle before you start writing

- [ ] Is Figure 3’s MD boundary actually curved? If yes, the geometric claim in §2.1.1 is wrong and needs re-derivation, not rewriting. Settle this before answering Issues 14–18.
- [ ] Was `smileNaiveBayes` used, or a Gaussian NB? Your Methods and your code must agree (Issue 13).
- [ ] How many references are actually from 2020–2026? It is 13 of 55, not the 25 Reviewer 2 claims.
- [ ] Did you set nulls to zero before `pixelArea()`? If yes, Issues 02–04 need re-running, not re-wording.
- [ ] Can you produce a month-level inclusion table? It answers Issues 04 and 05 at once.
