extends SceneTree
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	var state = root.get_node("GameState")
	state.recycling_complete = true
	state.recycling_center = true
	state.city_upgrades = []
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	main.show_city()
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("res://../.tools/ecoville_before.png")
	main.show_city_projects()
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("res://../.tools/ecoville_projects.png")
	for id in state.city_sim.PROJECTS: state.city_sim.activate(id)
	for i in range(4): state.city_sim.advance_day()
	main.show_city()
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("res://../.tools/ecoville_after.png")
	main.queue_free()
	quit()
