extends Node
class_name GarageManager

signal bus_configuration_changed(configuration: Dictionary)

var owned_buses: Array[Dictionary] = [
	{"id": "bd_coach_01", "name": "BD Highway Coach", "paint": Color(0.82, 0.12, 0.08), "unlocked": true}
]
var selected_bus_id := "bd_coach_01"
var selected_paint := Color(0.82, 0.12, 0.08)

func select_bus(bus_id: String) -> bool:
	for bus in owned_buses:
		if str(bus.get("id", "")) == bus_id and bool(bus.get("unlocked", false)):
			selected_bus_id = bus_id
			bus_configuration_changed.emit(get_configuration())
			return true
	return false

func set_paint(color: Color) -> void:
	selected_paint = color
	bus_configuration_changed.emit(get_configuration())

func get_configuration() -> Dictionary:
	return {"bus_id": selected_bus_id, "paint": selected_paint}

func apply_to_bus(bus: Node3D) -> void:
	if bus == null:
		return
	var body := bus.get_node_or_null("Body") as MeshInstance3D
	if body:
		var material := StandardMaterial3D.new()
		material.albedo_color = selected_paint
		material.metallic = 0.18
		material.roughness = 0.42
		body.material_override = material
