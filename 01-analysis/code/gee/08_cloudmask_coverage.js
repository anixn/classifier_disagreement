// ============================================================
// Cloud-mask coverage export (same seed-42 preprocessing as 02_main_classifiers_cart_md_rf.js)
//
// Purpose: export monthly valid-area fraction and scene counts for the
// 60-cloud-mask / null-pixel-bias analysis (Issue 02).
//
// Output (Google Drive folder GEE_rectified; copy locally to 01-analysis/data/):
//   RECTIFIED_monthly_coverage_seed42.csv
// Columns:
//   date, year, month, n_scenes, valid_area_ha, aoi_area_ha, valid_fraction
//
// Notes:
//   - Same Landsat 8 cloud filter and QA_PIXEL mask as the main rectified script.
//   - n_scenes = number of Landsat scenes in that month after the
//     scene-level CLOUD_COVER < 70 filter.
//   - valid_area_ha = cloud-free/observed area within the AOI in the
//     monthly median composite.
//   - valid_fraction = valid_area_ha / aoi_area_ha.
// ============================================================

var SEED = 42;
var DRIVE_FOLDER = 'GEE_rectified';

var AOI_ID = 'projects/ee-water-enc/assets/ward-ahm';
var FEATURES = ['SR_B2', 'SR_B3', 'SR_B4', 'SR_B5', 'SR_B6', 'SR_B7', 'NDWI', 'MNDWI'];

var aoi = ee.FeatureCollection(AOI_ID);

// ========== 1. LOAD LANDSAT 8 ==========
var landsat8 = ee.ImageCollection('LANDSAT/LC08/C02/T1_L2')
    .filterBounds(aoi)
    .filterDate('2013-01-01', '2024-12-31')
    .filterMetadata('CLOUD_COVER', 'less_than', 70);
print('Total images:', landsat8.size());

// ========== 2. CLOUD MASK ==========
function maskClouds(image) {
  var qa = image.select('QA_PIXEL');
  var cloudBitMask = 1 << 3;
  var cloudShadowBitMask = 1 << 4;
  var mask = qa.bitwiseAnd(cloudBitMask).eq(0)
               .and(qa.bitwiseAnd(cloudShadowBitMask).eq(0));
  return image.updateMask(mask);
}
var masked = landsat8.map(maskClouds);

// ========== 3. ADD INDICES ==========
function addIndices(image) {
  var ndwi = image.normalizedDifference(['SR_B3', 'SR_B5']).rename('NDWI');
  var mndwi = image.normalizedDifference(['SR_B3', 'SR_B6']).rename('MNDWI');
  return image.addBands([ndwi, mndwi]);
}
var withIndices = masked.map(addIndices);

// ========== 4. MONTHLY MEDIAN COMPOSITES ==========
var years = ee.List.sequence(2013, 2024);
var monthlyCompositeCollection = ee.ImageCollection(
  years.map(function(year) {
    return ee.List.sequence(1, 12).map(function(month) {
      month = ee.Number(month).toInt();
      var start = ee.Date.fromYMD(year, month, 1);
      var end = start.advance(1, 'month');
      var filtered = withIndices.filterDate(start, end);
      var size = filtered.size();
      return ee.List(ee.Algorithms.If(
        size.gt(0),
        [filtered.median()
          .set('year', year)
          .set('month', month)
          .set('n_scenes', size)
          .set('system:time_start', start.millis())],
        []
      ));
    });
  }).flatten()
);
print('Monthly composites:', monthlyCompositeCollection.size());

// ========== 5. AOI AREA ==========
var aoiAreaHa = ee.Number(
  ee.Image.constant(1).multiply(ee.Image.pixelArea()).rename('aoi_area')
    .reduceRegion({
      reducer: ee.Reducer.sum(),
      geometry: aoi,
      scale: 30,
      maxPixels: 1e13,
      tileScale: 16
    })
    .get('aoi_area')
).divide(10000);
print('AOI area (ha):', aoiAreaHa);

// ========== 6. MONTHLY VALID-AREA FRACTION AND SCENE COUNT ==========
var coverageCollection = monthlyCompositeCollection.map(function(img) {
  var validMask = img.select('NDWI').mask().gt(0).rename('valid');

  var validAreaHa = ee.Number(
    validMask.multiply(ee.Image.pixelArea()).rename('valid_area')
      .reduceRegion({
        reducer: ee.Reducer.sum(),
        geometry: aoi,
        scale: 30,
        maxPixels: 1e13,
        tileScale: 16
      })
      .get('valid_area')
  ).divide(10000);

  var validFraction = validAreaHa.divide(aoiAreaHa);
  var dateStr = ee.String(ee.Number(img.get('year')).format('%d'))
    .cat('-')
    .cat(ee.String(ee.Number(img.get('month')).format('%02d')));

  return ee.Feature(null, {
    'date': dateStr,
    'year': img.get('year'),
    'month': img.get('month'),
    'n_scenes': img.get('n_scenes'),
    'valid_area_ha': validAreaHa,
    'aoi_area_ha': aoiAreaHa,
    'valid_fraction': validFraction
  });
});

print('Coverage records:', coverageCollection.size());

Export.table.toDrive({
  collection: coverageCollection,
  description: 'RECTIFIED_monthly_coverage_seed' + SEED,
  fileFormat: 'CSV',
  folder: DRIVE_FOLDER
});
