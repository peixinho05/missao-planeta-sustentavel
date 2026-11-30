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
	state.bag_unlocked = false
	state.save_path = "user://missing_capture_%d_%d/progress.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	main.start_challenge()
	main.select_waste(0)
	await create_timer(0.5).timeout
	var err := root.get_texture().get_image().save_png("res://../.tools/mission_save_failure.png")
	if err != OK:
		printerr("FAIL: captura da falha de salvamento: ", err); quit(1); return
	main.queue_free()
	print("PASS: captura de falha de salvamento da missão")
	quit()
