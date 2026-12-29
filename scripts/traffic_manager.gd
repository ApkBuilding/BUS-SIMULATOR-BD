extends Node3D
class_name TrafficManager

@export var traffic_scene: PackedScene
@export_range(0, 30) var vehicle_limit := 8
@export var spawn_interval := 8.0
var elapsed := 0.0

func _process(delta: float) -> void:
    if traffic_scene == null:
        return
    elapsed += delta
    if elapsed >= spawn_interval:
        elapsed = 0.0
        if get_child_count() < vehicle_limit:
            var vehicle := traffic_scene.instantiate()
            add_child(vehicle)
