# Supplementary Figure S4: hydro-climatic phase-space diagram
#
# Rebuilds the old Figure 8 ("Classifier Disagreement (largest pair per month)")
# from the current seed-42 monthly water-area series. The layout and variable
# definitions follow the old Step04_Climate_Interactions.rmd code (Section:
# "Disagreement panel"), with a cleaner colour scheme and legend.
#
# Inputs: 202609_Code_Rectified/GEE_rectified/
#   GEE_climate_monthly.csv
#   RECTIFIED_WA_{CART,MD,NB,RF}_seed42.csv
#
# Outputs (this folder):
#   FigureS4_phase_space.svg  (editable text; Roboto font)
#   FigureS4_phase_space.pdf
#   FigureS4_phase_space.png  (300 dpi preview)
#   figS4_data/phase_space_points.csv
#
# Run from any working directory:
#   Rscript 02-outputs/figures/FigureS4_phase_space/FigureS4_phase_space.R

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(ggplot2)
  library(systemfonts)
})

# Disable showtext (enabled in .Rprofile) so svglite writes real <text> nodes.
if (requireNamespace("showtext", quietly = TRUE)) showtext::showtext_auto(FALSE)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
script_dir <- if (length(file_arg)) dirname(normalizePath(file_arg)) else getwd()
gee_dir <- normalizePath(file.path(script_dir, "..", "..", "..", "202609_Code_Rectified", "GEE_rectified"))
data_dir <- file.path(script_dir, "figS4_data")
dir.create(data_dir, showWarnings = FALSE, recursive = TRUE)

out_svg <- file.path(script_dir, "FigureS4_phase_space.svg")
out_pdf <- file.path(script_dir, "FigureS4_phase_space.pdf")
out_png <- file.path(script_dir, "FigureS4_phase_space.png")

FONT <- "Roboto"

# ---- Data -----------------------------------------------------------------
clim <- read_csv(file.path(gee_dir, "GEE_climate_monthly.csv"), show_col_types = FALSE) %>%
  mutate(year = as.integer(year), month = as.integer(month))

monthly <- clim %>% arrange(year, month)
for (k in c("CART", "MD", "NB", "RF")) {
  d <- read_csv(file.path(gee_dir, paste0("RECTIFIED_WA_", k, "_seed42.csv")), show_col_types = FALSE) %>%
    mutate(year = as.integer(year), month = as.integer(month),
           wa = as.numeric(gsub(",", "", as.character(waterArea)))) %>%
    select(year, month, wa)
  names(d)[3] <- paste0("wa_", tolower(k))
  monthly <- left_join(monthly, d, by = c("year", "month"))
}

monthly <- monthly %>%
  mutate(precipitation_log = log1p(precipitation_mm_mon)) %>%
  filter(complete.cases(across(c(precipitation_mm_mon, Temperature,
                                 wa_cart, wa_md, wa_nb, wa_rf))))

# Largest absolute pairwise difference from RF for each month (old Figure 8 definition)
disagreement <- monthly %>%
  mutate(
    diff_RF_MD = wa_rf - wa_md,
    diff_RF_NB = wa_rf - wa_nb,
    diff_RF_CART = wa_rf - wa_cart
  ) %>%
  rowwise() %>%
  mutate(
    max_abs_diff = max(abs(diff_RF_MD), abs(diff_RF_NB), abs(diff_RF_CART), na.rm = TRUE),
    Comparison = case_when(
      max_abs_diff == abs(diff_RF_MD) ~ "RF\u2013MD",
      max_abs_diff == abs(diff_RF_NB) ~ "RF\u2013NB",
      max_abs_diff == abs(diff_RF_CART) ~ "RF\u2013CART"
    ),
    Difference = case_when(
      Comparison == "RF\u2013MD" ~ diff_RF_MD,
      Comparison == "RF\u2013NB" ~ diff_RF_NB,
      Comparison == "RF\u2013CART" ~ diff_RF_CART
    )
  ) %>%
  ungroup() %>%
  arrange(year, month) %>%
  mutate(Comparison = factor(Comparison, levels = c("RF\u2013CART", "RF\u2013MD", "RF\u2013NB")))

points_out <- disagreement %>%
  select(year, month, seasons, precipitation_mm_mon, precipitation_log, Temperature,
         wa_cart, wa_md, wa_nb, wa_rf,
         diff_RF_CART, diff_RF_MD, diff_RF_NB,
         Comparison, Difference, max_abs_diff)
write_csv(points_out, file.path(data_dir, "phase_space_points.csv"))

# ---- Plot -----------------------------------------------------------------
comp_colours <- c(
  "RF\u2013CART" = "#1F4E79",
  "RF\u2013MD"   = "#D97706",
  "RF\u2013NB"   = "#7D4E8C"
)

p <- ggplot(disagreement, aes(x = precipitation_log, y = Temperature)) +
  geom_density_2d_filled(
    aes(fill = as.numeric(after_stat(level))),
    alpha = 0.9,
    bins = 10,
    show.legend = FALSE
  ) +
  scale_fill_gradient(
    low = "#F7F9FB",
    high = "#B7C4CE",
    guide = "none"
  ) +
  geom_density_2d(
    colour = "#64748B",
    linewidth = 0.28,
    alpha = 0.55,
    bins = 10,
    show.legend = FALSE
  ) +
  geom_point(
    aes(colour = Comparison, size = max_abs_diff),
    shape = 16,
    alpha = 0.95
  ) +
  geom_point(
    aes(size = max_abs_diff),
    shape = 1,
    colour = "#1A1A1A",
    stroke = 0.22,
    show.legend = FALSE
  ) +
  scale_colour_manual(
    name = "Largest disagreement",
    values = comp_colours,
    drop = FALSE
  ) +
  scale_size_continuous(
    name = "|Difference| (ha)",
    range = c(1.3, 10),
    trans = "sqrt",
    breaks = c(500, 1000, 2000, 3000, 5000)
  ) +
  scale_x_continuous(
    breaks = log1p(c(0, 10, 25, 50, 100, 200, 400, 600)),
    labels = c("0", "10", "25", "50", "100", "200", "400", "600"),
    expand = expansion(mult = 0.03)
  ) +
  scale_y_continuous(
    breaks = seq(20, 35, by = 5),
    expand = expansion(mult = 0.03)
  ) +
  labs(
    x = "Monthly precipitation (mm month\u207b\u00b9; log(1+P) scale)",
    y = "Temperature (\u00b0C)"
  ) +
  theme_bw(base_size = 14, base_family = FONT) +
  theme(
    text = element_text(family = FONT, colour = "#1a1a1a"),
    panel.grid = element_blank(),
    panel.border = element_rect(colour = "#1a1a1a", fill = NA, linewidth = 0.6),
    panel.background = element_rect(fill = "white", colour = NA),
    plot.background = element_rect(fill = "white", colour = NA),
    axis.text = element_text(colour = "#1a1a1a", size = 12),
    axis.title = element_text(colour = "#1a1a1a", size = 15, face = "bold"),
    axis.ticks = element_line(colour = "#1a1a1a", linewidth = 0.4),
    axis.ticks.length = unit(2.5, "pt"),
    legend.position = "bottom",
    legend.box = "horizontal",
    legend.box.just = "center",
    legend.title = element_text(size = 12, face = "bold"),
    legend.text = element_text(size = 11),
    legend.margin = margin(t = 4, r = 4, b = 2, l = 4, "pt"),
    plot.margin = margin(8, 10, 6, 8, "pt")
  ) +
  guides(
    colour = guide_legend(
      order = 1, nrow = 1, title.position = "top",
      override.aes = list(size = 4, shape = 16, alpha = 1)
    ),
    size = guide_legend(
      order = 2, nrow = 1, title.position = "top",
      override.aes = list(shape = 21, fill = "#6B7280", colour = "#1A1A1A",
                          stroke = 0.2, alpha = 1)
    )
  )

width_in <- 10.5
height_in <- 8.3
fs <- systemfonts::match_fonts(FONT)
message("Roboto font: ", fs$path)

svglite::svglite(out_svg, width = width_in, height = height_in, bg = "white",
                 fix_text_size = FALSE)
suppressWarnings(print(p))
dev.off()

cairo_pdf(out_pdf, width = width_in, height = height_in, family = FONT, bg = "white")
suppressWarnings(print(p))
dev.off()

ragg::agg_png(out_png, width = width_in, height = height_in, units = "in", res = 300,
              background = "white")
suppressWarnings(print(p))
dev.off()

message("Saved: ", out_svg)
message("Saved: ", out_pdf)
message("Saved: ", out_png)
message("Points: ", nrow(disagreement), "; range |difference|: ",
        round(min(disagreement$max_abs_diff), 1), "-", round(max(disagreement$max_abs_diff), 1), " ha")
print(count(disagreement, Comparison))
