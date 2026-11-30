extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.recycling_complete = true
	state.recycling_center = true
	main.show_city()
	await create_timer(0.5).timeout
	var err := root.get_texture().get_image().save_png("res://../.tools/city_destinations.png")
	if err != OK:
		printerr("FAIL: captura da cidade: ", err); quit(1); return
	main.show_home()
	await create_timer(0.5).timeout
	err = root.get_texture().get_image().save_png("res://../.tools/city_home.png")
	if err != OK:
		printerr("FAIL: captura da casa: ", err); quit(1); return
	main.queue_free()
	print("PASS: capturas dos lugares e da casa")
	quit()
