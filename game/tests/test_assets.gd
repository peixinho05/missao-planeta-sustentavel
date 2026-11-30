extends SceneTree
func _initialize() -> void:
	call_deferred("run_test")
func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	root.get_node("GameState").recycling_center = false
	root.get_node("GameState").recycling_complete = false
	root.get_node("GameState").recycling_inventory = []
	root.get_node("GameState").recycling_sorted = []
	main._refresh_city()
	var names := []
	for child in main.city_objects.get_children():
		names.append(str(child.name))
	for asset_name in ["house_basic", "road_basic", "tree_basic", "street_waste_0", "bin_plastic"]:
		if not names.has(asset_name):
			printerr("FAIL: asset ausente da cidade: ", asset_name)
			main.queue_free()
			quit(1)
			return
	main.queue_free()
	print("PASS: cinco modelos integrados à cidade")
	quit()
