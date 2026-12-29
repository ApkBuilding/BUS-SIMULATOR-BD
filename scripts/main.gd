extends Node3D

@onready var sun: DirectionalLight3D = $Sun
@onready var weather: Node = $WeatherController

var day_time := 0.42
var route_props: Node3D
var bus: BusController

func _ready() -> void:
	print("Bangladesh Bus Simulator: playable prototype loaded.")
	HelperSession.begin_new_game()
	bus = get_node_or_null("PrototypeBus") as BusController
	_build_test_roadside()
	_create_traffic_signal()
	if bus:
		GarageManager.apply_to_bus(bus)
		GPSNavigation.set_route(PackedVector3Array([Vector3(0, 0, 6), Vector3(0, 0, -40), Vector3(0, 0, -120)]))
	var passengers = get_node_or_null("/root/PassengerManager")
	if passengers:
		passengers.board_passengers(12)

func _process(delta: float) -> void:
	if bus:
		GPSNavigation.update_position(bus.global_position)
	day_time = fposmod(day_time + delta * 0.002, 1.0)
	var angle := day_time * TAU
	sun.rotation.x = -angle
	sun.light_energy = clampf(0.15 + maxf(0.0, sin(angle)) * 1.1, 0.08, 1.25)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_M:
			weather.cycle_weather()
		elif event.keycode == KEY_H:
			print("Horn!")
		elif event.keycode == KEY_G and bus:
			GarageManager.set_paint(Color(randf(), randf(), randf()))
			GarageManager.apply_to_bus(bus)
		elif event.keycode == KEY_P:
			var passengers = get_node_or_null("/root/PassengerManager")
			if passengers:
				print("Ticket fare collected: ", passengers.collect_fares())

func _build_test_roadside() -> void:
	# A simple local test road environment; this is not the full Bangladesh map.
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(12.0, 0.18, 180.0)
	var road := MeshInstance3D.new()
	road.name = "PrototypeRoad"
	road.position = Vector3(0, 0.02, -85)
	road.mesh = road_mesh
	var road_material := StandardMaterial3D.new()
	road_material.albedo_color = Color(0.12, 0.13, 0.14)
	road.material_override = road_material
	add_child(road)

	var line_mesh := BoxMesh.new()
	line_mesh.size = Vector3(0.18, 0.025, 5.0)
	var line_material := StandardMaterial3D.new()
	line_material.albedo_color = Color(0.95, 0.88, 0.62)
	for i in range(18):
		var marker := MeshInstance3D.new()
		marker.mesh = line_mesh
		marker.material_override = line_material
		marker.position = Vector3(0, 0.13, -i * 10.0)
		add_child(marker)

	var grass_material := StandardMaterial3D.new()
	grass_material.albedo_color = Color(0.18, 0.38, 0.16)
	for side in [-1.0, 1.0]:
		for i in range(12):
			var tree := MeshInstance3D.new()
			var trunk := CylinderMesh.new()
			trunk.top_radius = 0.18
			trunk.bottom_radius = 0.28
			trunk.height = 2.8
			var canopy := SphereMesh.new()
			canopy.radius = 1.25
			canopy.height = 2.2
			var tree_material := grass_material.duplicate()
			tree.mesh = canopy
			tree.material_override = tree_material
			tree.position = Vector3(side * (10.0 + float(i % 3) * 2.0), 2.1, -float(i) * 14.0)
			add_child(tree)

func _create_traffic_signal() -> void:
	var signal_node := Node3D.new()
	signal_node.name = "TrafficSignal"
	signal_node.set_script(load("res://scripts/traffic_signal.gd"))
	signal_node.position = Vector3(7.0, 0.0, -78.0)
	add_child(signal_node)
