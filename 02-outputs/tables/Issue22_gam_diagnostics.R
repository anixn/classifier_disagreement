# Issue 22: GAM diagnostics, concurvity, residual dependence and rainfall lags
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

dat <- clim %>% arrange(year, month) %>% mutate(time_months = row_number())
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

cat("\n================ ISSUE 22 ================\n")
for (k in c("CART", "MD", "NB", "RF")) {
  col <- paste0("wa_", k)
  d <- dat %>% filter(!is.na(.data[[col]]))
  cat("\n==================", k, "==================\n")
  cat("n =", nrow(d), "; missing =", sum(is.na(d[[col]])), "\n")

  g <- gam(as.formula(paste0(col, " ~ s(precipitation_mm_mon, k=10) + s(Temperature, k=10) + s(time_months, k=10)")),
           data = d, family = gaussian(), method = "REML")
  st <- summary(g)$s.table
  cat("GAM settings: Gaussian, REML, thin-plate smooths, k=10\n")
  print(round(st, 4))

  cat("k.check p-values:\n")
  print(round(k.check(g)[, "p-value"], 4))

  cw_full <- concurvity(g, full = TRUE)
  cw_worst <- concurvity(g, full = FALSE)$worst
  cat("Concurvity (full, matrix):\n")
  print(round(cw_full, 3))
  cat("Concurvity (worst):\n")
  print(round(cw_worst, 3))

  res <- residuals(g)
  ac <- acf(res, lag.max = 12, plot = FALSE)$acf[-1]
  lb <- Box.test(res, lag = 12, type = "Ljung-Box")
  cat("Residual lag-1 ACF:", round(ac[1], 3), "; residual Ljung-Box(12) p =", signif(lb$p.value, 4), "\n")

  # Rainfall lags 0-3: compare AIC and precipitation smooth p-value
  cat("Rainfall-lag models (precip lag 0-3):\n")
  for (lag in 0:3) {
    pcol <- if (lag == 0) "precipitation_mm_mon" else paste0("precip_lag", lag)
    g_lag <- gam(as.formula(paste0(col, " ~ s(", pcol, ", k=10) + s(Temperature, k=10) + s(time_months, k=10)")),
                 data = d, family = gaussian(), method = "REML")
    st_lag <- summary(g_lag)$s.table
    cat("  lag", lag, ": AIC=", round(AIC(g_lag), 2),
        " precip smoother p=", signif(st_lag[1, "p-value"], 4), "\n")
  }

  # Seasonal anomalies
  d2 <- dat %>% filter(!is.na(.data[[col]]))
  d2[[paste0("anom_", k)]] <- d2[[col]] - ave(d2[[col]], d2$month, FUN = function(x) mean(x, na.rm = TRUE))
  d2$precip_anom <- d2$precipitation_mm_mon - ave(d2$precipitation_mm_mon, d2$month, FUN = function(x) mean(x, na.rm = TRUE))
  d2$temp_anom <- d2$Temperature - ave(d2$Temperature, d2$month, FUN = function(x) mean(x, na.rm = TRUE))
  ct_p <- cor.test(d2[[paste0("anom_", k)]], d2$precip_anom)
  ct_t <- cor.test(d2[[paste0("anom_", k)]], d2$temp_anom)
  cat("Seasonal anomalies: cor(water, precip) =", round(ct_p$estimate, 3), " p=", signif(ct_p$p.value, 3),
      "; cor(water, temp) =", round(ct_t$estimate, 3), " p=", signif(ct_t$p.value, 3), "\n")
}
