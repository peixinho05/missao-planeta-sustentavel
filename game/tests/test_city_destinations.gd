extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func click_control(control: Control) -> void:
	var position := control.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = position
		event.global_position = position
		root.push_input(event, true)
		await process_frame

func press_key(key: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = pressed
		root.push_input(event, true)
		await process_frame

func find_button(main: Node, title: String) -> Button:
	for child in main.panel.get_children():
		if child is Button and child.text == title: return child
	return null

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	state.coins = 0
	state.recycling_center = false
	main.show_city()
	await process_frame
	await process_frame
	if not "home_marker" in main or not "energy_marker" in main:
		fail("pontos de casa e energia ausentes"); return
	if not main.home_marker.visible or not main.energy_marker.visible:
		fail("pontos não aparecem na vista inicial"); return
	state.recycling_complete = true
	state.recycling_center = true
	for zoom in [13.0, 24.0, 34.0]:
		main.camera.size = zoom
		for x in [-8.0, -4.0, 0.0, 4.0, 8.0]:
			for y in [-4.0, 0.0, 4.0]:
				main.camera.position = Vector3(14, 17, 14)
				main.move_city_camera(Vector2(x, y))
				main._process(0.0)
				for marker in [main.plaza_marker, main.center_marker, main.police_marker, main.energy_marker]:
					if main.home_marker.visible and marker.visible and main.home_marker.get_global_rect().intersects(marker.get_global_rect()):
						fail("marcador da casa sobrepõe outro ponto"); return
				for marker in [main.plaza_marker, main.center_marker, main.police_marker]:
					if main.energy_marker.visible and marker.visible and main.energy_marker.get_global_rect().intersects(marker.get_global_rect()):
						fail("marcador de energia sobrepõe outro ponto"); return
	state.recycling_complete = false
	state.recycling_center = false
	main.camera.position = Vector3(14, 17, 14)
	main.camera.size = 24.0
	main._process(0.0)
	var visited: Array = []
	for step in range(30):
		await press_key(KEY_TAB)
		var focused := root.gui_get_focus_owner()
		if focused == main.home_marker and "home" not in visited: visited.append("home")
		if focused == main.energy_marker and "energy" not in visited: visited.append("energy")
		if visited.size() == 2: break
	if visited.size() != 2:
		fail("não foi possível alcançar casa e energia com Tab"); return
	var focused_destination := root.gui_get_focus_owner()
	await press_key(KEY_ENTER)
	if focused_destination == main.home_marker and main.phase != "home":
		fail("Enter não abriu a casa"); return
	if focused_destination == main.energy_marker and main.phase != "projects":
		fail("Enter não abriu energia"); return
	main.show_city()
	await process_frame
	main.move_city_camera(Vector2(20, 20))
	main._process(0.0)
	var reached_panel := false
	for step in range(30):
		await press_key(KEY_TAB)
		var focused := root.gui_get_focus_owner()
		if focused != null and focused.get_parent() == main.panel:
			reached_panel = true
			break
	if not reached_panel:
		fail("foco não retornou ao painel após mover a câmera"); return
	main.camera.position = Vector3(14, 17, 14)
	main._process(0.0)
	var previous: Dictionary = state.city_sim.to_dict()
	await click_control(main.home_marker)
	if main.phase != "home" or find_button(main, "Ver projetos de EcoVille") == null:
		fail("casa não abriu informações e projetos"); return
	if state.city_sim.to_dict() != previous or state.coins != 0:
		fail("visitar casa alterou a cidade"); return
	await click_control(find_button(main, "Ver projetos de EcoVille"))
	if main.phase != "projects" or find_button(main, "Recuperar o rio • 20 EcoPoints") == null:
		fail("casa não abriu projetos de água"); return
	await click_control(find_button(main, "Voltar à cidade"))
	await process_frame
	await click_control(main.energy_marker)
	if main.phase != "projects" or find_button(main, "Ampliar a rede de energia solar • 20 EcoPoints") == null:
		fail("energia não abriu os projetos existentes"); return
	if main.home_marker.visible or main.energy_marker.visible:
		fail("marcadores permanecem sobre a tela de projetos"); return
	if state.city_sim.to_dict() != previous or state.coins != 0:
		fail("visitar energia alterou a cidade"); return
	main.queue_free()
	print("PASS: casa e energia dão acesso aos projetos sem alterar progresso")
	quit()
