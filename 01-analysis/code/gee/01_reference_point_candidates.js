// ================================================================
// Step 0: Generate 500 candidate reference points
// 250 water and 250 non-water candidates from Sentinel-2 (2021-2023).
// Final 300-point set (150 water / 150 non-water) was obtained after
// removing spatially overcrowded candidates and visual quality checks.
// Exports: 1 = Water, 0 = Non-water
// Local data folder: 01-analysis/data/
// ================================================================

// 1. IMPORT YOUR AOI
var aoi = table;

// 2. LOAD SENTINEL-2 (3 years, clear scenes only)
var s2 = ee
  .ImageCollection("COPERNICUS/S2_SR")
  .filterBounds(aoi)
  .filterDate("2021-01-01", "2023-12-31")
  .filterMetadata("CLOUDY_PIXEL_PERCENTAGE", "less_than", 20);

print("Number of Sentinel-2 images:", s2.size());

// 3. FIXED: Select only the bands we need (B2, B3, B4, B8, B11, SCL)
//    Then add MNDWI. This ensures all images have identical band sets.
function prepareImage(image) {
  // Select core bands + SCL for cloud masking
  var selected = image.select(["B2", "B3", "B4", "B8", "B11", "SCL"]);

  // Cloud mask using SCL: keep only clear land/water/vegetation
  var scl = selected.select("SCL");
  var clear = scl.eq(4).or(scl.eq(5)).or(scl.eq(6)).or(scl.eq(7));
  var masked = selected.updateMask(clear);

  // Add MNDWI (using B3 and B11)
  var mndwi = masked.normalizedDifference(["B3", "B11"]).rename("MNDWI");
  return masked.addBands(mndwi);
}

var prepared = s2.map(prepareImage);

// 4. MEDIAN COMPOSITE (all images now have: B2,B3,B4,B8,B11,SCL,MNDWI)
var medianImage = prepared.median().clip(aoi);
print("Median image bands:", medianImage.bandNames());

// 5. ARID/SEMI-ARID MNDWI THRESHOLDS
var mndwi = medianImage.select("MNDWI");
var waterMask = mndwi.gt(0.0); // Water: MNDWI > 0.0
var landMask = mndwi.lt(-0.1); // Land: MNDWI < -0.1

// 💡 If water pixels are too few, change 0.0 to -0.05 and re-run.

// 6. CREATE CLASS IMAGE: 1 = Water, 0 = Land, -1 = Unclassified
var classImage = ee
  .Image(-1)
  .rename("class")
  .where(waterMask, 1)
  .where(landMask, 0)
  .clip(aoi);

// 7. VISUALIZE THE MASK
Map.centerObject(aoi, 10);
Map.addLayer(
  classImage,
  { min: -1, max: 1, palette: ["black", "brown", "blue"] },
  "Rough Mask (Blue=Water, Brown=Land)",
);

// 8. GENERATE 250 WATER + 250 LAND POINTS (scale = 10 m)
var samplePoints = classImage.stratifiedSample({
  numPoints: 500,
  classBand: "class",
  region: aoi,
  scale: 10, // Sentinel-2 resolution
  seed: 123, // Change for a different random set
  classValues: [0, 1],
  classPoints: [250, 250],
  geometries: true,
});

// 9. FILTER OUT ANY -1 (just in case)
var trainingPoints = samplePoints.filter(ee.Filter.gte("class", 0));

// 10. STATISTICS
print("✅ Total points:", trainingPoints.size());
var waterCount = trainingPoints.filter(ee.Filter.eq("class", 1)).size();
var landCount = trainingPoints.filter(ee.Filter.eq("class", 0)).size();
print("✅ Water (1):", waterCount);
print("✅ Non-water (0):", landCount);

// 11. ADD POINTS TO MAP
Map.addLayer(trainingPoints, { color: "00FFFF" }, "Training Points (Cyan)");

// 12. EXPORT AS SHAPEFILE
Export.table.toDrive({
  collection: trainingPoints,
  description: "TrainingPoints_S2_2021_2023_250Water_250Land",
  folder: "GEE_Exports",
  fileFormat: "SHP",
});

print('✅ Export task ready. Go to "Tasks" tab to download.');
print("💡 If water coverage looks poor, lower threshold to -0.05 in Line 33.");
