extends Node3D
class_name TrafficSignal

@export var green_seconds := 18.0
@export var yellow_seconds := 3.0
@export var red_seconds := 18.0
var phase_time := 0.0
var phase := 0
var is_red := false
var lamps: Array[MeshInstance3D] = []

func _ready() -> void:
	add_to_group("traffic_signals")
	_build_signal()
	_update_lamps()

func _process(delta: float) -> void:
	phase_time += delta
	var duration := green_seconds if phase == 0 else (yellow_seconds if phase == 1 else red_seconds)
	if phase_time >= duration:
		phase_time = 0.0
		phase = (phase + 1) % 3
		_update_lamps()

func _build_signal() -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.10
	pole_mesh.bottom_radius = 0.13
	pole_mesh.height = 5.0
	pole.mesh = pole_mesh
	pole.position.y = 2.5
	add_child(pole)
	for i in range(3):
		var lamp := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.22
		mesh.height = 0.44
		lamp.mesh = mesh
		lamp.position = Vector3(0.0, 4.0 - float(i) * 0.55, 0.2)
		add_child(lamp)
		lamps.append(lamp)

func _update_lamps() -> void:
	is_red = phase == 2
	var colors := [Color(0.1,0.9,0.2), Color(1.0,0.65,0.05), Color(1.0,0.05,0.03)]
	for i in range(lamps.size()):
		var material := StandardMaterial3D.new()
		material.albedo_color = colors[i] if i == phase else Color(0.12,0.12,0.12)
		material.emission_enabled = i == phase
		if i == phase:
			material.emission = colors[i]
		lamps[i].material_override = material
