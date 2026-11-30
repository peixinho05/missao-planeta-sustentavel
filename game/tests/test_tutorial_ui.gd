extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.save_path = "user://tutorial_ui_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.load_progress()
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.recovered_materials = {}
	state.bag_unlocked = false
	main.start_challenge()
	if main.tutorial_target != main.map_challenge.waste_buttons[0]: fail("resíduo sem destaque"); return
	main.select_waste(0)
	if main.tutorial_target != main.map_challenge.station_button: fail("lixeira sem destaque"); return
	main.open_station()
	if main.tutorial.step != "select" or main.tutorial_target == null: fail("seleção não guiada"); return
	main.select_inventory(0)
	if main.tutorial_target != null: fail("coletor marcado antes da escolha"); return
	main.choose_bin("Metal")
	if main.tutorial.step != "bin" or main.inventory != [0]: fail("erro mudou a etapa ou inventário"); return
	main.choose_bin("Papel")
	if main.tutorial.step != "practice" or main.tutorial_target != null: fail("prática independente não iniciou"); return
	main.repeat_tutorial()
	if main.tutorial.step != "collect": fail("repetição sem inventário"); return
	main.queue_free()
	print("PASS: tutorial integrado à coleta, erro e repetição")
	quit()
