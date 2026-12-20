# Issue 25: Bland-Altman numerical bias and limits of agreement for all classifier pairs
# Source: 202609_Code_Rectified/GEE_rectified/
library(readr)
library(dplyr)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
script_dir <- if (length(file_arg)) dirname(normalizePath(file_arg)) else getwd()
gee_dir <- normalizePath(file.path(script_dir, "..", "..", "202609_Code_Rectified", "GEE_rectified"))

dat <- read_csv(file.path(gee_dir, "GEE_climate_monthly.csv"), show_col_types = FALSE) %>%
  mutate(year = as.integer(year), month = as.integer(month)) %>% select(year, month)
for (k in c("CART", "MD", "NB", "RF")) {
  d <- read_csv(file.path(gee_dir, paste0("RECTIFIED_WA_", k, "_seed42.csv")), show_col_types = FALSE) %>%
    mutate(year = as.integer(year), month = as.integer(month),
           wa = as.numeric(gsub(",", "", as.character(waterArea)))) %>%
    select(year, month, wa)
  names(d)[3] <- paste0("wa_", k)
  dat <- left_join(dat, d, by = c("year", "month"))
}

cat("\n================ ISSUE 25: BLAND-ALTMAN ================\n")
pairs <- combn(c("CART", "MD", "NB", "RF"), 2, simplify = FALSE)
res <- list()
for (p in pairs) {
  a <- p[1]; b <- p[2]
  x <- dat[[paste0("wa_", a)]]; y <- dat[[paste0("wa_", b)]]
  ok <- !is.na(x) & !is.na(y)
  x <- x[ok]; y <- y[ok]
  diff <- x - y; mean_xy <- (x + y) / 2
  n <- length(diff)
  bias <- mean(diff); sd_diff <- sd(diff)
  loa_low <- bias - 1.96 * sd_diff; loa_high <- bias + 1.96 * sd_diff
  ci_bias <- bias + c(-1, 1) * qt(0.975, df = n - 1) * sd_diff / sqrt(n)
  pct_bias <- 100 * bias / mean(mean_xy)
  ct <- cor.test(diff, mean_xy)
  lmfit <- lm(diff ~ mean_xy)
  sm <- summary(lmfit)$coefficients
  res[[length(res) + 1]] <- data.frame(
    pair = paste0(a, "-", b), n = n,
    mean_bias_ha = bias, ci_bias_low = ci_bias[1], ci_bias_high = ci_bias[2],
    sd_diff = sd_diff, loa_low = loa_low, loa_high = loa_high,
    pct_bias = pct_bias, cor_diff_mean = as.numeric(ct$estimate), cor_p = ct$p.value,
    slope_diff_vs_mean = sm[2, 1], slope_p = sm[2, 4]
  )
}
out <- bind_rows(res)
print(as.data.frame(out), digits = 3)
