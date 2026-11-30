extends SceneTree
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	var state = root.get_node("GameState")
	state.coins = 0
	state.recycling_complete = false
	state.recycling_center = false
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	main.show_city()
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("res://../.tools/economy_city.png")
	main.show_city_projects()
	main.activate_project("solar_grid")
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("res://../.tools/economy_projects.png")
	main.show_police_station()
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("res://../.tools/economy_police.png")
	main.queue_free()
	quit()
