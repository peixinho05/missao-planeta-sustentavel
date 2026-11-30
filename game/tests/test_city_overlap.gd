extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func collect_meshes(node: Node, meshes: Array) -> void:
	if node is MeshInstance3D: meshes.append(node)
	for child in node.get_children(): collect_meshes(child, meshes)

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.recycling_complete = true
	state.recycling_center = true
	state.city_upgrades = ["jardineira", "lixeira_praca"]
	main.show_city()
	await process_frame
	var center_found := false
	var trees: Array = []
	var structures: Array = []
	var structure_names := ["recycling_center", "police_station", "jardineira", "lixeira_praca"]
	for child in main.city_objects.get_children():
		if str(child.name) in structure_names:
			if str(child.name) == "recycling_center":
				center_found = true
			collect_meshes(child, structures)
		elif child is MeshInstance3D and child.mesh is BoxMesh:
			if child.mesh.size.is_equal_approx(Vector3(2.8, 1.6, 2)):
				center_found = true
			for size in [Vector3(2.8, 1.6, 2), Vector3(3, 0.3, 2.2), Vector3(1.4, 1.2, 1.2), Vector3(1.6, 0.2, 1.4), Vector3(1.5, 0.6, 0.7), Vector3(1.2, 0.35, 0.5), Vector3(0.6, 0.9, 0.6)]:
				if child.mesh.size.is_equal_approx(size): structures.append(child)
		if child.get_child_count() > 0 and child.get_child(0).scene_file_path.ends_with("tree_basic.glb"):
			trees.append(child)
	if not center_found or structures.is_empty() or trees.size() != 6 + main.forest_trees.size():
		printerr("FAIL: geometria do centro ou árvores não encontrada: ", trees.size()); quit(1); return
	for tree in trees:
		var meshes: Array = []
		collect_meshes(tree, meshes)
		for mesh in meshes:
			var bounds: AABB = mesh.global_transform * mesh.get_aabb()
			for structure in structures:
				var structure_bounds: AABB = structure.global_transform * structure.get_aabb()
				if bounds.intersects(structure_bounds):
					printerr("FAIL: árvore atravessa estrutura: ", tree.position, " e ", structure.global_position); quit(1); return
	main.queue_free()
	print("PASS: árvores não atravessam centro, delegacia ou melhorias")
	quit()
