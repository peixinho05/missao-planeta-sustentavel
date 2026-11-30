extends SceneTree
func _initialize() -> void: call_deferred("run_test")
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func frame() -> void:
	await process_frame
	await process_frame
func panel_button(main: Node, title: String) -> Button:
	for child in main.panel.get_children():
		if child is Button and child.text == title: return child
	return null
func click(target: Button) -> void:
	if target == null: fail("controle ausente"); return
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
	state.save_path = "user://solar_effect_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.recycling_complete = true
	state.recycling_center = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.water_actions = [0, 1, 2, 3]
	state.energy_actions = [0, 1, 2, 3]
	state.city_upgrades = []
	state.coins = 20
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	main.show_city()
	await frame()
	if main.city_objects.get_node_or_null("PainelSolar") != null:
		fail("painel aparece antes da instalação"); return
	var initial_pollution: int = state.city_sim.pollution().energy
	main.start_energy_mission()
	await frame()
	await click(panel_button(main, "Ampliar energia solar • 20 EcoPoints"))
	if main.city_objects.get_node_or_null("PainelSolar") == null or state.coins != 0:
		fail("instalação não criou painel identificável na cidade"); return
	if state.city_sim.pollution().energy != initial_pollution:
		fail("indicador mudou antes da simulação avançar"); return
	await click(panel_button(main, "Voltar à cidade"))
	main._advance_city()
	if state.city_sim.renewable_share != 10.0 or state.city_sim.pollution().energy >= initial_pollution:
		fail("projeto não melhorou indicador no dia seguinte"); return
	state.city_sim.renewable_share = 0
	state.city_sim.projects.clear()
	if not state.load_progress() or state.city_sim.renewable_share != 10.0 or "solar_grid" not in state.city_sim.projects:
		fail("efeito do projeto não persistiu"); return
	main.show_city()
	if main.city_objects.get_node_or_null("PainelSolar") == null:
		fail("painel não retornou após recarga"); return
	main.queue_free()
	print("PASS: painel solar, evolução da cidade e recarga")
	quit()
