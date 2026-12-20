# Issue 11: geographically withheld (spatial-block) validation figure
#
# Panel (a): the 300 reference points in five contiguous spatial blocks
#            (k-means on coordinates, seed 42) over a single merged Ahmedabad
#            Municipal Corporation boundary (the 48 ward polygons are merged;
#            internal ward lines are not drawn).
# Panel (b): point-month overall accuracy from the common random split (seed 42)
#            and from the pooled spatially withheld test.
#
# Inputs
#   202609_Code_Rectified/GEE_rectified/RECTIFIED_point_spatial_blocks_seed42.csv
#   202609_Code_Rectified/GEE_rectified/RECTIFIED_<CLF>_test_predictions_seed42.csv
#   02-outputs/tables/issue11_spatial_block_cv_summary.csv
#   02-outputs/figures/spatial_data/ahmedabad_wards/Ahmedabad_Wards_DataMeet.shp
#
# Outputs (same folder as this script)
#   FigureS6_spatial_block_validation.svg  (editable text; Roboto font)
#   FigureS6_spatial_block_validation.pdf
#   FigureS6_spatial_block_validation.png  (preview, 300 dpi)
#
# Run from any working directory:
#   Rscript 02-outputs/figures/FigureS6_spatial_block_validation/FigureS6_spatial_block_validation.R

suppressPackageStartupMessages({
  library(sf)
  library(ggplot2)
  library(dplyr)
  library(tidyr)
  library(readr)
  library(patchwork)
  library(systemfonts)
})

# The user .Rprofile enables showtext, which renders text as glyph paths and
# makes SVG text non-editable. Turn it off so svglite writes real <text> nodes.
if (requireNamespace("showtext", quietly = TRUE)) showtext::showtext_auto(FALSE)

# ---------- paths ----------
args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
script_dir <- if (length(file_arg)) dirname(normalizePath(file_arg)) else getwd()
root_dir <- normalizePath(file.path(script_dir, "..", "..", ".."))
gee_dir <- file.path(root_dir, "202609_Code_Rectified", "GEE_rectified")
table_dir <- file.path(root_dir, "02-outputs", "tables")
ward_shp <- file.path(script_dir, "spatial_data", "ahmedabad_wards", "Ahmedabad_Wards_DataMeet.shp")

out_svg <- file.path(script_dir, "FigureS6_spatial_block_validation.svg")
out_pdf <- file.path(script_dir, "FigureS6_spatial_block_validation.pdf")
out_png <- file.path(script_dir, "FigureS6_spatial_block_validation.png")

FONT <- "Roboto"
CLASSIFIERS <- c("CART", "MD", "NB", "RF")

# ---------- data ----------
pts <- read_csv(file.path(gee_dir, "RECTIFIED_point_spatial_blocks_seed42.csv"),
                show_col_types = FALSE) %>%
  mutate(
    block_num = as.integer(spatial_block) + 1L,
    class_lab = factor(ifelse(class == 0, "Water point", "Non-water point"),
                       levels = c("Water point", "Non-water point"))
  )

block_n <- pts %>% count(block_num) %>% rename(block_n = n) %>% arrange(block_num)
block_levels <- paste0("Block ", block_n$block_num, " (n = ", block_n$block_n, ")")
pts <- pts %>%
  left_join(block_n, by = "block_num") %>%
  mutate(block_lab = factor(paste0("Block ", block_num, " (n = ", block_n, ")"),
                            levels = block_levels))

# random-split point-month OA from the GEE test predictions
random_oa <- sapply(CLASSIFIERS, function(clf) {
  d <- read_csv(file.path(gee_dir, paste0("RECTIFIED_", clf, "_test_predictions_seed42.csv")),
                show_col_types = FALSE)
  names(d) <- tolower(trimws(names(d)))
  100 * mean(as.integer(d$class) == as.integer(d$classification))
})

summary_tbl <- read_csv(file.path(table_dir, "issue11_spatial_block_cv_summary.csv"),
                        show_col_types = FALSE)
sp_oa <- summary_tbl %>%
  filter(validation == "spatial-block", level == "point-month") %>%
  select(classifier, OA)
sp_oa$OA <- 100 * sp_oa$OA

bar_df <- data.frame(
  classifier = factor(CLASSIFIERS, levels = rev(CLASSIFIERS)),
  Random = random_oa[CLASSIFIERS],
  Spatial = sp_oa$OA[match(CLASSIFIERS, sp_oa$classifier)]
) %>%
  pivot_longer(c(Random, Spatial), names_to = "scheme", values_to = "OA") %>%
  mutate(scheme = factor(ifelse(scheme == "Random", "Common random split",
                                "Spatially withheld (pooled)"),
                         levels = c("Common random split", "Spatially withheld (pooled)")))

# ward shapefile (DataMeet Municipal Spatial Data, CC BY 4.0):
# merge the 48 ward polygons into one city outline. The generalised ward
# polygons leave small gaps between neighbours (seen as slits and an interior
# hole); a 200 m buffer closing closes these gaps, then only the exterior ring
# is kept so the map shows one outer border and no internal ward lines.
wards <- st_read(ward_shp, quiet = TRUE) %>% st_transform(32643)
city_geom <- st_union(st_make_valid(wards))
city_closed <- st_buffer(st_buffer(city_geom, 200), -200)
city_ring <- st_coordinates(city_closed)
city_ring <- city_ring[city_ring[, "L1"] == 1, c("X", "Y")]
city_boundary <- st_sfc(st_polygon(list(unname(city_ring))), crs = 32643) %>%
  st_transform(4326)

# convex hull outlines/fills for the spatial blocks
hulls <- pts %>%
  group_by(block_num, block_lab) %>%
  slice(chull(lon, lat)) %>%
  ungroup()

# block label positions: search a grid inside each block hull for a label
# centre whose approximate label box (half-width 0.027 deg longitude,
# half-height 0.0055 deg latitude) contains no reference points, choosing the
# candidate closest to the block centre. This keeps labels off the points.
label_hw <- 0.027
label_hh <- 0.0055
block_labels <- do.call(rbind, lapply(split(pts, pts$block_num), function(d) {
  hull <- d[chull(d$lon, d$lat), c("lon", "lat")]
  grid <- expand.grid(
    lon = seq(min(d$lon), max(d$lon), length.out = 220),
    lat = seq(min(d$lat), max(d$lat), length.out = 220)
  )
  inside <- sp::point.in.polygon(grid$lon, grid$lat, hull$lon, hull$lat) == 1
  grid <- grid[inside, , drop = FALSE]
  clear <- !vapply(seq_len(nrow(grid)), function(i) {
    any(abs(d$lon - grid$lon[i]) < label_hw &
          abs(d$lat - grid$lat[i]) < label_hh)
  }, logical(1))
  grid <- grid[clear, , drop = FALSE]
  scale_x <- cos(mean(d$lat) * pi / 180)
  dist_centre <- sqrt(((grid$lon - mean(d$lon)) * scale_x)^2 +
                        (grid$lat - mean(d$lat))^2)
  best <- grid[which.min(dist_centre), , drop = FALSE]
  data.frame(block_num = d$block_num[1], block_lab = as.character(d$block_lab[1]),
             lon = best$lon, lat = best$lat)
}))

# distinct academic qualitative palette: ColorBrewer Dark2 (Brewer et al.)
block_cols <- setNames(c("#1B9E77", "#D95F02", "#7570B3", "#E7298A", "#66A61E"),
                       block_levels)

# ---------- panel (a): map ----------
p_map <- ggplot() +
  geom_sf(data = city_boundary, fill = "grey98", colour = NA) +
  geom_polygon(data = hulls, aes(lon, lat, group = block_num, fill = block_lab),
               alpha = 0.11, colour = NA, show.legend = FALSE) +
  geom_point(data = pts, aes(lon, lat, colour = block_lab, shape = class_lab),
             size = 1.9, stroke = 0.55, alpha = 0.95) +
  geom_sf(data = city_boundary, fill = NA, colour = "grey15", linewidth = 0.6) +
  geom_label(data = block_labels,
             aes(lon, lat, label = block_lab, colour = block_lab),
             size = 2.9, family = FONT, fontface = "bold",
             fill = alpha("white", 0.92), linewidth = 0.28,
             label.padding = unit(0.12, "lines"), show.legend = FALSE) +
  scale_colour_manual(values = block_cols, drop = FALSE) +
  scale_fill_manual(values = block_cols, drop = FALSE) +
  scale_shape_manual(values = c("Water point" = 16, "Non-water point" = 2), drop = FALSE) +
  guides(
    fill = "none",
    colour = guide_legend(title = "Spatial block", order = 1, nrow = 2, byrow = TRUE,
                          override.aes = list(shape = 16, size = 2.3, alpha = 1)),
    shape = guide_legend(title = "Reference point", order = 2, nrow = 2, byrow = TRUE,
                         override.aes = list(colour = "grey25", size = 2.2))
  ) +
  # north arrow (top-left, outside ward boundary)
  annotate("segment", x = 72.4535, xend = 72.4535, y = 23.122, yend = 23.135,
           linewidth = 0.55, colour = "black", lineend = "butt") +
  annotate("polygon", x = c(72.4535, 72.4505, 72.4565),
           y = c(23.1370, 23.1305, 23.1305),
           fill = "black", colour = "black", linewidth = 0.15) +
  annotate("text", x = 72.4535, y = 23.1392, label = "N", family = FONT,
           fontface = "bold", size = 2.7, colour = "black", vjust = 0) +
  # 10 km scale bar (bottom strip, outside ward boundary)
  annotate("rect",
           xmin = c(72.456, 72.456 + 5 / (111.32 * cos(23.03 * pi / 180))),
           xmax = c(72.456 + 5 / (111.32 * cos(23.03 * pi / 180)),
                    72.456 + 10 / (111.32 * cos(23.03 * pi / 180))),
           ymin = 22.8980, ymax = 22.9002,
           fill = c("black", "white"), colour = "black", linewidth = 0.25) +
  annotate("text",
           x = c(72.456, 72.456 + 5 / (111.32 * cos(23.03 * pi / 180)),
                 72.456 + 10 / (111.32 * cos(23.03 * pi / 180))),
           y = 22.9025, label = c("0", "5", "10 km"), family = FONT,
           size = 2.15, colour = "black", vjust = 0) +
  coord_sf(xlim = c(72.444, 72.706), ylim = c(22.895, 23.148), expand = FALSE,
           label_axes = "----") +
  labs(x = "Longitude (\u00b0E)", y = "Latitude (\u00b0N)",
       title = "(a) Reference points in five spatial blocks") +
  theme_minimal(base_family = FONT, base_size = 9) +
  theme(
    plot.title = element_text(face = "bold", size = 10.5, margin = margin(b = 4)),
    axis.title = element_text(size = 9),
    axis.text = element_text(size = 8, colour = "grey20"),
    axis.text.x = element_text(angle = 30, hjust = 1),
    panel.grid.major = element_line(colour = "grey90", linewidth = 0.3, linetype = "dotted"),
    panel.grid.minor = element_blank(),
    legend.position = "bottom",
    legend.box = "horizontal",
    legend.title = element_text(size = 8.5, face = "bold"),
    legend.text = element_text(size = 8),
    legend.key.height = unit(0.35, "cm"),
    legend.key.width = unit(0.45, "cm"),
    legend.margin = margin(t = 0, b = 0),
    plot.margin = margin(4, 6, 2, 4)
  )

# ---------- panel (b): accuracy bars, grey only ----------
p_bar <- ggplot(bar_df, aes(x = OA, y = classifier, fill = scheme)) +
  geom_col(position = position_dodge(width = 0.66), width = 0.60, colour = NA) +
  geom_text(aes(label = sprintf("%.2f%%", OA)),
            position = position_dodge(width = 0.66), hjust = -0.08,
            size = 2.65, family = FONT, colour = "grey15") +
  scale_fill_manual(values = c("Common random split" = "#C9C9C9",
                               "Spatially withheld (pooled)" = "#6F6F6F")) +
  coord_cartesian(xlim = c(90, 96.2)) +
  scale_x_continuous(breaks = seq(90, 96, 1), expand = expansion(mult = c(0, 0))) +
  labs(x = "Point-month overall accuracy (%)", y = NULL,
       title = "(b) Random split vs. spatially withheld test", fill = NULL) +
  theme_minimal(base_family = FONT, base_size = 9) +
  theme(
    plot.title = element_text(face = "bold", size = 10.5, margin = margin(b = 4)),
    axis.title.x = element_text(size = 9),
    axis.text = element_text(size = 8.5, colour = "grey20"),
    panel.grid.major.x = element_line(colour = "grey88", linewidth = 0.3, linetype = "dotted"),
    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank(),
    legend.position = "bottom",
    legend.text = element_text(size = 8),
    legend.key.height = unit(0.32, "cm"),
    legend.key.width = unit(0.5, "cm"),
    plot.margin = margin(2, 6, 4, 4)
  )

fig <- (p_map / p_bar) + plot_layout(heights = c(3.15, 1.0))

# ---------- save ----------
fs <- systemfonts::match_fonts(FONT)
message("Roboto font: ", fs$path)

width_in <- 6.9
height_in <- 8.3

svglite::svglite(out_svg, width = width_in, height = height_in, bg = "white",
                 fix_text_size = FALSE)
print(fig)
dev.off()

cairo_pdf(out_pdf, width = width_in, height = height_in, family = FONT, bg = "white")
print(fig)
dev.off()

ragg::agg_png(out_png, width = width_in, height = height_in, units = "in", res = 300, background = "white")
print(fig)
dev.off()

message("Saved: ", out_svg)
message("Saved: ", out_pdf)
message("Saved: ", out_png)
