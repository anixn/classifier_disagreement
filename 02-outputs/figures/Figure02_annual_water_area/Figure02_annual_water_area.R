# Current main Figure 2: Annual Water Area by Classifier (2013-2024)
# (File was originally named Figure04.R under the old numbering.)
# Source data: raw GEE exports in 202609_Code_Rectified/GEE_rectified/
# Run from any working directory:
#   Rscript 02-outputs/figures/Figure02_annual_water_area/Figure02_annual_water_area.R

library(ggplot2)
library(dplyr)
library(tidyr)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
script_dir <- if (length(file_arg)) dirname(normalizePath(file_arg)) else getwd()

# Source data folder (single source of truth)
gee_dir <- normalizePath(file.path(script_dir, "..", "..", "..", "202609_Code_Rectified", "GEE_rectified"))
out_path <- file.path(script_dir, "Figure02_annual_water_area.pdf")

classifiers <- c(
  cart = "RECTIFIED_WA_CART_seed42.csv",
  md   = "RECTIFIED_WA_MD_seed42.csv",
  nb   = "RECTIFIED_WA_NB_seed42.csv",
  rf   = "RECTIFIED_WA_RF_seed42.csv"
)

monthly_list <- lapply(names(classifiers), function(clf) {
  d <- read.csv(file.path(gee_dir, classifiers[[clf]]), stringsAsFactors = FALSE)
  data.frame(
    year = as.integer(d$year),
    month = as.integer(d$month),
    Classifier = paste0(clf, "_avg"),
    waterArea = as.numeric(gsub(",", "", as.character(d$waterArea)))
  )
})
monthly <- bind_rows(monthly_list)

yearly_long <- monthly %>%
  group_by(year, Classifier) %>%
  summarise(Area = mean(waterArea, na.rm = TRUE), .groups = "drop") %>%
  mutate(Classifier = factor(Classifier, levels = c("cart_avg", "md_avg", "nb_avg", "rf_avg")))

classifier_colors <- c("#1B9E77", "#D95F02", "#7570B3", "#E7298A")

# Plot with points, lines, and linear trend lines (same style as original Figure 4)
p <- ggplot(yearly_long, aes(x = year, y = Area, color = Classifier)) +
  geom_point(size = 3, shape = 21, fill = "white", stroke = 1) +
  geom_line(linewidth = 0.5, alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 1, linetype = "dashed") +
  scale_x_continuous(breaks = seq(2013, 2024, by = 1)) +
  scale_color_manual(values = classifier_colors) +
  labs(
    title = "Annual Water Area by Classifier (2013-2024)",
    x = "Year",
    y = "Area (Ha)",
    color = "Classifier"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(size = 14, face = "bold", hjust = 0.5),
    axis.title = element_text(size = 12, face = "bold"),
    axis.text = element_text(size = 10),
    axis.text.x = element_text(angle = 45, hjust = 1, size = 10),
    legend.position = c(0.05, 0.95),
    legend.justification = c(0, 1),
    legend.title = element_text(size = 10, face = "bold"),
    legend.text = element_text(size = 10),
    legend.background = element_rect(color = "black", fill = "white", linewidth = 0.5),
    panel.grid.major = element_line(color = "gray90"),
    panel.grid.minor = element_blank(),
    panel.border = element_rect(color = "black", fill = NA, linewidth = 0.5),
    plot.margin = margin(10, 10, 10, 10, "pt")
  )

ggsave(out_path, plot = p, width = 10, height = 7.5, units = "in")
message("Saved: ", out_path)
