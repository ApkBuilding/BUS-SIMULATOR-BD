extends CharacterBody3D
class_name TrafficVehicle

@export var cruise_speed := 7.0
@export var route_length := 180.0
@export var lane_offset := 0.0
@export var vehicle_kind := "car"
var direction := -1.0
var lane_change_timer := 0.0
var target_x := 0.0

func _ready() -> void:
	target_x = position.x

func _physics_process(delta: float) -> void:
	lane_change_timer -= delta
	if lane_change_timer <= 0.0:
		lane_change_timer = randf_range(3.0, 8.0)
		target_x = clampf(position.x + randf_range(-0.7, 0.7), -5.8, 5.8)
	position.x = move_toward(position.x, target_x, delta * 0.35)
	velocity = Vector3((target_x - position.x) * 0.4, velocity.y - 24.0 * delta, direction * cruise_speed)
	move_and_slide()
	if global_position.z < -route_length:
		global_position.z = 12.0 + randf_range(0.0, 35.0)
		position.x = -5.0 if randf() < 0.5 else 5.0
		target_x = position.x
