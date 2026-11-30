extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	main.start_challenge()
	await create_timer(0.8).timeout
	main.show_recycling_demo()
	await create_timer(0.6).timeout
	print("Janela: ", main.demo_window.size, "; mínimo exemplo: ", main.demo_window.get_node("Example").get_combined_minimum_size())
	var error := root.get_texture().get_image().save_png("res://../.tools/tutorial_demo.png")
	if error != OK:
		printerr("FAIL: captura gráfica: ", error)
		quit(1); return
	main.queue_free()
	print("PASS: captura gráfica do tutorial")
	quit()
