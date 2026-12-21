// ============================================================
// Issue 31: cloud-cover threshold sensitivity
// Change CLOUD_THRESHOLD to 50, 60, 70, 80, 90 and run once per threshold.
// CART, MD and RF only; Gaussian NB threshold sensitivity is exported by
// 05_gaussian_nb_extra.js (50, 60, 80, 90) and 03_gaussian_nb_monthly.js (70).
// Exports to Drive folder GEE_rectified (copy locally to 01-analysis/data/):
//   RECTIFIED_CS_<threshold>_WA_<CLF>_seed42.csv
//   RECTIFIED_CS_<threshold>_metrics_<CLF>_seed42.csv
//   RECTIFIED_CS_<threshold>_coverage_seed42.csv
// ============================================================

var CLOUD_THRESHOLD = 50;  // <-- change to 50, 60, 70, 80 or 90
var SEED = 42;
var DRIVE_FOLDER = 'GEE_rectified';
var AOI_ID = 'projects/ee-water-enc/assets/ward-ahm';
var POINTS_ID = 'projects/ee-anixmap/assets/ts_300';
var FEATURES = ['SR_B2', 'SR_B3', 'SR_B4', 'SR_B5', 'SR_B6', 'SR_B7', 'NDWI', 'MNDWI'];

var aoi = ee.FeatureCollection(AOI_ID);
var rawPoints = ee.FeatureCollection(POINTS_ID);

// ---------- Landsat 8 prep with selected cloud threshold ----------
var landsat8 = ee.ImageCollection('LANDSAT/LC08/C02/T1_L2')
    .filterBounds(aoi)
    .filterDate('2013-01-01', '2024-12-31')
    .filterMetadata('CLOUD_COVER', 'less_than', CLOUD_THRESHOLD);
print('Threshold:', CLOUD_THRESHOLD, ' Total images:', landsat8.size());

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
        [filtered.median().set('year', year).set('month', month)
          .set('n_scenes', size).set('system:time_start', start.millis())],
        []
      ));
    });
  }).flatten()
);
print('Monthly composites:', monthlyCompositeCollection.size());

// ---------- points + common seed-42 split ----------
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

// ---------- point-month samples ----------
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
var trainSet = allSamples.filter(ee.Filter.eq('split', 'train'));
var testSet = allSamples.filter(ee.Filter.eq('split', 'test'));
print('Train samples:', trainSet.size(), 'Test samples:', testSet.size());

function makeClassifier(name) {
  if (name === 'CART') return ee.Classifier.smileCart({minLeafPopulation: 15});
  if (name === 'MD') return ee.Classifier.minimumDistance({metric: 'cosine', kNearest: 1});
  if (name === 'RF') return ee.Classifier.smileRandomForest({numberOfTrees: 100, minLeafPopulation: 15, seed: SEED});
  throw new Error('Unknown classifier: ' + name);
}

// ---------- coverage export ----------
var aoiAreaHa = ee.Number(
  ee.Image.constant(1).multiply(ee.Image.pixelArea()).rename('aoi_area')
    .reduceRegion({reducer: ee.Reducer.sum(), geometry: aoi, scale: 30, maxPixels: 1e13, tileScale: 16})
    .get('aoi_area')
).divide(10000);

var coverage = monthlyCompositeCollection.map(function(img) {
  var validMask = img.select('NDWI').mask().gt(0).rename('valid');
  var validAreaHa = ee.Number(
    validMask.multiply(ee.Image.pixelArea()).rename('valid_area')
      .reduceRegion({reducer: ee.Reducer.sum(), geometry: aoi, scale: 30, maxPixels: 1e13, tileScale: 16})
      .get('valid_area')
  ).divide(10000);
  return ee.Feature(null, {
    'year': img.get('year'),
    'month': img.get('month'),
    'n_scenes': img.get('n_scenes'),
    'valid_fraction': validAreaHa.divide(aoiAreaHa)
  });
});
Export.table.toDrive({
  collection: coverage,
  description: 'RECTIFIED_CS_' + CLOUD_THRESHOLD + '_coverage_seed42',
  fileFormat: 'CSV',
  folder: DRIVE_FOLDER
});

// ---------- train, evaluate and export monthly water area ----------
['CART', 'MD', 'RF'].forEach(function(name) {
  var classifier = makeClassifier(name).train({
    features: trainSet,
    classProperty: 'class',
    inputProperties: FEATURES
  });

  var testClassified = testSet.classify(classifier);
  var cm = testClassified.errorMatrix('class', 'classification', [0, 1]);
  var metrics = ee.Feature(null, {
    'classifier': name,
    'threshold': CLOUD_THRESHOLD,
    'seed': SEED,
    'test_samples': testSet.size(),
    'OA': cm.accuracy(),
    'Kappa': cm.kappa()
  });
  Export.table.toDrive({
    collection: ee.FeatureCollection([metrics]),
    description: 'RECTIFIED_CS_' + CLOUD_THRESHOLD + '_metrics_' + name + '_seed42',
    fileFormat: 'CSV',
    folder: DRIVE_FOLDER
  });

  var classifiedCollection = monthlyCompositeCollection.map(function(img) {
    return img.classify(classifier).rename('classification')
      .set('year', img.get('year'))
      .set('month', img.get('month'))
      .set('system:time_start', img.get('system:time_start'))
      .clip(aoi);
  });

  var areaSeries = classifiedCollection.map(function(img) {
    var area = img.select('classification').eq(0).multiply(ee.Image.pixelArea()).reduceRegion({
      reducer: ee.Reducer.sum(),
      geometry: aoi,
      scale: 30,
      maxPixels: 1e13,
      tileScale: 16
    }).get('classification');
    return ee.Feature(null, {
      'year': img.get('year'),
      'month': img.get('month'),
      'waterArea': ee.Number(area).divide(10000).round()
    });
  });

  Export.table.toDrive({
    collection: areaSeries,
    description: 'RECTIFIED_CS_' + CLOUD_THRESHOLD + '_WA_' + name + '_seed42',
    fileFormat: 'CSV',
    folder: DRIVE_FOLDER
  });
});
