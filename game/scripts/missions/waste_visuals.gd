extends RefCounted

const COLORS := ["e9e4cb", "bf9169", "80cdea", "b6bdc3", "87d1a9", "f4cc52"]
const SIZES := [Vector3(0.7, 0.12, 0.55), Vector3(0.65, 0.5, 0.55), Vector3(0.32, 0.7, 0.32), Vector3(0.38, 0.48, 0.38), Vector3(0.3, 0.68, 0.3), Vector3(0.68, 0.22, 0.24)]

static func create_waste(index: int) -> Node3D:
	if index < 0 or index >= SIZES.size(): return null
	var node := Node3D.new()
	if index == 2:
		var pet: PackedScene = load("res://assets/models/waste_pet.glb")
		if pet != null:
			node.add_child(pet.instantiate())
			return node
	var visual := MeshInstance3D.new()
	if index in [2, 3, 4]:
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = SIZES[index].x * 0.4
		cylinder.bottom_radius = SIZES[index].x * 0.5
		cylinder.height = SIZES[index].y
		visual.mesh = cylinder
	else:
		var shape := BoxMesh.new()
		shape.size = SIZES[index]
		visual.mesh = shape
	visual.position.y = SIZES[index].y / 2.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(COLORS[index])
	visual.material_override = material
	node.add_child(visual)
	if index == 5: node.rotation.y = 0.5
	return node
