extends SceneTree
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	root.get_node("GameState").bag_unlocked = false
	root.get_node("GameState").bag_scraps = []
	root.get_node("GameState").recycling_inventory = []
	root.get_node("GameState").recycling_sorted = []
	main.start_challenge()
	await create_timer(1.0).timeout
	root.get_texture().get_image().save_png("res://../.tools/waste_map.png")
	main.collect_bag_scrap(0)
	main.collect_bag_scrap(1)
	main.collect_bag_scrap(2)
	await create_timer(0.2).timeout
	root.get_texture().get_image().save_png("res://../.tools/quest_map.png")
	main.start_bag_quest()
	for index in range(6): main.select_waste(index)
	main.open_station()
	await create_timer(1.0).timeout
	root.get_texture().get_image().save_png("res://../.tools/bins_map.png")
	main.queue_free()
	quit()
