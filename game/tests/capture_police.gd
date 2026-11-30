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
	state.coins = 90
	main.show_city()
	await create_timer(0.4).timeout
	root.get_texture().get_image().save_png("res://../.tools/forest_city.png")
	main.show_police_station()
	await create_timer(0.4).timeout
	root.get_texture().get_image().save_png("res://../.tools/police_station.png")
	for i in range(3): main.upgrade_police_station()
	state.city_sim.forest_cover = 55.0
	main.show_city()
	await create_timer(0.4).timeout
	root.get_texture().get_image().save_png("res://../.tools/forest_patrol.png")
	main.queue_free()
	quit()
