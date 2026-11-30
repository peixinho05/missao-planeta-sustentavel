extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func press_key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		root.push_input(event, true)
		await process_frame
	await process_frame

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.recycling_inventory = [2]
	state.recycling_sorted = []
	state.bag_unlocked = false
	main.start_challenge()
	main.open_station()
	await process_frame
	await process_frame
	if root.gui_get_focus_owner() in main.map_challenge.bin_buttons:
		fail("um coletor recebeu foco ao abrir a lixeira"); return
	main.select_inventory(2)
	await process_frame
	await process_frame
	if root.gui_get_focus_owner() in main.map_challenge.bin_buttons:
		fail("primeiro coletor recebeu foco ao escolher um item"); return
	if main.tutorial_target in main.map_challenge.bin_buttons:
		fail("tutorial marcou uma resposta antes da escolha"); return
	if not main.selected or main.item_index != 2:
		fail("item não permaneceu selecionado"); return
	await press_key(KEY_TAB)
	if root.gui_get_focus_owner() not in main.map_challenge.bin_buttons:
		fail("Tab não permite escolher um coletor"); return
	await press_key(KEY_TAB)
	if root.gui_get_focus_owner() != main.map_challenge.bin_buttons[1]:
		fail("teclado não alcançou coletor de plástico"); return
	main.queue_free()
	print("PASS: nenhuma lixeira é marcada automaticamente; Tab permite escolher")
	quit()
