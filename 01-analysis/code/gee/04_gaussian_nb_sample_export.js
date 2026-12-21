// ============================================================
// Issue 13: export point-month feature samples for the Gaussian Naive Bayes fit
// Same seed-42 split and monthly composites as 02_main_classifiers_cart_md_rf.js.
// Exports to Drive folder GEE_rectified (copy locally to 01-analysis/data/):
//   RECTIFIED_NB_point_month_samples_seed42.csv
// Columns: pid, class, split, year, month, 8 spectral features
// ============================================================

var SEED = 42;
var DRIVE_FOLDER = 'GEE_rectified';
var AOI_ID = 'projects/ee-water-enc/assets/ward-ahm';
var POINTS_ID = 'projects/ee-anixmap/assets/ts_300';
var FEATURES = ['SR_B2', 'SR_B3', 'SR_B4', 'SR_B5', 'SR_B6', 'SR_B7', 'NDWI', 'MNDWI'];

var aoi = ee.FeatureCollection(AOI_ID);
var rawPoints = ee.FeatureCollection(POINTS_ID);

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

var nPoints = rawPoints.size();
var pointList = rawPoints.toList(nPoints);
var pointsWithId = ee.FeatureCollection(
  ee.List.sequence(0, nPoints.subtract(1)).map(function(i) {
    var f = ee.Feature(pointList.get(i));
    var original = ee.Number(f.get('class'));
    return f.set('pid', ee.Number(i).toInt())
            .set('class', ee.Number(1).subtract(original));
  })
);
var pointsRandom = pointsWithId.randomColumn('rand', SEED);
function stratifiedSplitClass(points, classVal) {
  var cls = points.filter(ee.Filter.eq('class', classVal)).sort('rand');
  var n = cls.size();
  var nTrain = n.multiply(0.8).round().toInt();
  var list = cls.toList(n);
  var train = ee.FeatureCollection(list.slice(0, nTrain)).map(function(f) { return f.set('split', 'train'); });
  var test = ee.FeatureCollection(list.slice(nTrain)).map(function(f) { return f.set('split', 'test'); });
  return train.merge(test);
}
var pointsWithSplit = stratifiedSplitClass(pointsRandom, 0)
    .merge(stratifiedSplitClass(pointsRandom, 1));

var allSamples = monthlyCompositeCollection.map(function(img) {
  var samples = img.select(FEATURES).sampleRegions({
    collection: pointsWithSplit,
    properties: ['pid', 'class', 'split'],
    scale: 30,
    tileScale: 16,
    geometries: false
  });
  return samples.map(function(f) {
    return f.set('year', img.get('year')).set('month', img.get('month'));
  });
}).flatten().filter(ee.Filter.notNull(FEATURES));
print('Exported point-month samples:', allSamples.size());

Export.table.toDrive({
  collection: allSamples,
  description: 'RECTIFIED_NB_point_month_samples_seed42',
  fileFormat: 'CSV',
  folder: DRIVE_FOLDER
});
