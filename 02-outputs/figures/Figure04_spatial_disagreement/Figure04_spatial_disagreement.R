# Figure 4: Spatial decomposition of classifier disagreement and consensus
#
# Adapted from the old Step05_Dig.Rmd Section A, using the current seed-42
# classifiers on the cloud-masked August 2020 Landsat-8 composite (same input
# composite as Figure 3).
#
# Panels:
#   (a) Landsat-8 false colour composite (R = SWIR1, G = NIR, B = Red)
#   (b) Random Forest water map
#   (c) Classifier disagreement index D(x)
#   (d) Classifier consensus score P(x)
#   (e,f) Enlarged disagreement maps for two high-disagreement regions
#
# Inputs (02-outputs/figures/fig4_data/, from
# Figure04_spatial_disagreement_prepare.py):
#   map_a_false_colour.png, map_b_rf_water.png,
#   map_c_disagreement_D.png, map_d_consensus_P.png,
#   zoom_c_region1_D.png, zoom_c_region2_D.png,
#   Ward_Ahm.shp, fig4_summary.json
#
# Outputs (same folder as this script):
#   Figure04_spatial_disagreement.svg  (editable text; Roboto font)
#   Figure04_spatial_disagreement.pdf
#   Figure04_spatial_disagreement.png  (300 dpi preview)

suppressPackageStartupMessages({
  library(ggplot2)
  library(dplyr)
  library(patchwork)
  library(grid)
  library(png)
  library(sf)
  library(jsonlite)
  library(systemfonts)
})

if (requireNamespace("showtext", quietly = TRUE)) showtext::showtext_auto(FALSE)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
script_dir <- if (length(file_arg)) dirname(normalizePath(file_arg)) else getwd()
data_dir <- file.path(script_dir, "fig4_data")

out_svg <- file.path(script_dir, "Figure04_spatial_disagreement.svg")
out_pdf <- file.path(script_dir, "Figure04_spatial_disagreement.pdf")
out_png <- file.path(script_dir, "Figure04_spatial_disagreement.png")

FONT <- "Roboto"
summary <- fromJSON(file.path(data_dir, "fig4_summary.json"))
ext <- summary$raster_extent
XLIM <- c(ext$lon_min, ext$lon_max)
YLIM <- c(ext$lat_min, ext$lat_max)
LAT_RAD <- mean(YLIM) * pi / 180
MAP_RATIO <- 1 / cos(LAT_RAD)
COL_RF_NONWATER <- "#E6E6E6"
COL_RF_WATER <- "#2B8CBE"
COL_P_DRY <- "#D9D9D9"
COL_P_AMBIG <- "#D73027"
COL_P_UNANIMOUS <- "#08306B"
D_COLOURS <- c("#FFFFCC", "#FED976", "#FD8D3C", "#E31A1C", "#7F0000")

# AOI boundary coordinates
aoi <- st_read(file.path(data_dir, "Ward_Ahm.shp"), quiet = TRUE)
aoi_xy <- as.data.frame(st_coordinates(aoi))
names(aoi_xy)[1:2] <- c("lon", "lat")
aoi_xy$grp <- interaction(aoi_xy$L1, aoi_xy$L2, drop = TRUE)

read_png_grob <- function(path) {
  img <- readPNG(path)
  rasterGrob(img, interpolate = FALSE, width = unit(1, "npc"), height = unit(1, "npc"))
}

base_map <- function(png_file, xlim, ylim, title, draw_boundary = TRUE) {
  img <- read_png_grob(file.path(data_dir, png_file))
  p <- ggplot() +
    annotation_custom(img, xmin = xlim[1], xmax = xlim[2], ymin = ylim[1], ymax = ylim[2]) +
    coord_fixed(ratio = MAP_RATIO, xlim = xlim, ylim = ylim, expand = FALSE) +
    labs(title = title) +
    theme_void(base_family = FONT) +
    theme(
      plot.title = element_text(family = FONT, face = "bold", size = 9.3,
                                hjust = 0, margin = margin(b = 3, l = 2)),
      plot.margin = margin(2, 4, 4, 4),
      panel.border = element_rect(colour = "grey65", linewidth = 0.25, fill = NA)
    )
  if (draw_boundary) {
    p <- p + geom_path(data = aoi_xy, aes(x = lon, y = lat, group = grp),
                       colour = "grey25", linewidth = 0.28)
  }
  p
}

regions <- summary$regions
# region rectangles on main panels c and d
rect_df <- do.call(rbind, lapply(names(regions), function(rn) {
  r <- regions[[rn]]
  data.frame(
    id = ifelse(rn == "region1", "1", "2"),
    xmin = r$lon - r$half, xmax = r$lon + r$half,
    ymin = r$lat - r$half, ymax = r$lat + r$half
  )
}))
lab_df <- rect_df %>% mutate(x = xmin + 0.004, y = ymax - 0.004)

add_region_boxes <- function(p) {
  p +
    geom_rect(data = rect_df, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
              fill = NA, colour = "white", linewidth = 1.25, inherit.aes = FALSE) +
    geom_rect(data = rect_df, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
              fill = NA, colour = "black", linewidth = 0.55, inherit.aes = FALSE) +
    geom_label(data = lab_df, aes(x = x, y = y, label = id),
               hjust = 0, vjust = 1, size = 2.4, family = FONT, fontface = "bold",
               fill = alpha("white", 0.9), colour = "black",
               label.padding = unit(0.10, "lines"), linewidth = 0.15,
               label.r = unit(0.05, "lines"), show.legend = FALSE)
}

add_north_arrow <- function(p, x, y0, y1) {
  p +
    annotate("segment", x = x, xend = x, y = y0, yend = y1,
             colour = "white", linewidth = 1.4, lineend = "butt") +
    annotate("segment", x = x, xend = x, y = y0, yend = y1,
             colour = "black", linewidth = 0.7, lineend = "butt") +
    annotate("polygon",
             x = c(x, x - 0.0048, x, x + 0.0048),
             y = c(y1 + 0.0045, y1 - 0.0045, y1 - 0.002, y1 - 0.0045),
             fill = "black", colour = "white", linewidth = 0.25) +
    annotate("text", x = x, y = y1 + 0.0075, label = "N",
             family = FONT, fontface = "bold", size = 2.8, colour = "black")
}

add_scale_bar <- function(p, x0, y, km, text_offset = 0.004) {
  x1 <- x0 + km / (111.32 * cos(LAT_RAD))
  mid <- x0 + (x1 - x0) / 2
  h <- 0.0017
  p +
    annotate("rect", xmin = x0, xmax = mid, ymin = y - h / 2, ymax = y + h / 2,
             fill = "black", colour = "black", linewidth = 0.25) +
    annotate("rect", xmin = mid, xmax = x1, ymin = y - h / 2, ymax = y + h / 2,
             fill = "white", colour = "black", linewidth = 0.25) +
    annotate("text", x = c(x0, x1), y = y + text_offset,
             label = c("0", paste0(km, " km")),
             hjust = c(0, 1), vjust = 0, family = FONT, size = 2.2, colour = "black")
}

p_a <- base_map("map_a_false_colour.png", XLIM, YLIM,
                "(a) Landsat-8 false colour (R = SWIR1, G = NIR, B = Red)", TRUE)
p_a <- add_north_arrow(p_a, XLIM[1] + 0.022, YLIM[2] - 0.034, YLIM[2] - 0.016)
p_a <- add_scale_bar(p_a, XLIM[1] + 0.018, YLIM[1] + 0.014, 10)

p_b <- base_map("map_b_rf_water.png", XLIM, YLIM, "(b) Random Forest water map", TRUE)

p_c <- base_map("map_c_disagreement_D.png", XLIM, YLIM,
                "(c) Classifier disagreement index D(x)", TRUE)
p_c <- add_region_boxes(p_c)

p_d <- base_map("map_d_consensus_P.png", XLIM, YLIM,
                "(d) Classifier consensus score P(x)", TRUE)
p_d <- add_region_boxes(p_d)

r1 <- regions$region1
r2 <- regions$region2
p_e <- base_map("zoom_c_region1_D.png",
                c(r1$lon - r1$half, r1$lon + r1$half),
                c(r1$lat - r1$half, r1$lat + r1$half),
                "(e) Region 1 enlarged: disagreement D(x)", FALSE)
p_f <- base_map("zoom_c_region2_D.png",
                c(r2$lon - r2$half, r2$lon + r2$half),
                c(r2$lat - r2$half, r2$lat + r2$half),
                "(f) Region 2 enlarged: disagreement D(x)", FALSE)
p_e <- add_scale_bar(p_e, r1$lon - r1$half + 0.003, r1$lat - r1$half + 0.004, 2, text_offset = 0.0025)
p_f <- add_scale_bar(p_f, r2$lon - r2$half + 0.003, r2$lat - r2$half + 0.004, 2, text_offset = 0.0025)

# ---- Manual shared legend strip -------------------------------------------------
d_ramp <- grDevices::colorRampPalette(D_COLOURS)(80)
d_breaks <- seq(0, 2 / 3, length.out = 81)
bar_x0 <- 34; bar_x1 <- 64; bar_y0 <- 60; bar_y1 <- 74
bar_rects <- data.frame(
  xmin = seq(bar_x0, bar_x1, length.out = 81)[-81],
  xmax = seq(bar_x0, bar_x1, length.out = 81)[-1],
  fill = d_ramp
)
p_leg <- ggplot() +
  theme_void(base_family = FONT) +
  coord_cartesian(xlim = c(0, 100), ylim = c(0, 100), expand = FALSE, clip = "off") +
  # RF legend
  annotate("text", x = 0, y = 95, label = "Random Forest map", hjust = 0, vjust = 1,
           family = FONT, fontface = "bold", size = 2.9) +
  annotate("rect", xmin = 0, xmax = 4.5, ymin = 74, ymax = 86, fill = COL_RF_NONWATER,
           colour = "grey40", linewidth = 0.2) +
  annotate("text", x = 5.8, y = 80, label = "Non-water", hjust = 0, vjust = 0.5,
           family = FONT, size = 2.6) +
  annotate("rect", xmin = 0, xmax = 4.5, ymin = 54, ymax = 66, fill = COL_RF_WATER,
           colour = "grey40", linewidth = 0.2) +
  annotate("text", x = 5.8, y = 60, label = "Water", hjust = 0, vjust = 0.5,
           family = FONT, size = 2.6) +
  # Disagreement colourbar
  annotate("text", x = bar_x0, y = 95, label = "Disagreement index D(x)", hjust = 0, vjust = 1,
           family = FONT, fontface = "bold", size = 2.9) +
  geom_rect(data = bar_rects, aes(xmin = xmin, xmax = xmax, ymin = bar_y0, ymax = bar_y1),
            fill = bar_rects$fill, colour = NA, inherit.aes = FALSE) +
  annotate("rect", xmin = bar_x0, xmax = bar_x1, ymin = bar_y0, ymax = bar_y1,
           fill = NA, colour = "grey30", linewidth = 0.25) +
  annotate("text", x = c(bar_x0, bar_x0 + (bar_x1 - bar_x0) * 0.75, bar_x1),
           y = bar_y0 - 4, label = c("0", "0.50", "0.67"),
           hjust = c(0, 0.5, 1), vjust = 1, family = FONT, size = 2.4) +
  # Consensus legend
  annotate("text", x = 70, y = 95, label = "Classifier consensus P(x)", hjust = 0, vjust = 1,
           family = FONT, fontface = "bold", size = 2.9) +
  annotate("rect", xmin = 70, xmax = 73.5, ymin = 74, ymax = 86, fill = COL_P_DRY,
           colour = "grey40", linewidth = 0.2) +
  annotate("text", x = 74.7, y = 80, label = "Dry consensus (0)", hjust = 0, vjust = 0.5,
           family = FONT, size = 2.55) +
  annotate("rect", xmin = 70, xmax = 73.5, ymin = 54, ymax = 66, fill = COL_P_AMBIG,
           colour = "grey40", linewidth = 0.2) +
  annotate("text", x = 74.7, y = 60, label = "Classifier-dependent (0 < P < 1)", hjust = 0, vjust = 0.5,
           family = FONT, size = 2.55) +
  annotate("rect", xmin = 70, xmax = 73.5, ymin = 34, ymax = 46, fill = COL_P_UNANIMOUS,
           colour = "grey40", linewidth = 0.2) +
  annotate("text", x = 74.7, y = 40, label = "Unanimous water (P = 1)", hjust = 0, vjust = 0.5,
           family = FONT, size = 2.55) +
  annotate("text", x = 0, y = 18, label = "White areas: cloud-masked pixels or outside the study area",
           hjust = 0, vjust = 0.5, family = FONT, size = 2.35, colour = "grey35")

design <- "
AABB
CCDD
LLLL
EEFF
"
fig <- wrap_plots(A = p_a, B = p_b, C = p_c, D = p_d, L = p_leg, E = p_e, F = p_f,
                  design = design) +
  plot_layout(heights = c(1.00, 1.00, 0.30, 0.62))

width_in <- 7.2
height_in <- 10.4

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
