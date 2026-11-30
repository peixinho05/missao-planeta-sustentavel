extends SceneTree
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	var state = root.get_node("GameState")
	state.recycling_complete = true
	state.recycling_center = true
	state.recovered_materials = {"Plástico": 2, "Orgânico": 1, "Metal": 1}
	state.city_upgrades = []
	main.show_city()
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("res://../.tools/center_city.png")
	main.show_recycling_center()
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("res://../.tools/center_menu.png")
	main.create_city_upgrade("jardineira")
	main.create_city_upgrade("lixeira_praca")
	main.show_city()
	await create_timer(0.3).timeout
	root.get_texture().get_image().save_png("res://../.tools/center_upgrades.png")
	main.queue_free()
	quit()
