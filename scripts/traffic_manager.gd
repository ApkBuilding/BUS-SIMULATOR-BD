extends Node3D
class_name TrafficManager

@export_range(0, 60) var vehicle_count := 24
@export var road_half_width := 4.0
@export var route_length := 180.0
@export var spawn_spacing := 13.0
var vehicles: Array[Node3D] = []
var rng := RandomNumberGenerator.new()

const VEHICLE_TYPES := [
	{"name":"CNG Auto","size":Vector3(1.55,1.55,2.6),"speed":5.0,"color":Color(0.12,0.62,0.28),"kind":"auto"},
	{"name":"Rickshaw","size":Vector3(1.3,1.45,2.0),"speed":2.8,"color":Color(0.85,0.25,0.12),"kind":"rickshaw"},
	{"name":"Motorcycle","size":Vector3(0.8,1.2,2.0),"speed":8.0,"color":Color(0.12,0.12,0.14),"kind":"bike"},
	{"name":"Private Car","size":Vector3(1.8,1.45,4.0),"speed":7.5,"color":Color(0.15,0.35,0.8),"kind":"car"},
	{"name":"Pickup","size":Vector3(1.9,1.8,4.5),"speed":6.0,"color":Color(0.75,0.72,0.62),"kind":"pickup"},
	{"name":"Truck","size":Vector3(2.3,2.8,7.0),"speed":4.8,"color":Color(0.72,0.35,0.12),"kind":"truck"},
	{"name":"Local Bus","size":Vector3(2.4,3.3,8.0),"speed":5.5,"color":Color(0.08,0.48,0.72),"kind":"bus"},
	{"name":"Coach Bus","size":Vector3(2.45,3.5,10.0),"speed":6.4,"color":Color(0.9,0.82,0.12),"kind":"coach"}
]

func _ready() -> void:
	rng.randomize()
	for i in range(vehicle_count):
		_spawn_vehicle(i)

func _spawn_vehicle(index: int) -> void:
	var data: Dictionary = VEHICLE_TYPES[rng.randi_range(0, VEHICLE_TYPES.size() - 1)]
	var vehicle := CharacterBody3D.new()
	vehicle.name = "Traffic_" + str(data.name).replace(" ", "_") + "_" + str(index)
	vehicle.set_script(load("res://scripts/traffic_vehicle.gd"))
	var direction := -1.0 if index % 2 == 0 else 1.0
	vehicle.set("cruise_speed", float(data.speed) * rng.randf_range(0.85, 1.15))
	vehicle.set("route_length", route_length)
	vehicle.set("vehicle_kind", str(data.kind))
	vehicle.set("travel_direction", direction)
	var lane := -road_half_width if direction < 0.0 else road_half_width
	vehicle.position = Vector3(lane, float(data.size.y) * 0.5, -float(index) * spawn_spacing - 18.0)
	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = data.size
	body.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = data.color
	material.roughness = 0.82
	body.material_override = material
	vehicle.add_child(body)
	var wheel_material := StandardMaterial3D.new()
	wheel_material.albedo_color = Color(0.025, 0.025, 0.03)
	for side in [-1.0, 1.0]:
		for z in [-float(data.size.z) * 0.32, float(data.size.z) * 0.32]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.22
			wheel_mesh.bottom_radius = 0.22
			wheel_mesh.height = 0.12
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(side * float(data.size.x) * 0.52, -float(data.size.y) * 0.34, z)
			wheel.material_override = wheel_material
			vehicle.add_child(wheel)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = data.size
	collision.shape = shape
	vehicle.add_child(collision)
	add_child(vehicle)
	vehicles.append(vehicle)
