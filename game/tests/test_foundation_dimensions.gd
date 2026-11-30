extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func collect_meshes(node: Node, result: Array) -> void:
	if node is MeshInstance3D:
		result.append(node)
	for child in node.get_children():
		collect_meshes(child, result)

func run_test() -> void:
	var expected := {
		"house_basic": Vector3(3.2, 2.245, 2.2),
		"road_basic": Vector3(4.0, 0.1, 2.0),
		"tree_basic": Vector3(1.5, 2.4, 1.5),
		"waste_pet": Vector3(0.26, 0.64, 0.26),
		"bin_plastic": Vector3(0.68, 1.08, 0.68)
	}
	for name in expected:
		var model = load("res://assets/models/" + name + ".glb").instantiate()
		root.add_child(model)
		var meshes: Array = []
		collect_meshes(model, meshes)
		if meshes.is_empty():
			printerr("FAIL: modelo sem malhas: ", name); quit(1); return
		var bounds: AABB = meshes[0].global_transform * meshes[0].get_aabb()
		for mesh in meshes.slice(1):
			bounds = bounds.merge(mesh.global_transform * mesh.get_aabb())
		var difference: Vector3 = (bounds.size - expected[name]).abs()
		if difference.x > 0.02 or difference.y > 0.02 or difference.z > 0.02 or absf(bounds.position.y) > 0.02:
			printerr("FAIL: escala/base inesperada de ", name, ": ", bounds); quit(1); return
		print(name, ": ", bounds.size)
		model.free()
	print("PASS: dimensões e bases dos cinco modelos")
	quit()
