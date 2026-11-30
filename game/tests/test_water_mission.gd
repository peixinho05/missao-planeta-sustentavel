extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func click(target: Button) -> void:
	var point := target.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.global_position = point
		event.pressed = pressed
		root.push_input(event, true)
		await process_frame
	await process_frame

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.save_path = "user://water_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.coins = 0
	state.recycling_center = false
	state.recycling_complete = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.city_upgrades = []
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	if not state.has_method("complete_water_action"):
		fail("progresso das ações de água não implementado"); return
	main.show_home()
	await process_frame
	await process_frame
	for child in main.panel.get_children():
		if child is Button and child.text == "Ajudar Gota":
			fail("missão de água liberada antes da coleta"); return
	main.start_water_mission()
	if main.phase == "water": fail("acesso direto ignorou a coleta"); return
	state.recycling_complete = true
	main.show_home()
	await process_frame
	await process_frame
	var start: Button
	for child in main.panel.get_children():
		if child is Button and child.text == "Ajudar Gota": start = child
	if start == null: fail("casa não abre missão de água"); return
	await click(start)
	if main.phase != "water" or main.water_scene == null:
		fail("missão de água não abriu: " + main.phase); return
	if main.water_scene.action_buttons.size() != 4: fail("cenário não oferece quatro ações"); return
	if not "object_buttons" in main.water_scene or main.water_scene.object_buttons.size() != 4:
		fail("objetos da casa não são interativos"); return
	state.save_store.blocked = true
	await click(main.water_scene.object_buttons[0])
	if not state.water_actions.is_empty() or state.coins != 0:
		fail("falha ao salvar manteve ação ou recompensa"); return
	state.save_store.blocked = false
	var back: Button
	for child in main.panel.get_children():
		if child is Button and child.text == "Voltar à cidade": back = child
	if back == null: fail("saída da missão ausente"); return
	back.grab_focus()
	var reached := false
	for attempt in range(8):
		for pressed in [true, false]:
			var tab := InputEventKey.new()
			tab.keycode = KEY_TAB
			tab.physical_keycode = KEY_TAB
			tab.pressed = pressed
			root.push_input(tab, true)
			await process_frame
		if root.gui_get_focus_owner() == main.water_scene.action_buttons[0]:
			reached = true
			break
	if not reached: fail("Tab não alcança as ações da casa"); return
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ENTER
		event.physical_keycode = KEY_ENTER
		event.pressed = pressed
		root.push_input(event, true)
		await process_frame
	if 0 not in state.water_actions: fail("Enter não executa ação de água"); return
	for index in range(1, 4):
		if index == 3:
			state.save_store.blocked = true
			await click(main.water_scene.action_buttons[index])
			if state.coins != 0 or index in state.water_actions or state.city_sim.water_waste != 70.0:
				fail("falha ao salvar última ação concedeu recompensa"); return
			state.save_store.blocked = false
		await click(main.water_scene.object_buttons[index] if index == 1 else main.water_scene.action_buttons[index])
		if index not in state.water_actions:
			fail("ação não foi salva: %d" % index); return
		if index == 3 and not main.water_feedback.to_lower().contains("consertou"):
			fail("reparo simulado por pessoa adulta não foi apresentado"); return
		if index < 3 and state.coins != 0:
			fail("recompensa antecipada"); return
	if state.coins != 20: fail("recompensa única não concedida"); return
	if state.city_sim.water_waste != 65.0: fail("missão não melhorou indicador fictício de água"); return
	if state.complete_water_action(3) or state.coins != 20:
		fail("ação duplicada gerou recompensa"); return
	main.show_city()
	state.water_actions = []
	state.coins = 0
	if not state.load_progress() or state.water_actions.size() != 4 or state.coins != 20 or state.city_sim.water_waste != 65.0:
		fail("missão e recompensa não sobreviveram à recarga"); return
	var legacy: Dictionary = state._save_snapshot().duplicate(true)
	legacy.erase("water_actions")
	var probe = load("res://scripts/core/game_state.gd").new()
	if not probe._apply_save_data(legacy) or not probe.water_actions.is_empty():
		fail("salvamento antigo incompatível"); return
	legacy["water_actions"] = [0, 0]
	if probe._apply_save_data(legacy): fail("ações duplicadas aceitas no salvamento"); return
	probe.free()
	var efficient = load("res://scripts/core/game_state.gd").new()
	efficient.save_path = state.save_path + ".low_water"
	efficient.water_actions = [0, 1, 2]
	efficient.city_sim.water_waste = 10.0
	if not efficient.complete_water_action(3) or efficient.city_sim.water_waste != 10.0:
		fail("melhoria piorou um indicador já abaixo do limite"); return
	efficient.free()
	main.show_home()
	await process_frame
	await process_frame
	await click(start if is_instance_valid(start) and start.is_inside_tree() else find_start(main))
	if main.water_scene == null or not main.water_scene.action_buttons[0].disabled:
		fail("missão concluída não foi restaurada"); return
	main.queue_free()
	print("PASS: Gota, quatro ações, persistência e recompensa única")
	quit()

func find_start(main: Node) -> Button:
	for child in main.panel.get_children():
		if child is Button and child.text == "Ajudar Gota": return child
	return null
