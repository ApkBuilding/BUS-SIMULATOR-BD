extends Node
class_name GPSNavigation

signal navigation_updated(distance_remaining: float, next_instruction: String)

var route_points: PackedVector3Array = PackedVector3Array()
var target_index := 0
var distance_remaining := 0.0

func set_route(points: PackedVector3Array) -> void:
	route_points = points
	target_index = 0
	_update_distance()

func update_position(position: Vector3) -> void:
	if route_points.is_empty():
		return
	while target_index < route_points.size() - 1 and position.distance_to(route_points[target_index]) < 12.0:
		target_index += 1
	_update_distance()

func _update_distance() -> void:
	distance_remaining = 0.0
	for i in range(target_index, route_points.size() - 1):
		distance_remaining += route_points[i].distance_to(route_points[i + 1])
	var instruction := "Destination reached" if target_index >= route_points.size() - 1 else "Continue to next waypoint"
	navigation_updated.emit(distance_remaining, instruction)

func get_next_waypoint() -> Vector3:
	if route_points.is_empty():
		return Vector3.ZERO
	return route_points[mini(target_index, route_points.size() - 1)]
