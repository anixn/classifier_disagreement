import ee, numpy as np, rasterio, json
from rasterio.io import MemoryFile

ee.Initialize(project="ee-water-enc")
local = r"D:\OneDrive\Desktop\Manuscripts\202503_Classifier_Disagreement\01-analysis\data\Spatial Data\Diagnostics Files\Landsat_2020_08_UNMASKED.tif"
with rasterio.open(local) as src:
    H, W = src.height, src.width
    tr = src.transform
    crs = src.crs.to_string()
    print("grid", H, W, repr(tr), crs)

aoi = ee.FeatureCollection("projects/ee-water-enc/assets/ward-ahm")
landsat = (
    ee.ImageCollection("LANDSAT/LC08/C02/T1_L2")
    .filterBounds(aoi)
    .filterDate("2020-08-01", "2020-09-01")
    .filterMetadata("CLOUD_COVER", "less_than", 70)
)

def mask_clouds(image):
    qa = image.select("QA_PIXEL")
    return image.updateMask(qa.bitwiseAnd(1 << 3).eq(0).And(qa.bitwiseAnd(1 << 4).eq(0)))

def add_indices(image):
    ndwi = image.normalizedDifference(["SR_B3", "SR_B5"]).rename("NDWI")
    mndwi = image.normalizedDifference(["SR_B3", "SR_B6"]).rename("MNDWI")
    return image.addBands([ndwi, mndwi])

comp = landsat.map(mask_clouds).map(add_indices).median()
bands = ["SR_B2", "SR_B3", "SR_B4", "SR_B5", "SR_B6", "SR_B7", "NDWI", "MNDWI"]
grid = {
    "dimensions": {"width": W, "height": H},
    "affineTransform": {
        "scaleX": tr.a, "shearX": tr.b, "translateX": tr.c,
        "shearY": tr.d, "scaleY": tr.e, "translateY": tr.f,
    },
    "crsCode": crs,
}
chunks = []
for grp in [bands[:4], bands[4:]]:
    img = comp.select(grp).toFloat()
    data = ee.data.computePixels({"expression": img, "fileFormat": "GEO_TIFF", "grid": grid})
    with MemoryFile(data) as mem:
        with mem.open() as r:
            a = r.read()
    print(grp, a.shape, a.dtype)
    chunks.append(a)
arr = np.concatenate(chunks, axis=0)
print("valid pixels", np.isfinite(arr).all(0).sum(), "of", H * W)
np.save(r"C:\Users\deshm\AppData\Local\Temp\opencode\aug2020_masked.npy", arr)
json.dump({"transform": list(tr)[:6], "crs": crs, "height": H, "width": W},
          open(r"C:\Users\deshm\AppData\Local\Temp\opencode\aug2020_masked_meta.json", "w"))
print("saved", arr.shape)
