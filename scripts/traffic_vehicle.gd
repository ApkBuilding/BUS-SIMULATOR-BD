extends CharacterBody3D
class_name TrafficVehicle

@export var cruise_speed := 7.0
@export var route_length := 180.0
@export var lane_offset := 0.0
@export var vehicle_kind := "car"
@export var travel_direction := -1.0

var lane_change_timer := 0.0
var target_x := 0.0
var stopped_at_signal := false

func _ready() -> void:
	target_x = position.x

func _physics_process(delta: float) -> void:
	lane_change_timer -= delta
	if lane_change_timer <= 0.0:
		lane_change_timer = randf_range(4.0, 9.0)
		target_x = clampf(position.x + randf_range(-0.25, 0.25), -5.2, 5.2)
	position.x = move_toward(position.x, target_x, delta * 0.45)
	var desired_speed := cruise_speed
	for signal_node in get_tree().get_nodes_in_group("traffic_signals"):
		if not is_instance_valid(signal_node):
			continue
		var relative_z: float = (signal_node.global_position.z - global_position.z) * travel_direction
		if relative_z > 0.0 and relative_z < 13.0 and signal_node.get("is_red") == true:
			desired_speed = 0.0
			break
	var actual_speed := move_toward(absf(velocity.z), desired_speed, delta * 5.0)
	velocity = Vector3(0.0, velocity.y - 24.0 * delta, travel_direction * actual_speed)
	move_and_slide()
	if absf(global_position.z) > route_length:
		global_position.z = -travel_direction * (route_length - 10.0)
		position.x = -4.0 if travel_direction < 0.0 else 4.0
		target_x = position.x
