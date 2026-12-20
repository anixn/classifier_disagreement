# Supplementary Figure S2: Bland-Altman plots for all six classifier pairs
#
# Adapted from the old Step03_Hypothesis_Test.rmd (Hypothesis 4, Bland-Altman
# section) using the current seed-42 monthly water-area series. The layout and
# elements follow the original figure: six panels, red mean-bias line, dashed
# zero-difference line, shared axis limits, 8 x 6 inches.
#
# Inputs (figS2_data/, from FigureS2_bland_altman_prepare.py):
#   bland_altman_points.csv, bland_altman_stats.csv
#
# Outputs (this folder):
#   FigureS2_bland_altman.svg  (editable text; Roboto font)
#   FigureS2_bland_altman.pdf
#   FigureS2_bland_altman.png  (300 dpi preview)

suppressPackageStartupMessages({
  library(ggplot2)
  library(dplyr)
  library(readr)
  library(patchwork)
  library(systemfonts)
})

# Disable showtext (enabled in .Rprofile) so svglite writes real <text> nodes.
if (requireNamespace("showtext", quietly = TRUE)) showtext::showtext_auto(FALSE)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
script_dir <- if (length(file_arg)) dirname(normalizePath(file_arg)) else getwd()
data_dir <- file.path(script_dir, "figS2_data")

out_svg <- file.path(script_dir, "FigureS2_bland_altman.svg")
out_pdf <- file.path(script_dir, "FigureS2_bland_altman.pdf")
out_png <- file.path(script_dir, "FigureS2_bland_altman.png")

FONT <- "Roboto"

points_df <- read_csv(file.path(data_dir, "bland_altman_points.csv"), show_col_types = FALSE)
stats_df <- read_csv(file.path(data_dir, "bland_altman_stats.csv"), show_col_types = FALSE)

pair_levels <- stats_df$pair_label
points_df <- points_df %>% mutate(pair_label = factor(pair_label, levels = pair_levels))
stats_df <- stats_df %>% mutate(pair_label = factor(pair_label, levels = pair_levels))

# Shared axis limits (as in the original figure, updated to the seed-42 series)
max_abs <- ceiling(max(abs(points_df$diff_ha)))
y_limits <- c(-max_abs, max_abs)
x_max <- ceiling(max(points_df$mean_ha) / 500) * 500
x_limits <- c(0, x_max)

create_ba_plot <- function(pair_name) {
  st <- stats_df %>% filter(pair_label == pair_name)
  pts <- points_df %>% filter(pair_label == pair_name)
  ggplot(pts, aes(x = mean_ha, y = diff_ha)) +
    geom_point(alpha = 0.6) +
    geom_hline(yintercept = st$mean_bias_ha, colour = "red") +
    geom_hline(yintercept = 0, linetype = "dashed") +
    labs(title = pair_name, x = "Mean (ha)", y = "Difference (ha)") +
    scale_x_continuous(limits = x_limits) +
    scale_y_continuous(limits = y_limits) +
    theme_minimal(base_size = 10, base_family = FONT)
}

panels <- lapply(as.character(pair_levels), create_ba_plot)

fig <- (panels[[1]] + panels[[2]] + panels[[3]]) /
  (panels[[4]] + panels[[5]] + panels[[6]]) +
  plot_annotation(
    title = "Bland-Altman Plots: Pairwise Comparison of Water Area Classifiers",
    theme = theme(plot.title = element_text(hjust = 0.5, face = "bold", family = FONT))
  )

width_in <- 8
height_in <- 6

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
