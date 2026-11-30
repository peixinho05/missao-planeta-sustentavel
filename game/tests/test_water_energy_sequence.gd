extends SceneTree
func _initialize() -> void: call_deferred("run_test")
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func frame() -> void:
	await process_frame
	await process_frame
func find_button(main: Node, title: String) -> Button:
	for child in main.panel.get_children():
		if child is Button and child.text == title: return child
	return null
func click(target: Button) -> void:
	if target == null: fail("botão da sequência ausente"); return
	var point := target.get_global_rect().get_center()
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = point
		e.global_position = point
		e.pressed = down
		root.push_input(e, true)
		await process_frame
	await frame()
func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	var state = root.get_node("GameState")
	state.save_path = "user://water_energy_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.recycling_complete = true
	state.recycling_center = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.water_actions = []
	state.energy_actions = []
	state.city_upgrades = []
	state.coins = 0
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	main.show_home()
	await frame()
	await click(find_button(main, "Ajudar Gota"))
	for i in range(4): await click(main.water_scene.action_buttons[i])
	if state.water_actions.size() != 4 or state.coins != 20:
		fail("missão de água não liberou sequência"); return
	await click(find_button(main, "Voltar à cidade"))
	await click(find_button(main, "Projetos para EcoVille"))
	await click(find_button(main, "Ajudar Volt"))
	if main.phase != "energy": fail("energia não desbloqueou após água"); return
	for i in range(4): await click(main.energy_scene.action_buttons[i])
	if state.coins != 40 or state.energy_actions.size() != 4:
		fail("recompensas ou ações não integradas"); return
	await click(find_button(main, "Ver certificado"))
	if main.phase != "certificate": fail("certificado não abriu ao concluir energia"); return
	await click(find_button(main, "Continuar explorando"))
	await click(find_button(main, "Projetos para EcoVille"))
	await click(find_button(main, "Ajudar Volt"))
	await click(find_button(main, "Ampliar energia solar • 20 EcoPoints"))
	await click(find_button(main, "Voltar à cidade"))
	state.energy_actions = []
	state.water_actions = []
	state.city_sim.projects.clear()
	if not state.load_progress() or state.energy_actions.size() != 4 or state.water_actions.size() != 4 or state.coins != 20 or "solar_grid" not in state.city_sim.projects:
		fail("sequência não persistiu"); return
	main.queue_free()
	print("PASS: sequência água, energia, melhoria e recarga")
	quit()
