extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.save_path = "user://full_inventory_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.load_progress()
	state.bag_unlocked = true
	state.recycling_inventory = [0, 1, 2, 3, 4, 5]
	state.recycling_sorted = []
	state.bag_scraps = []
	main.start_challenge()
	main.open_station()
	await process_frame
	await process_frame
	for child in main.panel.get_children():
		if child is Button and not root.get_visible_rect().encloses(child.get_global_rect()):
			printerr("FAIL: controle fora da tela com sacola cheia: ", child.text)
			quit(1); return
	main.queue_free()
	print("PASS: comandos acessíveis com inventário de seis itens")
	quit()
