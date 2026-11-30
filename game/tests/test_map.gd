extends SceneTree
func _initialize() -> void:
	call_deferred("run_test")
func press_key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		root.push_input(event, true)
		await process_frame
	await process_frame
func press_enter() -> void:
	await press_key(KEY_ENTER)
func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.bag_unlocked = false
	main.start_challenge()
	await process_frame
	if not root.gui_get_focus_owner() == main.map_challenge.waste_buttons[0]:
		printerr("FAIL: foco inicial no resíduo"); quit(1); return
	await press_enter()
	if main.inventory != [0] or main.map_challenge.mode != "waste":
		printerr("FAIL: teclado não recolheu resíduo no mapa"); quit(1); return
	if root.gui_get_focus_owner() == null:
		printerr("FAIL: foco perdido após coletar resíduo"); quit(1); return
	await press_enter()
	if main.inventory != [0, 1]:
		printerr("FAIL: segundo resíduo não coletado"); quit(1); return
	await press_enter()
	if main.inventory != [0, 1, 2] or root.gui_get_focus_owner() != main.map_challenge.station_button:
		printerr("FAIL: foco não chegou à lixeira após encher o inventário"); quit(1); return
	await press_enter()
	if main.map_challenge.mode != "bins" or main.map_challenge.tween == null:
		printerr("FAIL: teclado não abriu lixeira com animação"); quit(1); return
	main.map_challenge.tween.set_speed_scale(100.0)
	await main.map_challenge.tween.finished
	await process_frame
	if not is_equal_approx(main.camera.size, 10.5):
		printerr("FAIL: câmera não terminou aproximação"); quit(1); return
	await press_enter()
	if not main.selected:
		printerr("FAIL: teclado não selecionou item do inventário"); quit(1); return
	await press_key(KEY_TAB)
	await press_enter()
	if main.inventory != [1, 2] or main.sorted_items != [0]:
		printerr("FAIL: teclado não selecionou coletor de papel"); quit(1); return
	await press_enter()
	await press_key(KEY_TAB)
	await press_enter()
	if main.inventory != [2] or main.sorted_items != [0, 1]:
		printerr("FAIL: teclado não descartou o segundo item"); quit(1); return
	print("PASS: coleta, lixeira, zoom e escolha por teclado")
	main.queue_free()
	quit()
