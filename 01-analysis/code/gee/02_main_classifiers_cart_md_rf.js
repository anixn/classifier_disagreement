// ============================================================
// Rectified common-seed / common-split classifier assessment
// + monthly water-area export (Google Earth Engine JS)
//
// Classifiers: CART, MD, RF only. The final Naive Bayes model is
// Gaussian NB, implemented separately in:
//   03_gaussian_nb_monthly.js
//   04_gaussian_nb_sample_export.js
//   05_gaussian_nb_extra.js
// Outputs are copied locally to 01-analysis/data/.
//
// Protocol:
//   - 300 reference points (150 water, 150 non-water)
//   - class remapped so water = 0, non-water = 1 (as in original scripts)
//   - stratified 80/20 split AT POINT LEVEL with one common seed
//     (240 train points / 60 test points; 120/120 and 30/30 expected)
//   - all four classifiers are trained and tested on the SAME points
//   - training/test observations are point-month samples drawn from the
//     135 monthly median composites (2013-2024)
//   - RF internal seed is also fixed to the same value
//
// Outputs (Google Drive folder GEE_rectified):
//   RECTIFIED_point_split_seed<SEED>.csv
//   RECTIFIED_<CLF>_test_predictions_seed<SEED>.csv
//   RECTIFIED_<CLF>_metrics_seed<SEED>.csv
//   RECTIFIED_WA_<CLF>_seed<SEED>.csv
//
// Run note: if "ALL" times out or hits memory limits, set CLASSIFIERS
// to a single name (e.g. ['RF']) and run one classifier at a time.
// ============================================================

var SEED = 42;  // <-- one common seed; record this in Methods/Issue 12
var CLASSIFIERS = ['CART', 'MD', 'RF'];
var EXPORT_WATER_AREA = true;  // set false if only accuracy exports are needed
var DRIVE_FOLDER = 'GEE_rectified';

var AOI_ID = 'projects/ee-water-enc/assets/ward-ahm';
var POINTS_ID = 'projects/ee-anixmap/assets/ts_300';
var FEATURES = ['SR_B2', 'SR_B3', 'SR_B4', 'SR_B5', 'SR_B6', 'SR_B7', 'NDWI', 'MNDWI'];

var aoi = ee.FeatureCollection(AOI_ID);
var rawPoints = ee.FeatureCollection(POINTS_ID);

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
          .set('system:time_start', start.millis())],
        []
      ));
    });
  }).flatten()
);
print('Monthly composites:', monthlyCompositeCollection.size());

// ========== 5. POINTS: STABLE ID + CLASS REMAP (water=0, non-water=1) ==========
var nPoints = rawPoints.size();
var pointList = rawPoints.toList(nPoints);
var pointsWithId = ee.FeatureCollection(
  ee.List.sequence(0, nPoints.subtract(1)).map(function(i) {
    var f = ee.Feature(pointList.get(i));
    var original = ee.Number(f.get('class'));
    return f.set('pid', ee.Number(i).toInt())
            .set('class', ee.Number(1).subtract(original));  // 1->0 water, 0->1 non-water
  })
);
print('Training points loaded:', pointsWithId.size());

// ========== 6. COMMON STRATIFIED POINT-LEVEL SPLIT ==========
var pointsRandom = pointsWithId.randomColumn('rand', SEED);

function stratifiedSplitClass(points, classVal) {
  var cls = points.filter(ee.Filter.eq('class', classVal)).sort('rand');
  var n = cls.size();
  var nTrain = n.multiply(0.8).round().toInt();
  var list = cls.toList(n);
  var train = ee.FeatureCollection(list.slice(0, nTrain))
      .map(function(f) { return f.set('split', 'train'); });
  var test = ee.FeatureCollection(list.slice(nTrain))
      .map(function(f) { return f.set('split', 'test'); });
  return train.merge(test);
}
var pointsWithSplit = stratifiedSplitClass(pointsRandom, 0)
    .merge(stratifiedSplitClass(pointsRandom, 1));

var trainPoints = pointsWithSplit.filter(ee.Filter.eq('split', 'train'));
var testPoints = pointsWithSplit.filter(ee.Filter.eq('split', 'test'));

print('Train points:', trainPoints.size());
print('Test points:', testPoints.size());
print('Train water points:', trainPoints.filter(ee.Filter.eq('class', 0)).size());
print('Train non-water points:', trainPoints.filter(ee.Filter.eq('class', 1)).size());
print('Test water points:', testPoints.filter(ee.Filter.eq('class', 0)).size());
print('Test non-water points:', testPoints.filter(ee.Filter.eq('class', 1)).size());

Export.table.toDrive({
  collection: pointsWithSplit,
  description: 'RECTIFIED_point_split_seed' + SEED,
  fileFormat: 'CSV',
  folder: DRIVE_FOLDER
});

// ========== 7. SAMPLE POINT-MONTH OBSERVATIONS ==========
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
print('Total train samples:', trainSet.size());
print('Total test samples:', testSet.size());

// ========== 8. CLASSIFIER FACTORY ==========
function makeClassifier(name) {
  if (name === 'CART') {
    return ee.Classifier.smileCart({minLeafPopulation: 15});
  }
  if (name === 'MD') {
    return ee.Classifier.minimumDistance({metric: 'cosine', kNearest: 1});
  }
  if (name === 'RF') {
    return ee.Classifier.smileRandomForest({
      numberOfTrees: 100,
      minLeafPopulation: 15,
      seed: SEED
    });
  }
  throw new Error('Unknown classifier: ' + name);
}

// ========== 9. TRAIN, EVALUATE, EXPORT ==========
CLASSIFIERS.forEach(function(name) {
  var classifier = makeClassifier(name).train({
    features: trainSet,
    classProperty: 'class',
    inputProperties: FEATURES
  });

  var testClassified = testSet.classify(classifier);
  var cm = testClassified.errorMatrix('class', 'classification', [0, 1]);

  print('===== ' + name + ' =====');
  print('OA:', cm.accuracy());
  print('Kappa:', cm.kappa());
  print('CM (row0=water, row1=non-water):', cm);
  print('Producer accuracy:', cm.producersAccuracy());
  print('Consumer accuracy:', cm.consumersAccuracy());
  print('F-score:', cm.fscore());

  var metrics = ee.Feature(null, {
    classifier: name,
    seed: SEED,
    train_points: trainPoints.size(),
    test_points: testPoints.size(),
    train_samples: trainSet.size(),
    test_samples: testSet.size(),
    OA: cm.accuracy(),
    Kappa: cm.kappa()
  });

  Export.table.toDrive({
    collection: testClassified.select(['pid', 'class', 'classification', 'year', 'month']),
    description: 'RECTIFIED_' + name + '_test_predictions_seed' + SEED,
    fileFormat: 'CSV',
    folder: DRIVE_FOLDER
  });

  Export.table.toDrive({
    collection: ee.FeatureCollection([metrics]),
    description: 'RECTIFIED_' + name + '_metrics_seed' + SEED,
    fileFormat: 'CSV',
    folder: DRIVE_FOLDER
  });

  if (EXPORT_WATER_AREA) {
    var classifiedImages = monthlyCompositeCollection.map(function(img) {
      return img.classify(classifier).rename('classification')
        .set('year', img.get('year'))
        .set('month', img.get('month'))
        .set('system:time_start', img.get('system:time_start'))
        .clip(aoi);
    });

    var areaTimeSeries = classifiedImages.map(function(img) {
      var waterMask = img.select('classification').eq(0);
      var area = waterMask.multiply(ee.Image.pixelArea()).reduceRegion({
        reducer: ee.Reducer.sum(),
        geometry: aoi,
        scale: 30,
        maxPixels: 1e13,
        tileScale: 16
      });
      var waterArea = ee.Number(area.get('classification')).divide(10000).round();
      var dateStr = ee.String(ee.Number(img.get('year')).format('%d'))
        .cat('-')
        .cat(ee.String(ee.Number(img.get('month')).format('%02d')));
      return ee.Feature(null, {
        'date': dateStr,
        'year': img.get('year'),
        'month': img.get('month'),
        'waterArea': waterArea,
        'system:time_start': img.get('system:time_start')
      });
    });

    Export.table.toDrive({
      collection: areaTimeSeries,
      description: 'RECTIFIED_WA_' + name + '_seed' + SEED,
      fileFormat: 'CSV',
      folder: DRIVE_FOLDER
    });
  }
});
