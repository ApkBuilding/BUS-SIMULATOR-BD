extends Node3D
class_name TrafficManager

@export_range(0, 20) var vehicle_count := 5
@export var road_half_width := 4.0
@export var route_length := 140.0
var vehicles: Array[Node3D] = []

func _ready() -> void:
	for i in range(vehicle_count):
		_spawn_vehicle(i)

func _spawn_vehicle(index: int) -> void:
	var vehicle := CharacterBody3D.new()
	vehicle.name = "TrafficVehicle_%02d" % index
	vehicle.set_script(load("res://scripts/traffic_vehicle.gd"))
	vehicle.set("cruise_speed", 5.5 + float(index % 4) * 1.3)
	vehicle.set("route_length", route_length)
	vehicle.position = Vector3(-road_half_width if index % 2 == 0 else road_half_width, 0.9, -float(index) * 24.0 - 15.0)
	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.8, 1.5, 4.0)
	body.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = [Color(0.12, 0.28, 0.72), Color(0.78, 0.72, 0.18), Color(0.72, 0.72, 0.72)][index % 3]
	body.material_override = material
	vehicle.add_child(body)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 1.5, 4.0)
	collision.shape = shape
	vehicle.add_child(collision)
	add_child(vehicle)
	vehicles.append(vehicle)
