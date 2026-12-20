# Issue 21: seasonal Mann-Kendall, serial dependence, Sen slopes and classifier differences
# Source: 202609_Code_Rectified/GEE_rectified/
library(readr)
library(dplyr)
library(trend)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
script_dir <- if (length(file_arg)) dirname(normalizePath(file_arg)) else getwd()
gee_dir <- normalizePath(file.path(script_dir, "..", "..", "202609_Code_Rectified", "GEE_rectified"))

clim <- read_csv(file.path(gee_dir, "GEE_climate_monthly.csv"), show_col_types = FALSE) %>%
  mutate(year = as.integer(year), month = as.integer(month)) %>%
  select(year, month, seasons)

dat <- clim
for (k in c("CART", "MD", "NB", "RF")) {
  d <- read_csv(file.path(gee_dir, paste0("RECTIFIED_WA_", k, "_seed42.csv")), show_col_types = FALSE) %>%
    mutate(year = as.integer(year), month = as.integer(month),
           wa = as.numeric(gsub(",", "", as.character(waterArea)))) %>%
    select(year, month, wa)
  names(d)[3] <- paste0("wa_", k)
  dat <- left_join(dat, d, by = c("year", "month"))
}
dat <- dat %>% arrange(year, month) %>% mutate(time = (year - 2013) + (month - 0.5) / 12)

mk_stat <- function(x) {
  x <- x[!is.na(x)]
  n <- length(x)
  if (n < 3) return(c(n = n, S = NA, varS = NA, z = NA, p = NA, tau = NA))
  S <- 0
  for (i in 1:(n - 1)) for (j in (i + 1):n) S <- S + sign(x[j] - x[i])
  tab <- table(x)
  tie_term <- sum(tab * (tab - 1) * (2 * tab + 5))
  varS <- (n * (n - 1) * (2 * n + 5) - tie_term) / 18
  if (varS <= 0) return(c(n = n, S = S, varS = varS, z = 0, p = 1, tau = 0))
  z <- if (S > 0) (S - 1) / sqrt(varS) else if (S < 0) (S + 1) / sqrt(varS) else 0
  p <- 2 * pnorm(-abs(z))
  tau <- S / (n * (n - 1) / 2)
  c(n = n, S = S, varS = varS, z = z, p = p, tau = tau)
}

seasonal_mk <- function(df, value_col) {
  d <- df[!is.na(df[[value_col]]), ]
  months <- sort(unique(d$month))
  S_tot <- 0; var_tot <- 0; denom_tau <- 0
  for (m in months) {
    x <- d[[value_col]][d$month == m]
    n <- length(x)
    if (n < 2) next
    S <- 0
    for (i in 1:(n - 1)) for (j in (i + 1):n) S <- S + sign(x[j] - x[i])
    tab <- table(x)
    tie_term <- sum(tab * (tab - 1) * (2 * tab + 5))
    v <- (n * (n - 1) * (2 * n + 5) - tie_term) / 18
    S_tot <- S_tot + S; var_tot <- var_tot + v; denom_tau <- denom_tau + n * (n - 1) / 2
  }
  z <- if (S_tot > 0) (S_tot - 1) / sqrt(var_tot) else if (S_tot < 0) (S_tot + 1) / sqrt(var_tot) else 0
  list(S = S_tot, z = z, p = 2 * pnorm(-abs(z)), tau = S_tot / denom_tau)
}

seasonal_sen <- function(df, value_col) {
  d <- df[!is.na(df[[value_col]]), ]
  slopes <- c()
  for (m in sort(unique(d$month))) {
    sub <- d[d$month == m, ]
    if (nrow(sub) < 2) next
    for (i in 1:(nrow(sub) - 1)) for (j in (i + 1):nrow(sub)) {
      if (sub$year[j] != sub$year[i]) slopes <- c(slopes, (sub[[value_col]][j] - sub[[value_col]][i]) / (sub$year[j] - sub$year[i]))
    }
  }
  if (!length(slopes)) return(NA_real_)
  median(slopes)
}

year_block_boot_seasonal_sen <- function(df, value_col, B = 1000, block_years = 3, seed = 42) {
  set.seed(seed)
  d <- df[!is.na(df[[value_col]]), ]
  yrs <- sort(unique(d$year))
  n_y <- length(yrs)
  n_blocks <- ceiling(n_y / block_years)
  starts <- 1:(n_y - block_years + 1)
  out <- numeric(B)
  for (b in 1:B) {
    idx <- unlist(lapply(sample(starts, n_blocks, replace = TRUE),
                         function(s) s:(s + block_years - 1)))
    idx <- idx[1:n_y]
    pick <- yrs[idx]
    db <- do.call(rbind, lapply(seq_along(pick), function(j) {
      sub <- d[d$year == pick[j], c("month", value_col)]
      sub$year <- j
      sub
    }))
    out[b] <- seasonal_sen(db, value_col)
  }
  quantile(out, c(0.025, 0.975), na.rm = TRUE)
}

cat("\n================ ISSUE 21 ================\n")
for (k in c("CART", "MD", "NB", "RF")) {
  col <- paste0("wa_", k)
  ann <- dat %>% filter(!is.na(.data[[col]])) %>% group_by(year) %>% summarise(y = mean(.data[[col]]), .groups = "drop")
  mk_ann <- mk_stat(ann$y)
  sens_ann <- sens.slope(ann$y, conf.level = 0.95)
  slope_ann <- as.numeric(sens_ann$estimates)
  smk <- seasonal_mk(dat, col)
  sslope <- seasonal_sen(dat, col)
  cat("\n--", k, "--\n")
  cat("Annual MK: n=", mk_ann["n"], " S=", mk_ann["S"], " z=", round(mk_ann["z"], 3),
      " p=", signif(mk_ann["p"], 4), " tau=", round(mk_ann["tau"], 3), "\n")
  cat("Annual Sen slope (ha/yr):", round(slope_ann, 3),
      " 95% CI:", paste(round(sens_ann$conf.int, 3), collapse = " to "), "\n")
  cat("Seasonal MK (monthly): S=", smk$S, " z=", round(smk$z, 3), " p=", signif(smk$p, 4),
      " tau=", round(smk$tau, 3), "\n")
  cat("Seasonal Sen slope (ha/yr, point estimate):", round(sslope, 3), "\n")
  d <- dat %>% filter(!is.na(.data[[col]]))
  d$anom <- d[[col]] - ave(d[[col]], d$month, FUN = function(x) mean(x, na.rm = TRUE))
  ac <- acf(d$anom, lag.max = 12, plot = FALSE)$acf[-1]
  lb <- Box.test(d$anom, lag = 12, type = "Ljung-Box")
  r1 <- ac[1]
  pw <- d$anom[-1] - r1 * d$anom[-length(d$anom)]
  mk_pw <- mk_stat(pw)
  cat("Seasonal-anomaly lag-1 ACF:", round(r1, 3),
      " Ljung-Box(12) p=", signif(lb$p.value, 4),
      " prewhitened MK p=", signif(mk_pw["p"], 4), "\n")
}

cat("\nPairwise differences between classifiers (annual difference series):\n")
pairs <- combn(c("CART", "MD", "NB", "RF"), 2, simplify = FALSE)
for (p in pairs) {
  a <- paste0("wa_", p[1]); b <- paste0("wa_", p[2])
  ad <- dat %>% filter(!is.na(.data[[a]]), !is.na(.data[[b]])) %>%
    group_by(year) %>% summarise(diff = mean(.data[[a]]) - mean(.data[[b]]), .groups = "drop")
  diff_sens <- sens.slope(ad$diff, conf.level = 0.95)
  diff_slope <- as.numeric(diff_sens$estimates)
  diff_mk <- mk.test(ad$diff)
  # monthly difference for seasonal MK
  dat$diff <- dat[[a]] - dat[[b]]
  sm <- seasonal_mk(dat, "diff")
  cat(p[1], "-", p[2], ": annual difference Sen slope=", round(diff_slope, 2),
      " ha/yr; 95% CI=", paste(round(diff_sens$conf.int, 2), collapse = " to "),
      "; MK p=", signif(diff_mk$p.value, 4),
      "; monthly seasonal MK p=", signif(sm$p, 4), "\n")
}
