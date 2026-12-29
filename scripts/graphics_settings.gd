extends Node
class_name GraphicsSettingsManager

signal preset_changed(preset: String)
const PRESETS := {
	"Low": {"shadows":false,"msaa":0,"scale":0.70,"max_fps":30},
	"Medium": {"shadows":true,"msaa":0,"scale":0.85,"max_fps":45},
	"High": {"shadows":true,"msaa":2,"scale":1.0,"max_fps":60},
	"Ultra": {"shadows":true,"msaa":4,"scale":1.0,"max_fps":60}
}
var current_preset := "Medium"

func _ready() -> void:
	apply_preset(current_preset)

func apply_preset(preset: String) -> void:
	if not PRESETS.has(preset):
		return
	current_preset = preset
	var cfg: Dictionary = PRESETS[preset]
	Engine.max_fps = int(cfg.max_fps)
	var viewport := get_viewport()
	if viewport:
		viewport.msaa_3d = int(cfg.msaa)
		viewport.scaling_3d_scale = float(cfg.scale)
	var root := get_tree().current_scene
	if root:
		var sun := root.get_node_or_null("Sun") as DirectionalLight3D
		if sun:
			sun.shadow_enabled = bool(cfg.shadows)
	preset_changed.emit(preset)

func get_preset_names() -> PackedStringArray:
	return PackedStringArray(PRESETS.keys())
