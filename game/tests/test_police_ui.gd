extends SceneTree
var main: Node
func _initialize() -> void:
	call_deferred("run_test")
func click_control(button: Button) -> void:
	var pos := button.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = pos
		event.global_position = pos
		root.push_input(event, true)
		await process_frame
	await process_frame
func click_text(text: String) -> bool:
	for child in main.panel.get_children():
		if child is Button and child.text == text:
			await click_control(child)
			for control in main.panel.get_children():
				if control is Control and control.get_global_rect().end.y > root.get_visible_rect().end.y:
					printerr("FAIL: painel fora da tela"); return false
			return true
	printerr("FAIL: botão ausente: ", text)
	return false
func visible_forest() -> int:
	var count := 0
	for tree in main.forest_trees:
		if tree.get_node("Tree").visible: count += 1
	return count
func run_test() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	state.coins = 0
	state.recovered_materials = {}
	state.recycling_complete = true
	state.recycling_center = true
	main.show_city()
	await process_frame
	await process_frame
	if main.officers.size() != 1 or visible_forest() != 8 or not main.police_marker.visible:
		printerr("FAIL: delegacia ou floresta inicial"); quit(1); return
	var before: float = main.officers[0].position.x
	main._process(1.0)
	if is_equal_approx(before, main.officers[0].position.x):
		printerr("FAIL: policial não patrulha"); quit(1); return
	await click_control(main.police_marker)
	if main.phase != "police":
		printerr("FAIL: clique na delegacia"); quit(1); return
	if not await click_text("Evoluir para nível 1 • 20 EcoPoints"):
		quit(1); return
	if state.city_sim.police_level != 0:
		printerr("FAIL: evolução sem materiais"); quit(1); return
	state.coins = 90
	for title in ["Evoluir para nível 1 • 20 EcoPoints", "Evoluir para nível 2 • 30 EcoPoints", "Evoluir para nível 3 • 40 EcoPoints"]:
		if not await click_text(title): quit(1); return
	if state.city_sim.police_level != 3 or main.officers.size() != 4 or state.coins != 0:
		printerr("FAIL: equipe não ampliada"); quit(1); return
	if not await click_text("Voltar à cidade"):
		quit(1); return
	state.city_sim.forest_cover = 54.0
	main._update_simulation_visuals()
	if visible_forest() != 5:
		printerr("FAIL: árvores não refletem cobertura"); quit(1); return
	if not await click_text("Passar 1 dia"):
		quit(1); return
	if state.city_sim.forest_cover != 55.0 or visible_forest() != 6:
		printerr("FAIL: recuperação visual da floresta"); quit(1); return
	var restored = load("res://scripts/core/game_state.gd").new()
	if not restored.load_progress() or restored.city_sim.police_level != 3 or restored.city_sim.forest_cover != 55.0:
		printerr("FAIL: progresso da delegacia não foi recuperado"); quit(1); return
	restored.free()
	main.queue_free()
	print("PASS: acesso à delegacia, patrulhas, custos e evolução visual")
	quit()
