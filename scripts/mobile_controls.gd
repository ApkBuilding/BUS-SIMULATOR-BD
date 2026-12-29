extends CanvasLayer
@export var bus_path: NodePath = NodePath("../PrototypeBus")
@onready var bus: BusController = get_node_or_null(bus_path) as BusController

var throttle_touch := false
var brake_touch := false
var left_touch := false
var right_touch := false
var speed_label: Label
var gps_label: Label
var passenger_label: Label
var weather_label: Label
var camera_rig: BusCameraRig
var import_status: Label
var hud_root: Control

func _ready() -> void:
	camera_rig = bus.get_node_or_null("CameraRig") as BusCameraRig if bus else null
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
	bus.set_controls(float(throttle_touch), float(brake_touch), float(right_touch) - float(left_touch))
	if speed_label:
		speed_label.text = "D  %03d km/h" % int(absf(bus.speed) * 3.6)

func _build_hud() -> void:
	var root := Control.new()
	hud_root = root
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)
	var top := PanelContainer.new()
	top.position = Vector2(18, 14)
	top.custom_minimum_size = Vector2(220, 100)
	root.add_child(top)
	var info := VBoxContainer.new()
	top.add_child(info)
	speed_label = Label.new()
	speed_label.text = "D 000 km/h"
	info.add_child(speed_label)
	passenger_label = Label.new()
	passenger_label.text = "PASSENGERS 0"
	info.add_child(passenger_label)
	weather_label = Label.new()
	weather_label.text = "WEATHER Clear"
	info.add_child(weather_label)
	gps_label = Label.new()
	gps_label.text = "GPS Route loaded"
	info.add_child(gps_label)

	var steering := HBoxContainer.new()
	steering.anchor_left = 0.0
	steering.anchor_top = 1.0
	steering.anchor_bottom = 1.0
	steering.offset_left = 20
	steering.offset_top = -112
	steering.offset_bottom = -18
	root.add_child(steering)
	_add_hold_button(steering, "◀ STEER", "left", Vector2(108, 72))
	_add_hold_button(steering, "STEER ▶", "right", Vector2(108, 72))

	var pedals := VBoxContainer.new()
	pedals.anchor_left = 1.0
	pedals.anchor_top = 1.0
	pedals.anchor_right = 1.0
	pedals.anchor_bottom = 1.0
	pedals.offset_left = -145
	pedals.offset_top = -170
	pedals.offset_right = -18
	pedals.offset_bottom = -18
	root.add_child(pedals)
	_add_hold_button(pedals, "ACCELERATOR", "accelerator", Vector2(125, 64))
	_add_hold_button(pedals, "BRAKE", "brake", Vector2(125, 64))

	var tools := HBoxContainer.new()
	tools.position = Vector2(250, 18)
	root.add_child(tools)
	_add_action_button(tools, "CAM", _next_camera)
	_add_action_button(tools, "ZOOM +", _zoom_in)
	_add_action_button(tools, "ZOOM -", _zoom_out)
	_add_action_button(tools, "ZOOM 1x", _zoom_reset)
	_add_action_button(tools, "IMPORT MOD/OBB", _open_import)
	_add_action_button(tools, "GRAPHICS", _open_graphics_menu)
	_add_action_button(tools, "MAP", _open_map_menu)

	import_status = Label.new()
	import_status.position = Vector2(250, 60)
	root.add_child(import_status)
	var weather_button := Button.new()
	weather_button.text = "WEATHER"
	weather_button.position = Vector2(250, 92)
	weather_button.pressed.connect(_cycle_weather)
	root.add_child(weather_button)

func _add_hold_button(parent: Control, caption: String, control_name: String, size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = size
	button.button_down.connect(set_control.bind(control_name, true))
	button.button_up.connect(set_control.bind(control_name, false))
	parent.add_child(button)

func _add_action_button(parent: Control, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(88, 42)
	button.pressed.connect(action)
	parent.add_child(button)

func set_control(control_name: String, pressed: bool) -> void:
	match control_name:
		"accelerator": throttle_touch = pressed
		"brake": brake_touch = pressed
		"left": left_touch = pressed
		"right": right_touch = pressed

func _next_camera() -> void:
	if camera_rig: camera_rig.next_camera()
func _zoom_in() -> void:
	if camera_rig: camera_rig.zoom_in()
func _zoom_out() -> void:
	if camera_rig: camera_rig.zoom_out()
func _zoom_reset() -> void:
	if camera_rig: camera_rig.reset_zoom()

func _open_import() -> void:
	var manager := get_node_or_null("/root/ModImportManager") as ModImportManager
	if manager:
		manager.import_finished.connect(_on_import_finished, CONNECT_ONE_SHOT)
		manager.import_failed.connect(_on_import_failed, CONNECT_ONE_SHOT)
		manager.open_import_dialog(hud_root)

func _on_import_finished(file_name: String, destination: String) -> void:
	import_status.text = "Imported: " + file_name + " → " + destination
func _on_import_failed(message: String) -> void:
	import_status.text = message

func _cycle_weather() -> void:
	var weather = get_parent().get_node_or_null("WeatherController")
	if weather: weather.cycle_weather()
func _on_weather_changed(name: String) -> void:
	if weather_label: weather_label.text = "WEATHER " + name
func _on_navigation_updated(distance_remaining: float, instruction: String) -> void:
	if gps_label: gps_label.text = "GPS %s | %.0f m" % [instruction, distance_remaining]
func _on_passenger_count_changed(count: int) -> void:
	if passenger_label: passenger_label.text = "PASSENGERS " + str(count)


func _open_graphics_menu() -> void:
	var popup := PopupMenu.new()
	popup.add_item("Low", 0)
	popup.add_item("Medium", 1)
	popup.add_item("High", 2)
	popup.add_item("Ultra", 3)
	popup.id_pressed.connect(func(id: int) -> void:
		var names := ["Low", "Medium", "High", "Ultra"]
		GraphicsSettings.apply_preset(names[id])
		import_status.text = "Graphics: " + names[id]
	)
	hud_root.add_child(popup)
	popup.position = Vector2i(250, 115)
	popup.popup()

func _open_map_menu() -> void:
	var popup := PopupMenu.new()
	var maps: Array = MapCatalog.get_maps()
	for i in range(maps.size()):
		popup.add_item(str(maps[i].name), i)
	popup.id_pressed.connect(func(id: int) -> void:
		var entry: Dictionary = maps[id]
		MapCatalog.select_map(str(entry.id))
		import_status.text = "Selected route: " + str(entry.name) + " (map data pending)"
	)
	hud_root.add_child(popup)
	popup.position = Vector2i(350, 115)
	popup.popup()
