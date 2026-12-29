extends CharacterBody3D
class_name TrafficVehicle

@export var cruise_speed := 7.0
@export var route_length := 140.0
var direction := -1.0

func _physics_process(delta: float) -> void:
	velocity = Vector3(0, velocity.y - 24.0 * delta, direction * cruise_speed)
	move_and_slide()
	if global_position.z < -route_length:
		global_position.z = 8.0
