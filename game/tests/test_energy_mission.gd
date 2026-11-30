extends SceneTree
func _initialize() -> void: call_deferred("run_test")
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func frame() -> void:
	await process_frame
	await process_frame
func button(main: Node, title: String) -> Button:
	for child in main.panel.get_children():
		if child is Button and child.text == title: return child
	return null
func click(target: Button) -> void:
	if target == null: fail("botão não encontrado"); return
	var p := target.get_global_rect().get_center()
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = p
		event.global_position = p
		event.pressed = down
		root.push_input(event, true)
		await process_frame
	await frame()
func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	var state = root.get_node("GameState")
	state.save_path = "user://energy_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.recycling_complete = true
	state.recycling_center = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.city_upgrades = []
	state.water_actions = []
	state.energy_actions = []
	state.coins = 0
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	if not state.has_method("complete_energy_action"):
		fail("progresso da missão de energia não implementado"); return
	main.show_city_projects()
	await frame()
	if button(main, "Ajudar Volt") != null:
		fail("energia liberada antes da missão de água"); return
	state.water_actions = [0, 1, 2, 3]
	main.show_city_projects()
	await frame()
	await click(button(main, "Ajudar Volt"))
	if main.phase != "energy" or main.energy_scene == null:
		fail("energia não abriu pelo posto de projetos"); return
	if not main.energy_feedback.contains("combustíveis"):
		fail("Volt não contextualizou o problema da energia"); return
	var has_safety := false
	for child in main.panel.get_children():
		if child is Label and child.text.contains("tomadas"): has_safety = true
	if not has_safety: fail("orientação sobre instalações reais ausente"); return
	if main.energy_scene.guided_index != 0:
		fail("luz inicial sem orientação visual"); return
	var old: Dictionary = state._save_snapshot().duplicate(true)
	await click(main.energy_scene.shadow_button)
	if state._save_snapshot() != old or not main.energy_feedback.to_lower().contains("sombra"):
		fail("local sombreado não deu orientação sem alterar progresso"); return
	button(main, "Voltar à cidade").grab_focus()
	var reached_shadow := false
	for attempt in range(12):
		for down in [true, false]:
			var tab := InputEventKey.new()
			tab.keycode = KEY_TAB
			tab.physical_keycode = KEY_TAB
			tab.pressed = down
			root.push_input(tab, true)
			await process_frame
		if root.gui_get_focus_owner() == main.energy_scene.shadow_button:
			reached_shadow = true
			break
	if not reached_shadow: fail("Tab não alcançou a escolha de sombra"); return
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.physical_keycode = KEY_ENTER
		key.pressed = down
		root.push_input(key, true)
		await process_frame
	if state._save_snapshot() != old or not main.energy_feedback.to_lower().contains("sombra"):
		fail("escolha de sombra por teclado alterou progresso"); return
	await click(button(main, "Ver demonstração"))
	if not "energy_demo_window" in main or not is_instance_valid(main.energy_demo_window) or not main.energy_demo_window.visible:
		fail("demonstração não abriu"); return
	main.energy_demo_tween.pause()
	main.energy_demo_tween.custom_step(1.2)
	if not main.energy_demo_light.text.contains("apagada"):
		fail("demonstração não animou a luz"); return
	for down in [true, false]:
		var enter := InputEventKey.new()
		enter.keycode = KEY_ENTER
		enter.physical_keycode = KEY_ENTER
		enter.pressed = down
		root.push_input(enter, true)
		await process_frame
	if main.energy_demo_window.visible or state._save_snapshot() != old:
		fail("demonstração alterou progresso ou não fechou"); return
	await click(button(main, "Repetir tutorial"))
	if not main.energy_practice_mode or main.energy_scene.guided_index != 0:
		fail("treino não iniciou"); return
	for i in range(4): await click(main.energy_scene.action_buttons[i])
	if state._save_snapshot() != old:
		fail("treino alterou progresso"); return
	await click(button(main, "Voltar à missão"))
	if main.energy_practice_mode or main.energy_scene.guided_index != 0:
		fail("treino não restaurou missão"); return
	state.save_store.blocked = true
	await click(main.energy_scene.object_buttons[0])
	if not state.energy_actions.is_empty() or state.coins != 0:
		fail("falha ao salvar guardou ação ou recompensa"); return
	state.save_store.blocked = false
	button(main, "Voltar à cidade").grab_focus()
	var reached := false
	for attempt in range(8):
		for down in [true, false]:
			var tab := InputEventKey.new()
			tab.keycode = KEY_TAB
			tab.physical_keycode = KEY_TAB
			tab.pressed = down
			root.push_input(tab, true)
			await process_frame
		if root.gui_get_focus_owner() == main.energy_scene.action_buttons[0]:
			reached = true
			break
	if not reached: fail("Tab não alcançou ações de energia"); return
	for down in [true, false]:
		var enter := InputEventKey.new()
		enter.keycode = KEY_ENTER
		enter.physical_keycode = KEY_ENTER
		enter.pressed = down
		root.push_input(enter, true)
		await process_frame
	if 0 not in state.energy_actions: fail("Enter não executou ação de energia"); return
	for i in range(1, 4):
		if i == 3:
			state.save_store.blocked = true
			await click(main.energy_scene.action_buttons[i])
			if i in state.energy_actions or state.coins != 0:
				fail("falha na última ação concedeu recompensa"); return
			state.save_store.blocked = false
		await click(main.energy_scene.action_buttons[i])
		if i not in state.energy_actions: fail("ação de energia não salva"); return
		if i < 3 and state.coins != 0: fail("recompensa antecipada"); return
	if state.coins != 20 or "solar_grid" in state.city_sim.projects:
		fail("recompensa ou projeto solar incorreto"); return
	if state.complete_energy_action(3) or state.coins != 20:
		fail("recompensa duplicada"); return
	var solar := button(main, "Ampliar energia solar • 20 EcoPoints")
	if solar == null: fail("melhoria solar não oferecida"); return
	state.coins = 0
	await click(solar)
	if state.coins != 0 or "solar_grid" in state.city_sim.projects or not main.energy_feedback.contains("Faltam"):
		fail("saldo insuficiente não foi tratado"); return
	state.coins = 20
	solar = button(main, "Ampliar energia solar • 20 EcoPoints")
	state.save_store.blocked = true
	await click(solar)
	if state.coins != 20 or "solar_grid" in state.city_sim.projects:
		fail("falha ao salvar instalou projeto"); return
	state.save_store.blocked = false
	await click(button(main, "Ampliar energia solar • 20 EcoPoints"))
	if state.coins != 0 or "solar_grid" not in state.city_sim.projects:
		fail("melhoria solar não instalada"); return
	if state.city_sim.renewable_share != 0:
		fail("projeto solar alterou a geração antes do avanço do dia"); return
	main.show_city()
	state.energy_actions = []
	state.city_sim.projects.clear()
	if not state.load_progress() or state.energy_actions.size() != 4 or "solar_grid" not in state.city_sim.projects:
		fail("progresso de energia não foi recuperado"); return
	var legacy: Dictionary = state._save_snapshot().duplicate(true)
	legacy.erase("energy_actions")
	var probe = load("res://scripts/core/game_state.gd").new()
	if not probe._apply_save_data(legacy) or not probe.energy_actions.is_empty():
		fail("progresso anterior incompatível"); return
	probe.free()
	state.energy_actions = []
	main.start_energy_mission()
	await frame()
	for i in range(4): await click(main.energy_scene.action_buttons[i])
	if state.coins != 20 or button(main, "Ampliar energia solar • 20 EcoPoints") != null:
		fail("projeto solar anterior foi cobrado ou duplicado"); return
	main.queue_free()
	print("PASS: Volt, energia, projeto solar e persistência")
	quit()
