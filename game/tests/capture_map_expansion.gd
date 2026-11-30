extends SceneTree
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	var state = root.get_node("GameState")
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	state.recycling_complete = true
	state.recycling_center = true
	main.show_city()
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("res://../.tools/map_expanded_default.png")
	main.zoom_city_camera(10)
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("res://../.tools/map_expanded_overview.png")
	main.zoom_city_camera(-10)
	main.move_city_camera(Vector2(6, 0))
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("res://../.tools/map_expanded_forest.png")
	main.queue_free()
	quit()
