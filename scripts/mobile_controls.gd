extends CanvasLayer

@export var bus_path: NodePath
@onready var bus: BusController = get_node_or_null(bus_path) as BusController

var throttle_touch := false
var brake_touch := false
var left_touch := false
var right_touch := false

func _process(_delta: float) -> void:
    if bus == null:
        return
    var steer := float(right_touch) - float(left_touch)
    bus.set_controls(float(throttle_touch), float(brake_touch), steer)

func set_control(control_name: String, pressed: bool) -> void:
    match control_name:
        "accelerator": throttle_touch = pressed
        "brake": brake_touch = pressed
        "left": left_touch = pressed
        "right": right_touch = pressed
