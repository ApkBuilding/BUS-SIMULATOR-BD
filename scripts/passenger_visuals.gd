extends Node3D
## Low-poly passenger placeholders at a roadside stop; replace with licensed character assets.
@export_range(1, 12) var passenger_visual_count := 5

func _ready() -> void:
	for i in range(passenger_visual_count):
		var person := Node3D.new()
		person.position = Vector3(7.0 + float(i % 3) * 0.9, 0.0, -12.0 - float(i / 3) * 1.1)
		var torso := MeshInstance3D.new()
		var torso_mesh := CapsuleMesh.new()
		torso_mesh.radius = 0.25
		torso_mesh.height = 0.9
		torso.mesh = torso_mesh
		var shirt := StandardMaterial3D.new()
		shirt.albedo_color = [Color(0.12, 0.36, 0.72), Color(0.7, 0.18, 0.12), Color(0.16, 0.48, 0.24)][i % 3]
		torso.material_override = shirt
		torso.position.y = 1.0
		person.add_child(torso)
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.19
		head_mesh.height = 0.38
		head.mesh = head_mesh
		head.position.y = 1.62
		person.add_child(head)
		add_child(person)
