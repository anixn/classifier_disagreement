// ============================================================
// Issue 13: Gaussian Naive Bayes monthly water-area series (signed continuous features)
// This is the final NB model (the old smileNaiveBayes implementation is not used).
// Parameters estimated in Python (sklearn GaussianNB) from
// RECTIFIED_NB_point_month_samples_seed42.csv train split (seed 42, 28,376 rows).
// Threshold = 70%; this series is also the threshold-70 NB sensitivity series.
// Exports to Drive folder GEE_rectified (copy locally to 01-analysis/data/):
//   RECTIFIED_WA_NB_seed42.csv
// ============================================================

var DRIVE_FOLDER = 'GEE_rectified';
var AOI_ID = 'projects/ee-water-enc/assets/ward-ahm';
var FEATURES = ['SR_B2', 'SR_B3', 'SR_B4', 'SR_B5', 'SR_B6', 'SR_B7', 'NDWI', 'MNDWI'];

// Training-set parameters (class 0 = water, class 1 = non-water)
var PRIOR_WATER = 0.4888285875387652;
var PRIOR_NONWATER = 0.5111714124612349;
var MU_WATER = [8949.904873477039, 10038.885552591739, 9675.35375964242, 10410.306971379136,
                9446.960637300843, 8911.589539326653, -0.010469025568527954, 0.03684024632590095];
var MU_NONWATER = [10038.74060668735, 11567.42578421234, 12118.25201654602, 16716.80510168907,
                   16061.081075491209, 14049.695243019649, -0.17948387958538403, -0.16071751927651823];
var VAR_WATER = [533669.182084157, 1053759.94831112, 1456531.58979599, 5342566.245503179,
                 4173170.9319780176, 2725804.898727641, 0.01904516240342399, 0.018587374392869713];
var VAR_NONWATER = [1009181.6964007106, 1453770.4955095719, 2609520.8257851307, 4268426.829267997,
                    4095072.353234385, 4061674.8200676725, 0.019495190390823824, 0.017110330550419744];

var aoi = ee.FeatureCollection(AOI_ID);

var landsat8 = ee.ImageCollection('LANDSAT/LC08/C02/T1_L2')
    .filterBounds(aoi)
    .filterDate('2013-01-01', '2024-12-31')
    .filterMetadata('CLOUD_COVER', 'less_than', 70);
print('Total images:', landsat8.size());

function maskClouds(image) {
  var qa = image.select('QA_PIXEL');
  var cloudBitMask = 1 << 3;
  var cloudShadowBitMask = 1 << 4;
  var mask = qa.bitwiseAnd(cloudBitMask).eq(0)
               .and(qa.bitwiseAnd(cloudShadowBitMask).eq(0));
  return image.updateMask(mask);
}
var masked = landsat8.map(maskClouds);

function addIndices(image) {
  var ndwi = image.normalizedDifference(['SR_B3', 'SR_B5']).rename('NDWI');
  var mndwi = image.normalizedDifference(['SR_B3', 'SR_B6']).rename('MNDWI');
  return image.addBands([ndwi, mndwi]);
}
var withIndices = masked.map(addIndices);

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
        [filtered.median().set('year', year).set('month', month).set('system:time_start', start.millis())],
        []
      ));
    });
  }).flatten()
);
print('Monthly composites:', monthlyCompositeCollection.size());

function gaussianLogLik(img, mu, vari) {
  var ll = ee.Image.constant(0).rename('ll');
  for (var i = 0; i < FEATURES.length; i++) {
    var x = img.select(FEATURES[i]);
    var term = x.subtract(mu[i]).pow(2).divide(vari[i])
      .add(Math.log(2 * Math.PI * vari[i]))
      .multiply(-0.5).rename('ll');
    ll = ll.add(term);
  }
  return ll.rename('ll');
}

var waterAreaSeries = monthlyCompositeCollection.map(function(img) {
  var lw = gaussianLogLik(img, MU_WATER, VAR_WATER).add(Math.log(PRIOR_WATER)).rename('lw');
  var ln = gaussianLogLik(img, MU_NONWATER, VAR_NONWATER).add(Math.log(PRIOR_NONWATER)).rename('ln');
  var waterMask = lw.gt(ln).rename('water').clip(aoi);
  var area = waterMask.multiply(ee.Image.pixelArea()).rename('water_area').reduceRegion({
    reducer: ee.Reducer.sum(),
    geometry: aoi,
    scale: 30,
    maxPixels: 1e13,
    tileScale: 16
  }).get('water_area');
  return ee.Feature(null, {
    'year': img.get('year'),
    'month': img.get('month'),
    'waterArea': ee.Number(area).divide(10000).round()
  });
});

Export.table.toDrive({
  collection: waterAreaSeries,
  description: 'RECTIFIED_WA_NB_seed42',
  fileFormat: 'CSV',
  folder: DRIVE_FOLDER
});
