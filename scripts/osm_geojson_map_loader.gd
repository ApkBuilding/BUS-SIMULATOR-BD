extends Node3D
class_name OSMGeoJSONMapLoader
## Loads prepared GeoJSON LineString road features; see docs/REAL_MAP_PIPELINE.md.

@export_file("*.json") var geojson_path := "res://data/bangladesh_roads.geojson"
@export var coordinate_origin_lat := 23.8103
@export var coordinate_origin_lon := 90.4125
@export var world_scale := 1.0
@export var road_width := 5.0

func _ready() -> void:
	if not FileAccess.file_exists(geojson_path):
		push_warning("OSM GeoJSON not installed. See docs/REAL_MAP_PIPELINE.md.")
		return
	var file := FileAccess.open(geojson_path, FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY or not data.has("features"):
		push_warning("Invalid GeoJSON FeatureCollection.")
		return
	var count := 0
	for feature in data.features:
		var geometry = feature.get("geometry", {})
		if geometry.get("type", "") == "LineString":
			_add_road_line(geometry.get("coordinates", []))
			count += 1
	print("Loaded ", count, " OSM road features. Check data attribution and coverage.")

func _geo_to_world(coord: Array) -> Vector3:
	var lon := float(coord[0])
	var lat := float(coord[1])
	var x := deg_to_rad(lon - coordinate_origin_lon) * 6371000.0 * cos(deg_to_rad(coordinate_origin_lat))
	var z := -deg_to_rad(lat - coordinate_origin_lat) * 6371000.0
	return Vector3(x, 0.0, z) * world_scale

func _add_road_line(coords: Array) -> void:
	if coords.size() < 2:
		return
	for i in range(coords.size() - 1):
		var a := _geo_to_world(coords[i])
		var b := _geo_to_world(coords[i + 1])
		var length := a.distance_to(b)
		if length < 0.5:
			continue
		var road := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(road_width, 0.12, length)
		road.mesh = mesh
		road.position = (a + b) * 0.5
		road.rotation.y = atan2(-(b.x - a.x), -(b.z - a.z))
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.13, 0.14, 0.15)
		road.material_override = mat
		add_child(road)
