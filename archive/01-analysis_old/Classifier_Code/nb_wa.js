// table: projects/ee-water-enc/assets/ward-ahm
// table2: projects/ee-anixmap/assets/ts_300

var aoi = table;

// ========== 1. LOAD LANDSAT 8 (full period, with cloud filter) ==========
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

// ========== 4. TRAINING MEDIAN FROM 2015–2018 (lean) ==========
var trainMedian = withIndices.filterDate('2013-01-01', '2024-12-31')
                             .median()
                             .clip(aoi);

// ========== 5. LOAD 500 TRAINING POINTS (and remap if needed) ==========
var rawPoints = table2;
// If your points have water=1, land=0, remap to water=0, land=1 (as this script expects)
var trainingPoints = rawPoints.map(function(f) {
  var original = ee.Number(f.get('class'));
  var newClass = ee.Number(1).subtract(original); // 1->0, 0->1
  return f.set('class', newClass);
});
// If your points already have water=0, comment out the remap and use rawPoints directly.
print('Training points loaded:', trainingPoints.size());

// ========== 6. SAMPLE TRAINING DATA (CORRECT PARAMETERS) ==========
var trainingData = trainMedian
    .select(['SR_B2', 'SR_B3', 'SR_B4', 'SR_B5', 'SR_B6', 'SR_B7', 'NDWI', 'MNDWI'])
    .sampleRegions({
      collection: trainingPoints,
      properties: ['class'],
      scale: 30,
      tileScale: 16,        // helps with memory
      geometries: true      // keep point geometries
    });

print('Sampled training data:', trainingData);

// ========== 7. TRAIN CLASSIFIER ==========
var training = trainingData.randomColumn('random', 777);
var trainSet = training.filter(ee.Filter.lt('random', 0.8));
var testSet = training.filter(ee.Filter.gte('random', 0.8));

var classifier = ee.Classifier.smileNaiveBayes({
  lambda: 0.000001   // Laplace smoothing to avoid zero probabilities
}).train({
  features: trainSet,
  classProperty: 'class',
  inputProperties: ['SR_B2', 'SR_B3', 'SR_B4', 'SR_B5', 'SR_B6', 'SR_B7', 'NDWI', 'MNDWI']
});


// ========== 8. ACCURACY ==========
var testClassified = testSet.classify(classifier);
var confMatrix = testClassified.errorMatrix('class', 'classification');
print('Overall Accuracy:', confMatrix.accuracy());
print('Kappa:', confMatrix.kappa());
print('Confusion Matrix:', confMatrix);

// ========== 9. MONTHLY COMPOSITES (full 2013–2024) ==========
var startYear = 2013;
var endYear = 2024;
var years = ee.List.sequence(startYear, endYear);

function createMonthlyComposites(years) {
  return ee.ImageCollection(
    years.map(function(year) {
      var months = ee.List.sequence(1, 12);
      return months.map(function(month) {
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
}
var monthlyCompositeCollection = createMonthlyComposites(years);
print('Monthly composites:', monthlyCompositeCollection);

// ========== 10. CLASSIFY EACH MONTH ==========
var classifiedImages = monthlyCompositeCollection.map(function(img) {
  var classImg = img.classify(classifier).rename('classification');
  return classImg
    .set('year', img.get('year'))
    .set('month', img.get('month'))
    .set('system:time_start', img.get('system:time_start'));
}).map(function(img) {
  return img.clip(aoi);
});

// ========== 11. WATER AREA (water = 0 in this script) ==========
var areaTimeSeries = classifiedImages.map(function(img) {
  var waterMask = img.select('classification').eq(0);
  var area = waterMask.multiply(ee.Image.pixelArea()).reduceRegion({
    reducer: ee.Reducer.sum(),
    geometry: aoi,
    scale: 30,
    maxPixels: 1e13,
    tileScale: 16
  });
  var waterArea = ee.Number(area.get('classification'))
    .divide(10000)
    .round();
  return img.set('waterArea', waterArea);
});

// ========== 12. EXPORT FEATURES ==========
var featureCollection = areaTimeSeries.map(function(img) {
  var year = img.get('year');
  var month = img.get('month');
  var dateStr = ee.String(ee.Number(year).format('%d'))
                  .cat('-')
                  .cat(ee.String(ee.Number(month).format('%02d')));
  return ee.Feature(null, {
    'date': dateStr,
    'year': year,
    'month': month,
    'waterArea': img.get('waterArea'),
    'system:time_start': img.get('system:time_start')
  });
});

// ========== 13. CHART ==========
var chart = ui.Chart.feature.byFeature({
  features: featureCollection.sort('system:time_start'),
  xProperty: 'date',
  yProperties: 'waterArea'
}).setOptions({
  title: 'Monthly Water Area Time Series (2013–2024)',
  hAxis: {title: 'Date'},
  vAxis: {title: 'Water Area (hectares)'},
  lineWidth: 1,
  pointSize: 3
});
print(chart);

// ========== 14. EXPORT ==========
Export.table.toDrive({
  collection: featureCollection,
  description: 'WS_NB_Monthly_2013_2024_500pts',
  fileFormat: 'CSV'
});
