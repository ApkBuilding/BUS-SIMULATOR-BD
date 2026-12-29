extends Node3D
class_name BusCameraRig

@export var zoom_min := 1.0
@export var zoom_max := 100.0
@export var zoom_step := 2.0
var cameras: Array[Camera3D] = []
var active_index := 1
var zoom_level := 1.0

func _ready() -> void:
	_make_camera("Cockpit", Vector3(0, 1.65, -2.7), Vector3(0, 1.45, -12.0), 68.0)
	_make_camera("Chase", Vector3(0, 4.8, 10.5), Vector3(0, 1.0, -1.0), 72.0)
	_make_camera("Front", Vector3(0, 2.0, -5.2), Vector3(0, 1.2, -15.0), 72.0)
	_make_camera("Orbit", Vector3(8, 5.0, 8), Vector3.ZERO, 72.0)
	select_camera(active_index)

func _make_camera(camera_name: String, local_pos: Vector3, target: Vector3, base_fov: float) -> void:
	var camera := Camera3D.new()
	camera.name = camera_name
	camera.position = local_pos
	camera.look_at(target, Vector3.UP)
	camera.fov = base_fov
	camera.current = false
	add_child(camera)
	cameras.append(camera)

func select_camera(index: int) -> void:
	if cameras.is_empty():
		return
	active_index = posmod(index, cameras.size())
	for i in range(cameras.size()):
		cameras[i].current = i == active_index
	_apply_zoom()

func next_camera() -> void:
	select_camera(active_index + 1)

func zoom_in() -> void:
	zoom_level = minf(zoom_max, zoom_level * zoom_step)
	_apply_zoom()

func zoom_out() -> void:
	zoom_level = maxf(zoom_min, zoom_level / zoom_step)
	_apply_zoom()

func reset_zoom() -> void:
	zoom_level = 1.0
	_apply_zoom()

func _apply_zoom() -> void:
	if cameras.is_empty():
		return
	var base_fov := 68.0 if active_index == 0 else 72.0
	cameras[active_index].fov = clampf(base_fov / zoom_level, 0.7, 75.0)
