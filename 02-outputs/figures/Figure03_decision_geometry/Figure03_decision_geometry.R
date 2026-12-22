# Figure 3: Decision-boundary geometry in the NDWI–MNDWI feature space
#
# Combined version: faded magma water-score gradient (as in the gradient draft)
# plus the observed-pixel density contours and blue classified-water points
# from the white-background draft. No 2-D GAM smoothing: boundaries are the
# actual seed-42 classifiers evaluated on the diagnostic index-plane slice with
# B2–B7 fixed at the reflectance spectrum in fig3_data/slice_parameters.csv.
#
# Background colour: faded water score on the slice (0–1; 0.5 = decision
# boundary; yellow = water, dark = non-water). CART/NB/RF use predicted
# probability of water; MD uses the cosine-similarity margin rescaled to 0–1.
# Grey/white contours: density of all valid cloud-free August 2020 pixels.
# Blue points: random sample of pixels classified as water by each classifier.
# Bright red line: classifier decision boundary. Black dashed: Otsu MNDWI threshold.
#
# Inputs (02-outputs/figures/fig3_data/):
#   score_grids.csv, observed_density_contours.csv, decision_boundaries.csv,
#   water_points_sample.csv, slice_parameters.csv
#
# Outputs (same folder as this script):
#   Figure03_decision_geometry.svg  (editable text; Roboto font)
#   Figure03_decision_geometry.pdf
#   Figure03_decision_geometry.png  (300 dpi preview)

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
data_dir <- file.path(script_dir, "fig3_data")

out_svg <- file.path(script_dir, "Figure03_decision_geometry.svg")
out_pdf <- file.path(script_dir, "Figure03_decision_geometry.pdf")
out_png <- file.path(script_dir, "Figure03_decision_geometry.png")

FONT <- "Roboto"
XLIM <- c(-0.68, 0.16)
YLIM <- c(-0.48, 0.38)
CLASSIFIERS <- c("CART", "MD", "NB", "RF")
OTSU_THRESHOLD <- -0.0918

scores <- read_csv(file.path(data_dir, "score_grids.csv"), show_col_types = FALSE)
density <- read_csv(file.path(data_dir, "observed_density_contours.csv"), show_col_types = FALSE)
boundary <- read_csv(file.path(data_dir, "decision_boundaries.csv"), show_col_types = FALSE)
points <- read_csv(file.path(data_dir, "water_points_sample.csv"), show_col_types = FALSE)
slice_par <- read_csv(file.path(data_dir, "slice_parameters.csv"), show_col_types = FALSE)

scores <- scores %>% mutate(classifier = factor(classifier, levels = CLASSIFIERS))
density <- density %>%
  mutate(segment_id = interaction(level, segment, drop = TRUE))
boundary <- boundary %>%
  mutate(classifier = factor(classifier, levels = CLASSIFIERS),
         segment_id = interaction(classifier, segment, drop = TRUE))
points <- points %>% mutate(classifier = factor(classifier, levels = CLASSIFIERS))

# Faded magma palette (25% white mix)
magma_cols <- c("#404043", "#544970", "#774990", "#9A5592", "#BC6188",
                "#DB7374", "#F28E5C", "#FCB444", "#F9DC6E", "#FDFECF")

p_main <- ggplot() +
  # faded water-score background
  geom_raster(data = scores,
              aes(x = ndwi, y = mndwi, fill = score),
              interpolate = FALSE) +
  scale_fill_gradientn(
    colours = magma_cols,
    limits = c(0, 1),
    breaks = seq(0, 1, by = 0.25),
    name = "Water score  (0.5 = decision boundary)",
    guide = guide_colorbar(
      title.position = "top",
      title.hjust = 0.5,
      barwidth = unit(8.5, "cm"),
      barheight = unit(0.32, "cm"),
      ticks.colour = "white",
      ticks.linewidth = 0.4,
      frame.colour = "grey30"
    )
  ) +
  # observed pixel-density contours: white halo + grey core so they remain
  # visible on both dark and light parts of the background
  geom_path(data = density,
            aes(x = ndwi, y = mndwi, group = segment_id),
            colour = "white", linewidth = 0.65, alpha = 0.72, lineend = "round") +
  geom_path(data = density,
            aes(x = ndwi, y = mndwi, group = segment_id),
            colour = "grey30", linewidth = 0.27, alpha = 0.9, lineend = "round") +
  # Otsu MNDWI threshold (black dashed)
  geom_hline(yintercept = OTSU_THRESHOLD, colour = "black",
             linetype = "dashed", linewidth = 0.55) +
  # blue water-classified pixels
  geom_point(data = points,
             aes(x = ndwi, y = mndwi),
             shape = 21, fill = "#0072B2", colour = "white",
             stroke = 0.14, size = 0.72, alpha = 0.8) +
  # bright red decision boundary
  geom_path(data = boundary,
            aes(x = ndwi, y = mndwi, group = segment_id),
            colour = "#FF1F1F", linewidth = 0.85, lineend = "round") +
  facet_wrap(~ classifier, nrow = 2) +
  coord_fixed(xlim = XLIM, ylim = YLIM, expand = FALSE) +
  scale_x_continuous(breaks = seq(-0.6, 0.1, by = 0.1),
                     labels = function(x) sprintf("%.1f", x)) +
  scale_y_continuous(breaks = seq(-0.4, 0.3, by = 0.1),
                     labels = function(x) sprintf("%.1f", x)) +
  labs(x = "NDWI", y = "MNDWI") +
  theme_bw(base_family = FONT, base_size = 9) +
  theme(
    panel.grid = element_blank(),
    panel.border = element_rect(colour = "grey20", linewidth = 0.45),
    strip.background = element_rect(fill = "grey96", colour = "grey20", linewidth = 0.45),
    strip.text = element_text(family = FONT, face = "bold", size = 9.5, margin = margin(2, 2, 2, 2)),
    axis.title = element_text(family = FONT, size = 9.5),
    axis.text = element_text(family = FONT, size = 8.2, colour = "grey15"),
    legend.position = "bottom",
    legend.title = element_text(family = FONT, size = 8.5),
    legend.text = element_text(family = FONT, size = 8),
    legend.margin = margin(t = 2, b = 0, l = 0, r = 0),
    plot.margin = margin(4, 6, 2, 4)
  )

# Manual symbol legend (four entries, two rows; editable Roboto text)
p_leg <- ggplot() +
  theme_void(base_family = FONT) +
  coord_cartesian(xlim = c(0, 100), ylim = c(0.2, 2.0), expand = FALSE, clip = "off") +
  annotate("segment", x = 1.2, xend = 5.8, y = 1.45, yend = 1.45,
           colour = "grey55", linewidth = 0.45) +
  annotate("text", x = 7.0, y = 1.45, label = "Density of all valid pixels",
           hjust = 0, vjust = 0.5, family = FONT, size = 2.55) +
  annotate("point", x = 1.2, y = 0.55, shape = 21, fill = "#0072B2", colour = "white",
           stroke = 0.3, size = 1.8) +
  annotate("text", x = 2.9, y = 0.55, label = "Water-classified pixels (sample)",
           hjust = 0, vjust = 0.5, family = FONT, size = 2.55) +
  annotate("segment", x = 51, xend = 55.6, y = 1.45, yend = 1.45,
           colour = "#FF1F1F", linewidth = 0.85) +
  annotate("text", x = 56.8, y = 1.45, label = "Classifier decision boundary",
           hjust = 0, vjust = 0.5, family = FONT, size = 2.55) +
  annotate("segment", x = 51, xend = 55.6, y = 0.55, yend = 0.55,
           colour = "black", linetype = "dashed", linewidth = 0.55) +
  annotate("text", x = 56.8, y = 0.55, label = "Otsu MNDWI threshold (\u22120.092)",
           hjust = 0, vjust = 0.5, family = FONT, size = 2.55) +
  theme(plot.margin = margin(0, 4, 2, 4))

fig <- p_main / p_leg + plot_layout(heights = c(1, 0.085))

width_in <- 7.0
height_in <- 8.0

fs <- systemfonts::match_fonts(FONT)
message("Roboto font: ", fs$path)

svglite::svglite(out_svg, width = width_in, height = height_in, bg = "white",
                 fix_text_size = FALSE)
print(fig)
dev.off()

cairo_pdf(out_pdf, width = width_in, height = height_in, family = FONT, bg = "white")
print(fig)
dev.off()

ragg::agg_png(out_png, width = width_in, height = height_in, units = "in", res = 300,
              background = "white")
print(fig)
dev.off()

message("Saved: ", out_svg)
message("Saved: ", out_pdf)
message("Saved: ", out_png)
