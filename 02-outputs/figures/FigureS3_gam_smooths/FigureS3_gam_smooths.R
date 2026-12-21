# Supplementary Figure S3: GAM smooth functions (coverage-scaled series)
#
# Rebuilds the old Figure 7 (GAM smooths: precipitation, temperature and time
# for CART, MD, NB and RF) with the current seed-42 monthly water-area series.
# Following the coverage correction in Issue 02, the figure uses water area
# rescaled to full AOI coverage (raw water area / monthly valid-area fraction).
# GAMs use the same settings as Table 4 / Issue 22: Gaussian errors, REML,
# thin-plate regression splines, k = 10 for each smooth.
#
# Inputs: 202609_Code_Rectified/GEE_rectified/
#   GEE_climate_monthly.csv
#   RECTIFIED_monthly_coverage_seed42.csv
#   RECTIFIED_WA_{CART,MD,NB,RF}_seed42.csv
#
# Outputs (this folder):
#   FigureS3_gam_smooths.svg  (editable text; Roboto font)
#   FigureS3_gam_smooths.pdf
#   FigureS3_gam_smooths.png  (300 dpi preview)
#   figS3_data/gam_partial_effects.csv
#   figS3_data/gam_term_stats.csv
#
# Run from any working directory:
#   Rscript 02-outputs/figures/FigureS3_gam_smooths/FigureS3_gam_smooths.R

suppressPackageStartupMessages({
  library(mgcv)
  library(dplyr)
  library(ggplot2)
  library(patchwork)
  library(systemfonts)
})

# Disable showtext (enabled in .Rprofile) so svglite writes real <text> nodes.
if (requireNamespace("showtext", quietly = TRUE)) showtext::showtext_auto(FALSE)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
script_dir <- if (length(file_arg)) dirname(normalizePath(file_arg)) else getwd()
gee_dir <- normalizePath(file.path(script_dir, "..", "..", "..", "202609_Code_Rectified", "GEE_rectified"))
data_dir <- file.path(script_dir, "figS3_data")
dir.create(data_dir, showWarnings = FALSE, recursive = TRUE)

out_svg <- file.path(script_dir, "FigureS3_gam_smooths.svg")
out_pdf <- file.path(script_dir, "FigureS3_gam_smooths.pdf")
out_png <- file.path(script_dir, "FigureS3_gam_smooths.png")

FONT <- "Roboto"
classifiers <- c("CART", "MD", "NB", "RF")
term_info <- data.frame(
  term = c("precipitation_mm_mon", "Temperature", "time_months"),
  xlab = c("Monthly Precipitation (mm)", "Temperature (\u00b0C)", "Time (Months)"),
  ylab = c("s(Precipitation)", "s(Temperature)", "s(Time)"),
  stringsAsFactors = FALSE
)

# ---- Data -----------------------------------------------------------------
clim <- read.csv(file.path(gee_dir, "GEE_climate_monthly.csv"), stringsAsFactors = FALSE)
clim$year <- as.integer(clim$year)
clim$month <- as.integer(clim$month)
dat <- clim %>% arrange(year, month) %>% mutate(time_months = row_number())

cov <- read.csv(file.path(gee_dir, "RECTIFIED_monthly_coverage_seed42.csv"), stringsAsFactors = FALSE)
cov$year <- as.integer(cov$year)
cov$month <- as.integer(cov$month)
dat <- left_join(dat, cov[, c("year", "month", "valid_fraction")], by = c("year", "month"))

for (k in classifiers) {
  d <- read.csv(file.path(gee_dir, paste0("RECTIFIED_WA_", k, "_seed42.csv")), stringsAsFactors = FALSE)
  d$year <- as.integer(d$year)
  d$month <- as.integer(d$month)
  d$wa <- as.numeric(gsub(",", "", as.character(d$waterArea)))
  dat[[paste0("wa_", k)]] <- d$wa[match(paste(dat$year, dat$month), paste(d$year, d$month))]
}

# ---- Fit GAMs and partial effects ----------------------------------------
partial_list <- list()
rug_list <- list()
stat_list <- list()

for (k in classifiers) {
  dd <- dat %>% filter(!is.na(.data[[paste0("wa_", k)]]))
  dd$y_scaled <- dd[[paste0("wa_", k)]] / dd$valid_fraction
  gf <- gam(y_scaled ~ s(precipitation_mm_mon, k = 10) + s(Temperature, k = 10) + s(time_months, k = 10),
            data = dd, family = gaussian(), method = "REML")
  st <- summary(gf)$s.table

  for (i in seq_len(nrow(term_info))) {
    tm <- term_info$term[i]
    xv <- dd[[tm]]
    grid <- data.frame(x = seq(min(xv), max(xv), length.out = 200))
    names(grid) <- tm
    nd <- dd[rep(1, nrow(grid)), , drop = FALSE]
    nd[[tm]] <- grid[[tm]]
    pr <- predict(gf, newdata = nd, type = "terms", se.fit = TRUE)
    cn <- grep(tm, colnames(pr$fit), fixed = TRUE, value = TRUE)[1]
    fit <- pr$fit[, cn]
    se <- pr$se.fit[, cn]
    partial_list[[paste(k, tm, sep = "_")]] <- data.frame(
      classifier = k, term = tm, x = grid[[tm]], fit = fit,
      lower = fit - 1.96 * se, upper = fit + 1.96 * se
    )
    rug_list[[paste(k, tm, sep = "_")]] <- data.frame(classifier = k, term = tm, x = xv)
  }

  stat_list[[k]] <- data.frame(
    classifier = k,
    term = rownames(st),
    edf = st[, "edf"],
    ref_df = st[, "Ref.df"],
    F_value = st[, "F"],
    p_value = st[, "p-value"],
    dev_explained = summary(gf)$dev.expl,
    n_months = nrow(dd),
    stringsAsFactors = FALSE
  )
}

partial_df <- bind_rows(partial_list)
rug_df <- bind_rows(rug_list)
stats_df <- bind_rows(stat_list)

partial_df$classifier <- factor(partial_df$classifier, levels = classifiers)
rug_df$classifier <- factor(rug_df$classifier, levels = classifiers)

write.csv(partial_df, file.path(data_dir, "gam_partial_effects.csv"), row.names = FALSE)
write.csv(stats_df, file.path(data_dir, "gam_term_stats.csv"), row.names = FALSE)

# ---- Plot -----------------------------------------------------------------
panel_theme <- theme_bw(base_size = 13, base_family = FONT) +
  theme(
    panel.grid = element_blank(),
    panel.border = element_rect(colour = "#1a1a1a", fill = NA, linewidth = 0.5),
    panel.background = element_rect(fill = "white", colour = NA),
    plot.background = element_rect(fill = "white", colour = NA),
    axis.text = element_text(colour = "#1a1a1a", size = 11),
    axis.title = element_text(colour = "#1a1a1a", size = 15),
    axis.ticks = element_line(colour = "#1a1a1a", linewidth = 0.35),
    axis.ticks.length = unit(2.5, "pt"),
    plot.margin = margin(5, 6, 5, 6, "pt")
  )

x_breaks <- list(
  precipitation_mm_mon = seq(0, 700, by = 100),
  Temperature = c(20, 25, 30),
  time_months = seq(0, 140, by = 20)
)

make_panel <- function(k, tm) {
  pd <- partial_df %>% filter(classifier == k, term == tm)
  rd <- rug_df %>% filter(classifier == k, term == tm)
  ti <- term_info[term_info$term == tm, ]
  ggplot(pd, aes(x = x, y = fit)) +
    geom_rug(data = rd, aes(x = x), inherit.aes = FALSE, sides = "b",
             outside = FALSE, length = unit(0.025, "npc"),
             linewidth = 0.22, colour = "#1a1a1a", alpha = 0.9) +
    geom_line(aes(y = lower), linetype = "dashed", linewidth = 0.45, colour = "#1a1a1a") +
    geom_line(aes(y = upper), linetype = "dashed", linewidth = 0.45, colour = "#1a1a1a") +
    geom_line(linewidth = 0.75, colour = "#1a1a1a") +
    scale_x_continuous(breaks = x_breaks[[tm]]) +
    labs(x = ti$xlab, y = ti$ylab) +
    panel_theme
}

strip_grob <- function(label) {
  grid::grobTree(
    grid::rectGrob(gp = grid::gpar(fill = "#E6E6E6", col = NA)),
    grid::textGrob(label, rot = 90,
                   gp = grid::gpar(fontfamily = FONT, fontface = "bold",
                                   fontsize = 12, col = "#1a1a1a"))
  )
}

rows <- lapply(classifiers, function(k) {
  strip <- wrap_elements(full = strip_grob(k))
  strip + make_panel(k, term_info$term[1]) +
    make_panel(k, term_info$term[2]) +
    make_panel(k, term_info$term[3]) +
    plot_layout(widths = c(0.045, 1, 1, 1))
})
fig <- wrap_plots(rows, ncol = 1) + plot_layout(heights = c(1, 1, 1, 1))

width_in <- 11.7
height_in <- 9.25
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
