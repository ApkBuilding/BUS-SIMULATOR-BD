extends Node

signal weather_changed(weather_name: String)

enum Weather { CLEAR, CLOUDY, RAIN, FOG, STORM }

const WEATHER_NAMES := ["Clear", "Cloudy", "Rain", "Fog", "Storm"]
const SKY_COLORS := [
    Color(0.42, 0.65, 0.88),
    Color(0.38, 0.46, 0.56),
    Color(0.22, 0.29, 0.36),
    Color(0.55, 0.59, 0.61),
    Color(0.12, 0.16, 0.23)
]

var current_weather: Weather = Weather.CLEAR
var elapsed := 0.0
var auto_change_interval := 180.0

func _process(delta: float) -> void:
    elapsed += delta
    if elapsed >= auto_change_interval:
        elapsed = 0.0
        cycle_weather()

func cycle_weather() -> void:
    current_weather = (current_weather + 1) % Weather.size()
    apply_weather()
    weather_changed.emit(WEATHER_NAMES[current_weather])

func apply_weather() -> void:
    var world := get_parent().get_node_or_null("WorldEnvironment") as WorldEnvironment
    var sun := get_parent().get_node_or_null("Sun") as DirectionalLight3D
    if world == null or world.environment == null:
        return

    world.environment.background_color = SKY_COLORS[current_weather]
    match current_weather:
        Weather.CLEAR:
            world.environment.ambient_light_energy = 1.0
            if sun: sun.light_energy = 1.1
        Weather.CLOUDY:
            world.environment.ambient_light_energy = 0.75
            if sun: sun.light_energy = 0.7
        Weather.RAIN:
            world.environment.ambient_light_energy = 0.48
            if sun: sun.light_energy = 0.45
        Weather.FOG:
            world.environment.ambient_light_energy = 0.6
            world.environment.volumetric_fog_enabled = true
            world.environment.volumetric_fog_density = 0.035
            if sun: sun.light_energy = 0.35
        Weather.STORM:
            world.environment.ambient_light_energy = 0.32
            world.environment.volumetric_fog_enabled = true
            world.environment.volumetric_fog_density = 0.055
            if sun: sun.light_energy = 0.25

    if current_weather != Weather.FOG and current_weather != Weather.STORM:
        world.environment.volumetric_fog_enabled = false

    print("Weather: ", WEATHER_NAMES[current_weather])
