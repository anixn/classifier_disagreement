# Table 2: Seasonal water-area summary (rectified seed-42 data)
# Source data: raw GEE exports in 202609_Code_Rectified/GEE_rectified/
#   - RECTIFIED_WA_CART/MD/NB/RF_seed42.csv
#   - GEE_climate_monthly.csv (precipitation, temperature, season)
#   - RECTIFIED_monthly_coverage_seed42.csv (valid-area fraction, scenes)
# Writes: 02-outputs/tables/table2.xlsx
# Run: Rscript Table02.R

library(dplyr)
library(openxlsx)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grep("^--file=", args)])
script_dir <- if (length(file_arg)) dirname(normalizePath(file_arg)) else getwd()

gee_dir <- normalizePath(file.path(script_dir, "..", "..", "202609_Code_Rectified", "GEE_rectified"))
out_path <- file.path(script_dir, "table2.xlsx")

# Climate and coverage source tables
monthly <- read.csv(file.path(gee_dir, "GEE_climate_monthly.csv"), stringsAsFactors = FALSE)
coverage <- read.csv(file.path(gee_dir, "RECTIFIED_monthly_coverage_seed42.csv"), stringsAsFactors = FALSE)
coverage$year <- as.integer(coverage$year)
coverage$month <- as.integer(coverage$month)
monthly <- merge(monthly, coverage[, c("year", "month", "n_scenes", "valid_fraction")],
                 by = c("year", "month"), all.x = TRUE, sort = FALSE)

# Add the four rectified water-area series from the GEE exports
classifiers <- c(
  cart = "RECTIFIED_WA_CART_seed42.csv",
  md   = "RECTIFIED_WA_MD_seed42.csv",
  nb   = "RECTIFIED_WA_NB_seed42.csv",
  rf   = "RECTIFIED_WA_RF_seed42.csv"
)

for (clf in names(classifiers)) {
  d <- read.csv(file.path(gee_dir, classifiers[[clf]]), stringsAsFactors = FALSE)
  d$year <- as.integer(d$year)
  d$month <- as.integer(d$month)
  col_name <- paste0("wa_", clf, "_ha")
  d[[col_name]] <- as.numeric(gsub(",", "", as.character(d$waterArea)))
  d <- d[, c("year", "month", col_name)]
  monthly <- merge(monthly, d, by = c("year", "month"), all.x = TRUE, sort = FALSE)
}

monthly$seasons <- factor(monthly$seasons, levels = c("Summer", "Monsoon", "Winter"))

vars <- list(
  "WA CART (ha)" = "wa_cart_ha",
  "WA MD (ha)"   = "wa_md_ha",
  "WA NB (ha)"   = "wa_nb_ha",
  "WA RF (ha)"   = "wa_rf_ha",
  "Precipitation (mm/mon)" = "precipitation_mm_mon",
  "Temperature (C)" = "Temperature",
  "Valid-area fraction" = "valid_fraction",
  "Scenes per month" = "n_scenes"
)

rows <- lapply(names(vars), function(label) {
  col <- vars[[label]]
  vals <- lapply(c("Summer", "Monsoon", "Winter"), function(s) {
    x <- monthly[[col]][monthly$seasons == s]
    x <- suppressWarnings(as.numeric(x))
    c(mean = mean(x, na.rm = TRUE), min = min(x, na.rm = TRUE), max = max(x, na.rm = TRUE))
  })
  names(vals) <- c("Summer", "Monsoon", "Winter")
  data.frame(
    Variable = label,
    Summer_Mean = vals$Summer["mean"], Summer_Min = vals$Summer["min"], Summer_Max = vals$Summer["max"],
    Monsoon_Mean = vals$Monsoon["mean"], Monsoon_Min = vals$Monsoon["min"], Monsoon_Max = vals$Monsoon["max"],
    Winter_Mean = vals$Winter["mean"], Winter_Min = vals$Winter["min"], Winter_Max = vals$Winter["max"],
    check.names = FALSE, row.names = NULL
  )
})
table2 <- bind_rows(rows)

# Rounding matching the manuscript table
num_cols <- setdiff(names(table2), "Variable")
precip_max <- sapply(c("Summer", "Monsoon", "Winter"), function(s) {
  x <- suppressWarnings(as.numeric(monthly$precipitation_mm_mon[monthly$seasons == s]))
  max(x, na.rm = TRUE)
})
valid_monsoon_min <- min(suppressWarnings(as.numeric(monthly$valid_fraction[monthly$seasons == "Monsoon"])),
                         na.rm = TRUE)
table2[num_cols] <- lapply(table2[num_cols], function(z) round(as.numeric(z), 2))
precip_row <- table2$Variable == "Precipitation (mm/mon)"
table2[precip_row, c("Summer_Max", "Monsoon_Max", "Winter_Max")] <- round(precip_max, 3)
valid_row <- table2$Variable == "Valid-area fraction"
table2[valid_row, "Monsoon_Min"] <- round(valid_monsoon_min, 3)
scenes_row <- table2$Variable == "Scenes per month"
table2[scenes_row, num_cols] <- lapply(table2[scenes_row, num_cols], function(z) round(as.numeric(z), 1))

write.xlsx(table2, file = out_path, overwrite = TRUE, rowNames = FALSE)
print(table2, row.names = FALSE)
message("Saved: ", out_path)
