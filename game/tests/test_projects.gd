extends SceneTree
var main: Node
func _initialize() -> void:
	call_deferred("run_test")
func click_text(text: String) -> bool:
	var button: Button
	for child in main.panel.get_children():
		if child is Button and child.text == text: button = child; break
	if button == null:
		printerr("FAIL: botão não encontrado: ", text); return false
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
	for child in main.panel.get_children():
		if child is Control and child.get_global_rect().end.y > root.get_visible_rect().end.y:
			printerr("FAIL: controle fora da tela após ", text); return false
	return true
func run_test() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.coins = 0
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	main.show_city()
	await process_frame
	var before_position: float = main.cars[0].position.x
	main._process(1.0)
	if is_equal_approx(before_position, main.cars[0].position.x):
		printerr("FAIL: carros não se movimentam"); quit(1); return
	if not await click_text("Projetos para EcoVille"):
		quit(1); return
	if not await click_text("Ampliar a rede de energia solar • 20 EcoPoints"):
		quit(1); return
	if state.coins != 0 or not state.city_sim.projects.is_empty() or main.project_message.find("Faltam EcoPoints") < 0:
		printerr("FAIL: compra sem saldo não mostrou orientação"); quit(1); return
	state.coins = 100
	var before_day: int = state.city_sim.day
	main._process(13.0)
	if state.city_sim.day != before_day:
		printerr("FAIL: tempo não pausou durante projetos"); quit(1); return
	for title in ["Construir empresa de carros elétricos", "Campanha de conscientização na TV", "Ampliar a rede de energia solar", "Recuperar o rio", "Instalar captação de água da chuva"]:
		if not await click_text(title + " • 20 EcoPoints"): quit(1); return
	if state.city_sim.projects.size() != 5 or state.coins != 0:
		printerr("FAIL: projetos não ativados"); quit(1); return
	if not await click_text("Voltar à cidade"):
		quit(1); return
	if main.project_message != "":
		printerr("FAIL: mensagem antiga de saldo permaneceu"); quit(1); return
	if not await click_text("Passar 1 dia"):
		quit(1); return
	var first: Dictionary = state.city_sim.pollution()
	if first.vehicles >= 75 or first.community >= 70 or first.energy >= 80 or first.water >= 70 or state.city_sim.water_waste >= 70:
		printerr("FAIL: dia não atualizou fontes e água"); quit(1); return
	if not await click_text("Passar 1 dia"):
		quit(1); return
	var body: MeshInstance3D = main.cars[0].get_child(0)
	if body.material_override.albedo_color != Color("42b8dd"):
		printerr("FAIL: frota elétrica não mudou visualmente"); quit(1); return
	for title in ["Comandos", "EcoPoints e Limpeza"]:
		if not await click_text(title) or not await click_text("Voltar à cidade"):
			quit(1); return
	if not await click_text("Informações da EcoVille"):
		quit(1); return
	if main.simulation_label.text.find("Dia 2") < 0:
		printerr("FAIL: interface não atualizou dia"); quit(1); return
	main._process(main.DAY_SECONDS + 0.1)
	if state.city_sim.day != 3 or main.simulation_label.text.find("Dia 3") < 0:
		printerr("FAIL: avanço automático do dia"); quit(1); return
	var restored = load("res://scripts/core/game_state.gd").new()
	if not restored.load_progress() or restored.city_sim.to_dict() != state.city_sim.to_dict():
		printerr("FAIL: projetos ou dia não foram recuperados"); quit(1); return
	restored.free()
	print("PASS: projetos, carros, água, dias e interface")
	main.queue_free()
	quit()
