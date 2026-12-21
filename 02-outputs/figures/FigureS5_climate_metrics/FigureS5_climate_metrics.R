# Supplementary Figure S5: classifier-induced uncertainty in hydrological metrics
#
# Rebuilds the old Figure 9 dashboard (4 panels) from the current seed-42
# monthly water-area and climate series:
#   (a) temporal inter-classifier SD, sigma_DeltaA(t)
#   (b) trend vulnerability V_trend = sigma_s / |s_bar| (Eq. 6, single ratio)
#   (c) classifier-specific linear climate coefficients beta_temp, beta_precip
#   (d) robustness ratio rho_clim = |beta_bar| / (Delta beta / 2) (Eq. 9)
# Panel (c) uses multiple linear regression of monthly water area on
# precipitation and temperature together, matching Supplementary Table S2.
# Old code reference: 202610_OldData.zip -> 01-analysis/Step05_Dig.Rmd
# ("C. Trend Vulnerability & Climate Sensitivity Dashboard").
#
# Inputs: 202609_Code_Rectified/GEE_rectified/
#   GEE_climate_monthly.csv
#   RECTIFIED_WA_{CART,MD,NB,RF}_seed42.csv
#
# Outputs (this folder):
#   FigureS5_climate_metrics.svg  (editable text; Roboto font)
#   FigureS5_climate_metrics.pdf
#   FigureS5_climate_metrics.png  (300 dpi preview)
#   figS5_data/sigma_monthly.csv
#   figS5_data/trend_vulnerability.csv
#   figS5_data/climate_coefficients.csv
#   figS5_data/rho_climate.csv
#
# Run from any working directory:
#   Rscript 02-outputs/figures/FigureS5_climate_metrics/FigureS5_climate_metrics.R

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(tidyr)
  library(ggplot2)
  library(patchwork)
  library(trend)
  library(systemfonts)
})

if (requireNamespace("showtext", quietly = TRUE)) showtext::showtext_auto(FALSE)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
script_dir <- if (length(file_arg)) dirname(normalizePath(file_arg)) else getwd()
gee_dir <- normalizePath(file.path(script_dir, "..", "..", "..", "202609_Code_Rectified", "GEE_rectified"))
data_dir <- file.path(script_dir, "figS5_data")
dir.create(data_dir, showWarnings = FALSE, recursive = TRUE)

out_svg <- file.path(script_dir, "FigureS5_climate_metrics.svg")
out_pdf <- file.path(script_dir, "FigureS5_climate_metrics.pdf")
out_png <- file.path(script_dir, "FigureS5_climate_metrics.png")

FONT <- "Roboto"
classifiers <- c("CART", "MD", "NB", "RF")
classifier_palette <- c(CART = "#66C2A5", MD = "#FC8D62", NB = "#8DA0CB", RF = "#E78AC3")

# ---- Data -----------------------------------------------------------------
clim <- read_csv(file.path(gee_dir, "GEE_climate_monthly.csv"), show_col_types = FALSE) %>%
  mutate(year = as.integer(year), month = as.integer(month))

dat <- clim %>% arrange(year, month)
for (k in classifiers) {
  d <- read_csv(file.path(gee_dir, paste0("RECTIFIED_WA_", k, "_seed42.csv")), show_col_types = FALSE) %>%
    mutate(year = as.integer(year), month = as.integer(month),
           wa = as.numeric(gsub(",", "", as.character(waterArea)))) %>%
    select(year, month, wa)
  names(d)[3] <- paste0("wa_", k)
  dat <- left_join(dat, d, by = c("year", "month"))
}

dat <- dat %>%
  arrange(year, month) %>%
  filter(complete.cases(across(c(precipitation_mm_mon, Temperature, wa_CART, wa_MD, wa_NB, wa_RF)))) %>%
  mutate(date = as.Date(sprintf("%04d-%02d-01", year, month)))

# ---- (a) Monthly inter-classifier SD --------------------------------------
sigma_df <- dat %>%
  rowwise() %>%
  mutate(sigma_delta_A = sd(c(wa_CART, wa_MD, wa_NB, wa_RF)),
         mean_area = mean(c(wa_CART, wa_MD, wa_NB, wa_RF))) %>%
  ungroup() %>%
  select(date, year, month, seasons, sigma_delta_A, mean_area)
write_csv(sigma_df, file.path(data_dir, "sigma_monthly.csv"))

# ---- (b) Trend vulnerability from annual Sen slopes -----------------------
annual <- dat %>%
  group_by(year) %>%
  summarise(across(all_of(paste0("wa_", classifiers)), ~ mean(.x, na.rm = TRUE)), .groups = "drop")
slopes <- sapply(paste0("wa_", classifiers), function(col) {
  as.numeric(sens.slope(annual[[col]])$estimates)
})
names(slopes) <- classifiers
slope_bar <- mean(slopes)
sigma_s <- sd(slopes)
V_trend <- sigma_s / abs(slope_bar)
trend_df <- data.frame(
  classifier = classifiers,
  annual_sen_slope = as.numeric(slopes),
  mean_slope = slope_bar,
  sd_slope = sigma_s,
  V_classifier = abs(as.numeric(slopes) - slope_bar) / abs(slope_bar),
  V_trend = V_trend,
  stringsAsFactors = FALSE
)
write_csv(trend_df, file.path(data_dir, "trend_vulnerability.csv"))

# ---- (c) Linear climate coefficients (joint regression) -------------------
coef_rows <- lapply(classifiers, function(k) {
  fit <- lm(dat[[paste0("wa_", k)]] ~ dat$precipitation_mm_mon + dat$Temperature)
  sm <- summary(fit)$coefficients
  data.frame(
    classifier = k,
    beta_precip = sm["dat$precipitation_mm_mon", "Estimate"],
    p_precip = sm["dat$precipitation_mm_mon", "Pr(>|t|)"],
    beta_temp = sm["dat$Temperature", "Estimate"],
    p_temp = sm["dat$Temperature", "Pr(>|t|)"],
    stringsAsFactors = FALSE
  )
})
coef_df <- bind_rows(coef_rows) %>% mutate(classifier = factor(classifier, levels = classifiers))
write_csv(coef_df, file.path(data_dir, "climate_coefficients.csv"))

# ---- (d) Robustness ratio rho_clim ----------------------------------------
rho_df <- bind_rows(lapply(c("Precipitation", "Temperature"), function(driver) {
  vals <- if (driver == "Precipitation") coef_df$beta_precip else coef_df$beta_temp
  beta_bar <- mean(vals)
  beta_min <- min(vals)
  beta_max <- max(vals)
  delta_beta <- beta_max - beta_min
  rho <- abs(beta_bar) / (delta_beta / 2)
  data.frame(
    driver = driver, beta_bar = beta_bar, beta_min = beta_min, beta_max = beta_max,
    delta_beta = delta_beta, rho = rho,
    status = ifelse(rho > 1, "Robust (\u03c1 > 1)", "Unstable (\u03c1 < 1)"),
    stringsAsFactors = FALSE
  )
}))
rho_df$driver <- factor(rho_df$driver, levels = c("Precipitation", "Temperature"))
write_csv(rho_df, file.path(data_dir, "rho_climate.csv"))

# ---- Plot theme -----------------------------------------------------------
panel_theme <- theme_bw(base_size = 15, base_family = FONT) +
  theme(
    text = element_text(family = FONT, colour = "#1a1a1a"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(colour = "#ECEEF1", linewidth = 0.35),
    panel.border = element_rect(colour = "#1a1a1a", fill = NA, linewidth = 0.55),
    panel.background = element_rect(fill = "white", colour = NA),
    plot.background = element_rect(fill = "white", colour = NA),
    axis.text = element_text(colour = "#1a1a1a", size = 12),
    axis.title = element_text(colour = "#1a1a1a", size = 14),
    axis.ticks = element_line(colour = "#1a1a1a", linewidth = 0.35),
    axis.ticks.length = unit(2.2, "pt"),
    plot.title = element_text(size = 16, face = "bold", hjust = 0, margin = margin(b = 2)),
    plot.subtitle = element_text(size = 13, colour = "#3f3f46", hjust = 0, margin = margin(b = 8)),
    plot.margin = margin(8, 10, 8, 8, "pt"),
    strip.background = element_rect(fill = "#EEF1F4", colour = NA),
    strip.text = element_text(face = "bold", size = 13, colour = "#1a1a1a"),
    legend.position = "bottom",
    legend.title = element_text(size = 12, face = "bold"),
    legend.text = element_text(size = 11.5)
  )

# ---- Panel (a) ------------------------------------------------------------
mean_sigma <- mean(sigma_df$sigma_delta_A)
p_a <- ggplot(sigma_df, aes(x = date, y = sigma_delta_A)) +
  geom_ribbon(aes(ymin = 0, ymax = sigma_delta_A), fill = "#BDBDBD", alpha = 0.45) +
  geom_line(colour = "#4D4D4D", linewidth = 0.75) +
  geom_hline(yintercept = mean_sigma, linetype = "dotted", colour = "#4D4D4D", linewidth = 0.55) +
  scale_x_date(date_breaks = "2 years", date_labels = "%Y", expand = expansion(mult = 0.02)) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.05))) +
  labs(
    title = "a.) Temporal Classifier Disagreement",
    subtitle = "Inter-classifier SD of estimated monthly water area",
    x = NULL, y = "\u03c3\u0394A(t) (ha)"
  ) +
  panel_theme

# ---- Panel (b) ------------------------------------------------------------
trend_df$classifier <- factor(trend_df$classifier, levels = classifiers)
p_b <- ggplot(trend_df, aes(x = classifier, y = V_classifier)) +
  geom_col(width = 0.58, fill = "#BDBDBD", colour = "#1a1a1a", linewidth = 0.25) +
  geom_hline(yintercept = 1, linetype = "dashed", colour = "#D62728", linewidth = 0.7) +
  geom_hline(yintercept = V_trend, linetype = "dotted", colour = "#4D4D4D", linewidth = 0.55) +
  geom_text(aes(label = sprintf("%.2f", V_classifier)), vjust = -0.45, size = 4.2, family = FONT) +
  annotate("text", x = 4.42, y = 1.05, label = "unity threshold", hjust = 1,
           size = 3.5, colour = "#D62728", family = FONT) +
  annotate("text", x = 4.42, y = V_trend + 0.055, label = sprintf("overall %.3f", V_trend),
           hjust = 1, size = 3.5, colour = "#4D4D4D", family = FONT) +
  coord_cartesian(ylim = c(0, 1.2)) +
  labs(
    title = "b.) Trend Vulnerability",
    subtitle = "Relative deviation of annual Sen slopes from their mean",
    x = NULL, y = expression(V[trend])
  ) +
  panel_theme +
  theme(axis.text.x = element_text(size = 12))

# ---- Panel (c) ------------------------------------------------------------
c_long <- coef_df %>%
  select(classifier, beta_precip, beta_temp) %>%
  pivot_longer(cols = c(beta_precip, beta_temp), names_to = "driver", values_to = "beta") %>%
  mutate(driver = recode(driver, beta_precip = "Precipitation", beta_temp = "Temperature"))

p_c <- ggplot(c_long, aes(x = classifier, y = beta, fill = classifier)) +
  geom_col(width = 0.66, colour = "#1a1a1a", linewidth = 0.25, show.legend = FALSE) +
  geom_hline(yintercept = 0, colour = "#4B5563", linewidth = 0.35) +
  facet_wrap(~ driver, scales = "free_y") +
  scale_fill_manual(values = classifier_palette) +
  scale_y_continuous(expand = expansion(mult = c(0.12, 0.08))) +
  labs(
    title = "c.) Climate\u2013Water Area Association",
    subtitle = "Classifier-specific joint regression coefficients",
    x = NULL, y = "\u03b2 (ha per unit climate)"
  ) +
  panel_theme

# ---- Panel (d) ------------------------------------------------------------
p_d <- ggplot(rho_df, aes(x = driver, y = rho)) +
  geom_col(width = 0.55, fill = "#BDBDBD", colour = "#1a1a1a", linewidth = 0.25) +
  geom_hline(yintercept = 1, linetype = "dashed", colour = "#D62728", linewidth = 0.7) +
  geom_text(aes(label = sprintf("%.2f", rho)), vjust = -0.45, size = 4.2, family = FONT) +
  coord_cartesian(ylim = c(0, max(rho_df$rho) * 1.22)) +
  labs(
    title = "d.) Robustness to Classifier Choice",
    subtitle = "Consensus-to-spread ratio of regression coefficients",
    x = "Climate driver", y = expression(rho[clim])
  ) +
  panel_theme

# ---- Combine --------------------------------------------------------------
fig <- (p_a + p_b) / (p_c + p_d) +
  plot_layout(heights = c(1, 1.05)) &
  theme(legend.position = "bottom")

width_in <- 11.7
height_in <- 9.5
fs <- systemfonts::match_fonts(FONT)
message("Roboto font: ", fs$path)

svglite::svglite(out_svg, width = width_in, height = height_in, bg = "white",
                 fix_text_size = FALSE)
suppressWarnings(print(fig))
dev.off()

cairo_pdf(out_pdf, width = width_in, height = height_in, family = FONT, bg = "white")
suppressWarnings(print(fig))
dev.off()

ragg::agg_png(out_png, width = width_in, height = height_in, units = "in", res = 300,
              background = "white")
suppressWarnings(print(fig))
dev.off()

message("Saved: ", out_svg)
message("Saved: ", out_pdf)
message("Saved: ", out_png)
message("sigma mean/median/max: ", round(mean_sigma, 1), " / ",
        round(median(sigma_df$sigma_delta_A), 1), " / ",
        round(max(sigma_df$sigma_delta_A), 1), " ha")
message("V_trend: ", round(V_trend, 3))
print(coef_df)
print(rho_df)
