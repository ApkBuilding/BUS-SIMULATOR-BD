extends Node
class_name ModImportManager

signal import_finished(file_name: String, destination: String)
signal import_failed(message: String)

const MOD_DIR := "user://BUSBD/Mods"
const OBB_STAGING_DIR := "user://BUSBD/OBB_Import"
var picker: FileDialog

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(MOD_DIR))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OBB_STAGING_DIR))

func create_picker(parent: Control) -> FileDialog:
	if picker and is_instance_valid(picker):
		return picker
	picker = FileDialog.new()
	picker.access = FileDialog.ACCESS_FILESYSTEM
	picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	picker.filters = PackedStringArray(["*.zip, *.pak, *.pck, *.obb ; Game mods and OBB files"])
	picker.file_selected.connect(_on_file_selected)
	parent.add_child(picker)
	return picker

func open_import_dialog(parent: Control) -> void:
	create_picker(parent).popup_centered_ratio(0.82)

func _on_file_selected(source_path: String) -> void:
	var extension := source_path.get_extension().to_lower()
	var destination_dir := OBB_STAGING_DIR if extension == "obb" else MOD_DIR
	var destination := destination_dir.path_join(source_path.get_file())
	var source := FileAccess.open(source_path, FileAccess.READ)
	if source == null:
		import_failed.emit("Selected file could not be opened.")
		return
	var output := FileAccess.open(destination, FileAccess.WRITE)
	if output == null:
		import_failed.emit("Import folder is not writable.")
		return
	output.store_buffer(source.get_buffer(source.get_length()))
	output.close()
	source.close()
	import_finished.emit(source_path.get_file(), destination)
