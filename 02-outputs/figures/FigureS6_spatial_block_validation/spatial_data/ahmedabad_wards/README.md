# Ahmedabad ward boundaries (DataMeet)

Source: DataMeet Municipal Spatial Data, Ahmedabad `Wards.geojson`
https://github.com/datameet/Municipal_Spatial_Data/blob/master/Ahmedabad/Wards.geojson
(downloaded 20 December 2026)

License: DataMeet community data, shared under CC BY 4.0 unless stated otherwise
(https://github.com/datameet/Municipal_Spatial_Data). Attribution:
"Ahmedabad Municipal Spatial Data by DataMeet India community (CC BY 4.0)".

Files:
- `Ahmedabad_Wards_DataMeet.geojson` — original download (48 ward polygons, EPSG:4326)
- `Ahmedabad_Wards_DataMeet.shp` (+ `.shx`, `.dbf`, `.prj`, `.cpg`) — shapefile
  converted from the GeoJSON with geopandas (EPSG:4326)

Attributes:
- `Name` — ward number and ward name, e.g. `01 GOTA`, `04 SABARMATI`, `29 JAMALPUR`
  (48 wards; names cleaned to title case for plotting in the R script)

Extent: longitude 72.4493--72.7015 E, latitude 22.9139--23.1405 N.

Note: the existing `archive/01-analysis_old/data/Spatial Data/Study_Area_Shp/Ward_Ahm.shp`
in this project is a single dissolved boundary polygon (one feature, `Name = 1`),
not ward-level polygons, so it could not provide named wards.
