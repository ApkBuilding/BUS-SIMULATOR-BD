extends Node
class_name MapCatalog

signal map_selected(map_id: String, display_name: String)
const MAPS := [
	{"id":"dhaka_chattogram","name":"Dhaka — Chattogram","division":"Dhaka / Chattogram","status":"prototype"},
	{"id":"dhaka_sylhet","name":"Dhaka — Sylhet","division":"Dhaka / Sylhet","status":"prototype"},
	{"id":"dhaka_khulna","name":"Dhaka — Khulna","division":"Dhaka / Khulna","status":"prototype"},
	{"id":"dhaka_rajshahi","name":"Dhaka — Rajshahi","division":"Dhaka / Rajshahi","status":"prototype"},
	{"id":"dhaka_rangpur","name":"Dhaka — Rangpur","division":"Dhaka / Rangpur","status":"prototype"},
	{"id":"dhaka_barishal","name":"Dhaka — Barishal","division":"Dhaka / Barishal","status":"prototype"},
	{"id":"dhaka_mymensingh","name":"Dhaka — Mymensingh","division":"Dhaka / Mymensingh","status":"prototype"}
]
var selected_map_id := "dhaka_chattogram"

func select_map(map_id: String) -> bool:
	for entry in MAPS:
		if str(entry.id) == map_id:
			selected_map_id = map_id
			map_selected.emit(map_id, str(entry.name))
			return true
	return false

func get_maps() -> Array:
	return MAPS.duplicate(true)
