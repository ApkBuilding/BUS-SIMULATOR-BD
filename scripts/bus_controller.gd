extends CharacterBody3D
class_name BusController

@export var acceleration := 12.0
@export var braking := 22.0
@export var max_speed := 32.0
@export var steering_rate := 1.8
@export var drag := 4.0

var throttle := 0.0
var brake_input := 0.0
var steering := 0.0
var speed := 0.0

func _ready() -> void:
	_build_bus_details()
	if has_node("/root/GarageManager"):
		GarageManager.apply_to_bus(self)

func _build_bus_details() -> void:
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.08, 0.22, 0.28, 0.82)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.metallic = 0.25
	for side in [-1.0, 1.0]:
		for z in [-2.5, -0.7, 1.1, 2.9]:
			var window := MeshInstance3D.new()
			var pane := BoxMesh.new()
			pane.size = Vector3(0.035, 0.82, 1.35)
			window.mesh = pane
			window.material_override = glass
			window.position = Vector3(side * 1.315, 0.72, z)
			add_child(window)
		var wheel_mat := StandardMaterial3D.new()
		wheel_mat.albedo_color = Color(0.035, 0.035, 0.04)
		for z in [-2.7, 2.7]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.48
			wheel_mesh.bottom_radius = 0.48
			wheel_mesh.height = 0.28
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(side * 1.28, -0.85, z)
			wheel.material_override = wheel_mat
			add_child(wheel)
	var front_glass := MeshInstance3D.new()
	var front_mesh := BoxMesh.new()
	front_mesh.size = Vector3(2.15, 0.78, 0.04)
	front_glass.mesh = front_mesh
	front_glass.position = Vector3(0, 0.82, -4.02)
	front_glass.material_override = glass
	add_child(front_glass)

func set_controls(throttle_value: float, brake_value: float, steering_value: float) -> void:
	throttle = clampf(throttle_value, 0.0, 1.0)
	brake_input = clampf(brake_value, 0.0, 1.0)
	steering = clampf(steering_value, -1.0, 1.0)

func _physics_process(delta: float) -> void:
	var keyboard_throttle := float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	var keyboard_brake := float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var keyboard_steer := float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var effective_throttle := maxf(throttle, keyboard_throttle)
	var effective_brake := maxf(brake_input, keyboard_brake)
	var effective_steer := keyboard_steer if keyboard_steer != 0.0 else steering

	if effective_throttle > 0.0:
		speed = move_toward(speed, max_speed * effective_throttle, acceleration * delta)
	elif effective_brake > 0.0:
		speed = move_toward(speed, 0.0, braking * effective_brake * delta)
	else:
		speed = move_toward(speed, 0.0, drag * delta)

	rotate_y(-effective_steer * steering_rate * delta * clampf(absf(speed) / max_speed, 0.15, 1.0))
	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	velocity.y -= 24.0 * delta
	move_and_slide()
