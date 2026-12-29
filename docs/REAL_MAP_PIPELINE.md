# Real Bangladesh map data pipeline

The repository does not yet contain a complete, verified national 3D map. The map loader accepts a GeoJSON FeatureCollection with road LineString features.

## Data acquisition and licensing
1. Obtain Bangladesh OpenStreetMap extracts from a reputable provider such as Geofabrik, or use an appropriate Overpass workflow.
2. Check current OSM attribution and ODbL requirements. Keep source, date, licence and attribution with every distributed dataset.
3. Filter roads, bridges and ferry routes for Bangladesh; preserve geographic coordinates.
4. Convert selected road geometry to GeoJSON LineStrings in WGS84 (longitude, latitude), then place the file at `data/bangladesh_roads.geojson`.
5. Simplify geometry and split it into regional tiles before shipping; a full-country unsimplified GeoJSON may exceed mobile memory limits.
6. Add terrain, rivers, district boundaries, settlements, bridges and ferry terminals from separately licensed layers.

## Current loader
Attach `scripts/osm_geojson_map_loader.gd` to a Node3D and set its GeoJSON path. Its local projection is a prototype. Production navigation needs a proper projected CRS and a routable graph with road restrictions.

## Required validation
- Verify coverage and connectivity across all 64 districts.
- Add bridges, ferry links, one-way rules and road classes.
- Generate collision meshes, LODs and streaming map tiles.
- Validate road alignment and district boundaries.
- Add district POIs, terminals and route tests on target Android devices.
