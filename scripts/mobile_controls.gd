extends CanvasLayer
## Runtime-built touch HUD. All buttons are usable on Android and keyboard remains available on desktop.
@export var bus_path: NodePath = NodePath("../PrototypeBus")
@onready var bus: BusController = get_node_or_null(bus_path) as BusController

var throttle_touch := false
var brake_touch := false
var left_touch := false
var right_touch := false
var speed_label: Label
var route_label: Label
var passenger_label: Label
var weather_label: Label
var gps_label: Label

func _ready() -> void:
	_build_hud()
	var weather = get_parent().get_node_or_null("WeatherController")
	if weather:
		weather.weather_changed.connect(_on_weather_changed)
	GPSNavigation.navigation_updated.connect(_on_navigation_updated)
	var passenger_manager = get_node_or_null("/root/PassengerManager")
	if passenger_manager:
		passenger_manager.passenger_count_changed.connect(_on_passenger_count_changed)

func _process(_delta: float) -> void:
	if bus == null:
		return
	var steer := float(right_touch) - float(left_touch)
	bus.set_controls(float(throttle_touch), float(brake_touch), steer)
	if speed_label:
		speed_label.text = "SPEED  %03d km/h" % int(absf(bus.speed) * 3.6)

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	panel.custom_minimum_size = Vector2(250, 112)
	root.add_child(panel)
	var info := VBoxContainer.new()
	panel.add_child(info)
	speed_label = Label.new()
	speed_label.text = "SPEED  000 km/h"
	info.add_child(speed_label)
	route_label = Label.new()
	route_label.text = "ROUTE  Dhaka → Chattogram"
	info.add_child(route_label)
	passenger_label = Label.new()
	passenger_label.text = "PASSENGERS  0"
	info.add_child(passenger_label)
	weather_label = Label.new()
	weather_label.text = "WEATHER  Clear"
	info.add_child(weather_label)
	gps_label = Label.new()
	gps_label.text = "GPS  Route loaded"
	info.add_child(gps_label)

	var left_group := HBoxContainer.new()
	left_group.anchor_left = 0.0
	left_group.anchor_top = 1.0
	left_group.anchor_bottom = 1.0
	left_group.offset_left = 18
	left_group.offset_top = -112
	left_group.offset_bottom = -18
	root.add_child(left_group)
	_add_hold_button(left_group, "◀", "left")
	_add_hold_button(left_group, "▶", "right")

	var right_group := VBoxContainer.new()
	right_group.anchor_left = 1.0
	right_group.anchor_top = 1.0
	right_group.anchor_right = 1.0
	right_group.anchor_bottom = 1.0
	right_group.offset_left = -150
	right_group.offset_top = -190
	right_group.offset_right = -18
	right_group.offset_bottom = -18
	root.add_child(right_group)
	_add_hold_button(right_group, "ACCELERATE", "accelerator")
	_add_hold_button(right_group, "BRAKE", "brake")
	var weather_button := Button.new()
	weather_button.text = "WEATHER"
	weather_button.custom_minimum_size = Vector2(125, 42)
	weather_button.pressed.connect(_cycle_weather)
	right_group.add_child(weather_button)
	var garage_button := Button.new()
	garage_button.text = "GARAGE PAINT"
	garage_button.custom_minimum_size = Vector2(125, 42)
	garage_button.pressed.connect(_cycle_garage_paint)
	right_group.add_child(garage_button)

func _add_hold_button(parent: Control, caption: String, control_name: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(92, 52)
	button.button_down.connect(set_control.bind(control_name, true))
	button.button_up.connect(set_control.bind(control_name, false))
	parent.add_child(button)

func set_control(control_name: String, pressed: bool) -> void:
	match control_name:
		"accelerator": throttle_touch = pressed
		"brake": brake_touch = pressed
		"left": left_touch = pressed
		"right": right_touch = pressed

func _cycle_weather() -> void:
	var weather = get_parent().get_node_or_null("WeatherController")
	if weather:
		weather.cycle_weather()

func _on_weather_changed(name: String) -> void:
	if weather_label:
		weather_label.text = "WEATHER  " + name

func _cycle_garage_paint() -> void:
	var paints := [Color(0.82, 0.12, 0.08), Color(0.08, 0.28, 0.72), Color(0.9, 0.72, 0.08), Color(0.12, 0.52, 0.24)]
	var current: Color = GarageManager.selected_paint
	var next_index := 0
	for i in range(paints.size()):
		if current.is_equal_approx(paints[i]):
			next_index = (i + 1) % paints.size()
			break
	GarageManager.set_paint(paints[next_index])
	if bus:
		GarageManager.apply_to_bus(bus)

func _on_navigation_updated(distance_remaining: float, instruction: String) -> void:
	if gps_label:
		gps_label.text = "GPS  %s | %.0f m" % [instruction, distance_remaining]

func _on_passenger_count_changed(count: int) -> void:
	if passenger_label:
		passenger_label.text = "PASSENGERS  " + str(count)
