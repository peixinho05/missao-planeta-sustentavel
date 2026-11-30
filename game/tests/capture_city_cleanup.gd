extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.save_path = "user://capture_cleanup_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.coins = 0
	state.recycling_complete = false
	state.recycling_center = false
	state.bag_unlocked = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.recovered_materials = {}
	state.city_upgrades = []
	main.show_city()
	await create_timer(0.3).timeout
	if root.get_texture().get_image().save_png("res://../.tools/city_cleanup_before.png") != OK:
		printerr("FAIL: captura inicial"); quit(1); return
	main.start_challenge()
	main.select_waste(0)
	main.select_waste(1)
	main.open_station()
	main.select_inventory(0)
	main.choose_bin("Papel")
	main.show_city()
	await create_timer(0.3).timeout
	if root.get_texture().get_image().save_png("res://../.tools/city_cleanup_partial.png") != OK:
		printerr("FAIL: captura parcial"); quit(1); return
	main.queue_free()
	print("PASS: capturas antes e durante a limpeza")
	quit()
