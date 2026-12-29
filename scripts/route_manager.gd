extends Node
class_name RouteManager

signal route_selected(from_district: String, to_district: String)

var districts: Array[String] = []
var current_from := "Dhaka"
var current_to := "Chattogram"

func _ready() -> void:
    var file := FileAccess.open("res://data/bangladesh_districts.json", FileAccess.READ)
    if file == null:
        push_warning("Bangladesh district data file could not be opened.")
        return
    var parsed = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        push_warning("District data JSON is invalid.")
        return
    for division in parsed.get("divisions", []):
        for district in division.get("districts", []):
            districts.append(str(district))

func select_route(from_name: String, to_name: String) -> bool:
    if not districts.has(from_name) or not districts.has(to_name) or from_name == to_name:
        return false
    current_from = from_name
    current_to = to_name
    route_selected.emit(current_from, current_to)
    return true
