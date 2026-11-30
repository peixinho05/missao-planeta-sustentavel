extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func first_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D: return node
	for child in node.get_children():
		var found := first_mesh(child)
		if found != null: return found
	return null

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.recycling_complete = false
	state.recycling_center = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	main.show_city()
	var city_meshes: Array = []
	for index in range(6):
		var node: Node = main.city_objects.get_node_or_null("street_waste_%d" % index)
		if node == null: fail("resíduo ausente da cidade"); return
		var mesh := first_mesh(node)
		if mesh == null: fail("resíduo sem geometria"); return
		city_meshes.append(mesh)
	if city_meshes[0].mesh.get_class() == city_meshes[2].mesh.get_class():
		fail("jornal e garrafa usam a mesma forma"); return
	if city_meshes[3].material_override == null or city_meshes[4].material_override == null or city_meshes[3].material_override.albedo_color == city_meshes[4].material_override.albedo_color:
		fail("lata e vidro não possuem materiais distintos"); return
	main.start_challenge()
	for index in range(6):
		var mission_mesh: MeshInstance3D = first_mesh(main.map_challenge.waste_nodes[index])
		if mission_mesh == null or city_meshes[index].mesh.get_class() != mission_mesh.mesh.get_class():
			fail("forma do resíduo difere entre cidade e missão"); return
	main.queue_free()
	print("PASS: resíduos distintos e consistentes entre cidade e missão")
	quit()
