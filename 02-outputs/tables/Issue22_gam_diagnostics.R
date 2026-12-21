# Issue 22: GAM diagnostics, concurvity, residual dependence and rainfall lags
# Fits the current seed-42 monthly series both as raw water area and after
# coverage scaling (water area / monthly valid-area fraction, Issue 02).
# Writes:
#   Issue22_gam_model_stats.csv  (EDF, Ref.df, F, p, deviance explained)
#   Issue22_gam_diagnostics.csv  (k.check, concurvity, ACF, Ljung-Box, anomalies)
#   Issue22_gam_lag_models.csv   (rainfall lag 0-3 AIC and precipitation p)
# Source: 202609_Code_Rectified/GEE_rectified/
library(readr)
library(dplyr)
library(mgcv)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
script_dir <- if (length(file_arg)) dirname(normalizePath(file_arg)) else getwd()
gee_dir <- normalizePath(file.path(script_dir, "..", "..", "202609_Code_Rectified", "GEE_rectified"))

clim <- read_csv(file.path(gee_dir, "GEE_climate_monthly.csv"), show_col_types = FALSE) %>%
  mutate(year = as.integer(year), month = as.integer(month))
cov <- read_csv(file.path(gee_dir, "RECTIFIED_monthly_coverage_seed42.csv"), show_col_types = FALSE) %>%
  mutate(year = as.integer(year), month = as.integer(month)) %>%
  select(year, month, valid_fraction)

dat <- clim %>% arrange(year, month) %>% mutate(time_months = row_number()) %>%
  left_join(cov, by = c("year", "month"))

for (k in c("CART", "MD", "NB", "RF")) {
  d <- read_csv(file.path(gee_dir, paste0("RECTIFIED_WA_", k, "_seed42.csv")), show_col_types = FALSE) %>%
    mutate(year = as.integer(year), month = as.integer(month),
           wa = as.numeric(gsub(",", "", as.character(waterArea)))) %>%
    select(year, month, wa)
  names(d)[3] <- paste0("wa_", k)
  dat <- left_join(dat, d, by = c("year", "month"))
}
dat <- dat %>% arrange(year, month) %>%
  mutate(
    precip_lag1 = dplyr::lag(precipitation_mm_mon, 1),
    precip_lag2 = dplyr::lag(precipitation_mm_mon, 2),
    precip_lag3 = dplyr::lag(precipitation_mm_mon, 3)
  )

model_stats <- list()
diag_rows <- list()
lag_rows <- list()

for (series in c("raw", "scaled")) {
  cat("\n\n==================== SERIES:", series, "====================\n")
  for (k in c("CART", "MD", "NB", "RF")) {
    col <- paste0("wa_", k)
    d <- dat %>% filter(!is.na(.data[[col]])) %>% mutate(yy = .data[[col]])
    if (series == "scaled") d$yy <- d$yy / d$valid_fraction
    cat("\n==================", k, "==================\n")
    cat("n =", nrow(d), "; missing =", sum(is.na(d$yy)), "\n")

    g <- gam(yy ~ s(precipitation_mm_mon, k=10) + s(Temperature, k=10) + s(time_months, k=10),
             data = d, family = gaussian(), method = "REML")
    st <- summary(g)$s.table
    cat("GAM settings: Gaussian, REML, thin-plate smooths, k=10\n")
    print(round(st, 4))
    cat("Deviance explained:", round(100 * summary(g)$dev.expl, 1), "%\n")

    model_stats[[paste(series, k, sep = "_")]] <- data.frame(
      series = series, classifier = k,
      term = c("Precipitation", "Temperature", "Time"),
      edf = st[, "edf"], ref_df = st[, "Ref.df"], F = st[, "F"],
      p_value = st[, "p-value"], dev_explained = summary(g)$dev.expl,
      n = nrow(d), stringsAsFactors = FALSE
    )

    set.seed(42)
    kc <- k.check(g)
    cat("k.check p-values:\n")
    print(round(kc[, "p-value"], 4))

    cw_full <- concurvity(g, full = TRUE)
    cw_worst <- concurvity(g, full = FALSE)$worst
    cat("Concurvity (full, worst):\n")
    print(round(cw_full["worst", ], 3))
    cat("Concurvity (worst smooth-pair matrix):\n")
    print(round(cw_worst, 3))

    res <- residuals(g)
    ac <- acf(res, lag.max = 12, plot = FALSE)$acf[-1]
    lb <- Box.test(res, lag = 12, type = "Ljung-Box")
    cat("Residual lag-1 ACF:", round(ac[1], 3), "; residual Ljung-Box(12) p =", signif(lb$p.value, 4), "\n")

    cat("Rainfall-lag models (precip lag 0-3):\n")
    for (lag in 0:3) {
      pcol <- if (lag == 0) "precipitation_mm_mon" else paste0("precip_lag", lag)
      g_lag <- gam(as.formula(paste0("yy ~ s(", pcol, ", k=10) + s(Temperature, k=10) + s(time_months, k=10)")),
                   data = d, family = gaussian(), method = "REML")
      st_lag <- summary(g_lag)$s.table
      cat("  lag", lag, ": AIC=", round(AIC(g_lag), 2),
          " precip smoother p=", signif(st_lag[1, "p-value"], 4),
          " edf=", round(st_lag[1, "edf"], 2), "\n")
      lag_rows[[paste(series, k, lag, sep = "_")]] <- data.frame(
        series = series, classifier = k, lag = lag,
        AIC = AIC(g_lag), precip_edf = st_lag[1, "edf"],
        precip_p = st_lag[1, "p-value"], stringsAsFactors = FALSE
      )
    }
    lags_for_k <- bind_rows(lag_rows[grep(paste0("^", series, "_", k, "_"), names(lag_rows))])
    best_lag <- lags_for_k$lag[which.min(lags_for_k$AIC)]
    best_lag_p <- lags_for_k$precip_p[lags_for_k$lag == best_lag][1]

    d2 <- d
    d2$anom <- d2$yy - ave(d2$yy, d2$month, FUN = function(x) mean(x, na.rm = TRUE))
    d2$precip_anom <- d2$precipitation_mm_mon - ave(d2$precipitation_mm_mon, d2$month, FUN = function(x) mean(x, na.rm = TRUE))
    d2$temp_anom <- d2$Temperature - ave(d2$Temperature, d2$month, FUN = function(x) mean(x, na.rm = TRUE))
    ct_p <- cor.test(d2$anom, d2$precip_anom)
    ct_t <- cor.test(d2$anom, d2$temp_anom)
    cat("Seasonal anomalies: cor(water, precip) =", round(ct_p$estimate, 3), " p=", signif(ct_p$p.value, 3),
        "; cor(water, temp) =", round(ct_t$estimate, 3), " p=", signif(ct_t$p.value, 3), "\n")

    cw_sub <- cw_worst[row.names(cw_worst) != "para", colnames(cw_worst) != "para"]
    diag_rows[[paste(series, k, sep = "_")]] <- data.frame(
      series = series, classifier = k,
      kcheck_p_precip = kc["s(precipitation_mm_mon)", "p-value"],
      kcheck_p_temp = kc["s(Temperature)", "p-value"],
      kcheck_p_time = kc["s(time_months)", "p-value"],
      concurvity_worst = max(cw_full["worst", ]),
      concurvity_pair_max = max(cw_sub[upper.tri(cw_sub)]),
      residual_acf1 = ac[1], ljung_box_p = lb$p.value,
      best_lag = best_lag, best_lag_p = best_lag_p,
      seasonal_cor_precip = ct_p$estimate, seasonal_p_precip = ct_p$p.value,
      seasonal_cor_temp = ct_t$estimate, seasonal_p_temp = ct_t$p.value,
      stringsAsFactors = FALSE
    )
  }
}

write_csv(bind_rows(model_stats), file.path(script_dir, "Issue22_gam_model_stats.csv"))
write_csv(bind_rows(diag_rows), file.path(script_dir, "Issue22_gam_diagnostics.csv"))
write_csv(bind_rows(lag_rows), file.path(script_dir, "Issue22_gam_lag_models.csv"))
cat("\nSaved Issue22_gam_model_stats.csv, Issue22_gam_diagnostics.csv and Issue22_gam_lag_models.csv\n")
