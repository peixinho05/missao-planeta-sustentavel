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
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.bag_unlocked = false
	main.start_challenge()
	await process_frame
	if not "guide_button" in main.map_challenge or not main.map_challenge.guide_button.visible:
		fail("Recic não está disponível durante a coleta"); return
	main.map_challenge.tween.set_speed_scale(100.0)
	await main.map_challenge.tween.finished
	await process_frame
	for target in main.map_challenge.waste_buttons + main.map_challenge.scrap_buttons + [main.map_challenge.quest_button, main.map_challenge.station_button]:
		if target.visible and main.map_challenge.guide_button.get_global_rect().intersects(target.get_global_rect()):
			fail("Recic cobre outro ponto interativo"); return
	var before: Dictionary = state._save_snapshot().duplicate(true)
	await process_frame
	var guide_pos: Vector2 = main.map_challenge.guide_button.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = guide_pos
		event.global_position = guide_pos
		root.push_input(event, true)
		await process_frame
	if not main.feedback.contains("Recic") or not main.feedback.to_lower().contains("reutilizar"):
		fail("Recic não apresenta orientação de reutilização"); return
	if state._save_snapshot() != before:
		fail("conversa alterou progresso"); return
	if not is_instance_valid(main.recic_dialog) or not main.recic_dialog.visible:
		fail("conversa não ficou visível"); return
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.physical_keycode = KEY_ENTER
		key.pressed = down
		root.push_input(key, true)
		await process_frame
	if main.recic_dialog.visible:
		fail("Enter não fechou conversa"); return
	main.map_challenge.waste_buttons[0].grab_focus()
	var reached := false
	for step in range(24):
		for down in [true, false]:
			var key := InputEventKey.new()
			key.keycode = KEY_TAB
			key.physical_keycode = KEY_TAB
			key.pressed = down
			root.push_input(key, true)
			await process_frame
		if root.gui_get_focus_owner() == main.map_challenge.guide_button:
			reached = true
			break
	if not reached: fail("Recic não é alcançável com Tab"); return
	var reached_panel := false
	var reached_quest := false
	for step in range(32):
		for down in [true, false]:
			var key := InputEventKey.new()
			key.keycode = KEY_TAB
			key.physical_keycode = KEY_TAB
			key.pressed = down
			root.push_input(key, true)
			await process_frame
		var focused := root.gui_get_focus_owner()
		if focused == main.map_challenge.quest_button: reached_quest = true
		if focused != null and focused.get_parent() == main.panel: reached_panel = true
		if reached_quest and reached_panel: break
	if not reached_panel or not reached_quest:
		fail("Tab não alcançou painel e missão da sacola"); return
	main.select_waste(0)
	main.open_station()
	if main.map_challenge.guide_button.visible:
		fail("Recic encobre os coletores"); return
	main.close_station()
	if not main.map_challenge.guide_button.visible:
		fail("Recic não voltou ao mapa"); return
	main.queue_free()
	print("PASS: Recic orienta, respeita progresso e permanece acessível")
	quit()
