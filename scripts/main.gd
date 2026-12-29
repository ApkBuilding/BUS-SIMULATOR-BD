extends Node3D

@onready var sun: DirectionalLight3D = $Sun
@onready var weather: Node = $WeatherController

var day_time := 0.42

func _ready() -> void:
    print("Bangladesh Bus Simulator prototype loaded.")
    print("Press W to cycle weather presets.")

func _process(delta: float) -> void:
    day_time = fposmod(day_time + delta * 0.002, 1.0)
    var angle := day_time * TAU
    sun.rotation.x = -angle
    sun.light_energy = clampf(0.15 + maxf(0.0, sin(angle)) * 1.1, 0.08, 1.25)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_W:
        weather.cycle_weather()
