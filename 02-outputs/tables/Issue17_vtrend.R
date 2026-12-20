# Issue 17: observable trend-vulnerability metric and net area differences
# Source: 202609_Code_Rectified/GEE_rectified/
library(readr)
library(dplyr)
library(trend)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
script_dir <- if (length(file_arg)) dirname(normalizePath(file_arg)) else getwd()
gee_dir <- normalizePath(file.path(script_dir, "..", "..", "202609_Code_Rectified", "GEE_rectified"))

clim <- read_csv(file.path(gee_dir, "GEE_climate_monthly.csv"), show_col_types = FALSE) %>%
  mutate(year = as.integer(year), month = as.integer(month)) %>% select(year, month)
dat <- clim
for (k in c("CART", "MD", "NB", "RF")) {
  d <- read_csv(file.path(gee_dir, paste0("RECTIFIED_WA_", k, "_seed42.csv")), show_col_types = FALSE) %>%
    mutate(year = as.integer(year), month = as.integer(month),
           wa = as.numeric(gsub(",", "", as.character(waterArea)))) %>%
    select(year, month, wa)
  names(d)[3] <- paste0("wa_", k)
  dat <- left_join(dat, d, by = c("year", "month"))
}

annual <- dat %>% group_by(year) %>% summarise(across(starts_with("wa_"), ~ mean(.x, na.rm = TRUE)), .groups = "drop")
slopes <- sapply(c("CART", "MD", "NB", "RF"), function(k) {
  as.numeric(sens.slope(annual[[paste0("wa_", k)]])$estimates)
})
slope_bar <- mean(slopes)
sigma_slope <- sd(slopes)
V_spread <- sigma_slope / abs(slope_bar)
V_class <- abs(slopes - slope_bar) / abs(slope_bar)

cat("\n================ ISSUE 17 ================\n")
cat("Annual Sen slopes (ha/yr):\n")
print(round(slopes, 2))
cat("Mean slope:", round(slope_bar, 2), " SD of slopes:", round(sigma_slope, 2),
    " V_trend = SD/|mean| =", round(V_spread, 3), "\n")
cat("Per-classifier |s_c - mean| / |mean|:\n")
print(round(V_class, 3))

cat("\nNet area differences A_a - A_b (monthly):\n")
for (p in combn(c("CART", "MD", "NB", "RF"), 2, simplify = FALSE)) {
  d <- dat[[paste0("wa_", p[1])]] - dat[[paste0("wa_", p[2])]]
  cat(p[1], "-", p[2], ": mean=", round(mean(d, na.rm = TRUE), 1),
      " mean_abs=", round(mean(abs(d), na.rm = TRUE), 1),
      " min=", round(min(d, na.rm = TRUE), 1), " max=", round(max(d, na.rm = TRUE), 1), "\n")
}
