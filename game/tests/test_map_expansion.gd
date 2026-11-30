extends SceneTree
func _initialize() -> void:
	call_deferred("run_test")
func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	await process_frame
func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	state.city_sim.forest_cover = 60.0
	state.city_sim.police_level = 2
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.recycling_complete = true
	state.recycling_center = true
	main.show_city()
	await process_frame
	if not main.has_method("move_city_camera") or main.terrain_mesh.mesh.size != Vector3(32, 0.5, 20):
		printerr("FAIL: mapa ampliado ou navegação ausente"); quit(1); return
	if main.forest_trees.size() != 10 or main.forest_trees[9].position.x < 14.0 or main.officers.size() != 3:
		printerr("FAIL: floresta ou patrulhas na área ampliada"); quit(1); return
	main.move_city_camera(Vector2(6, 0))
	main._process(0.0)
	var hud_rect: Rect2 = main.panel.get_parent().get_global_rect()
	if not main.center_marker.get_global_rect().intersects(hud_rect) or main.center_marker.visible:
		printerr("FAIL: marcador do centro não foi ocultado ao sobrepor painel"); quit(1); return
	if main.police_marker.visible and main.police_marker.get_global_rect().intersects(hud_rect):
		printerr("FAIL: marcador da delegacia encobre botões do painel"); quit(1); return
	var day_button: Button
	for control in main.panel.get_children():
		if control is Button and control.text == "Passar 1 dia": day_button = control; break
	if day_button == null:
		printerr("FAIL: botão de avançar dia ausente"); quit(1); return
	var button_pos := day_button.get_global_rect().get_center()
	for pressed in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		click.position = button_pos
		click.global_position = button_pos
		root.push_input(click, true)
		await process_frame
	if state.city_sim.day != 1:
		printerr("FAIL: painel inacessível ao navegar"); quit(1); return
	await key(KEY_R)
	var initial: Vector3 = main.camera.position
	await key(KEY_D)
	if main.camera.position.is_equal_approx(initial):
		printerr("FAIL: tecla D não move o mapa"); quit(1); return
	await key(KEY_Q)
	if not is_equal_approx(main.camera.size, 26.0):
		printerr("FAIL: tecla Q não afasta a câmera"); quit(1); return
	await key(KEY_R)
	if not main.camera.position.is_equal_approx(initial) or not is_equal_approx(main.camera.size, 24.0):
		printerr("FAIL: tecla R não centraliza"); quit(1); return
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	wheel.position = Vector2(1000, 650)
	root.push_input(wheel, true)
	await process_frame
	if not is_equal_approx(main.camera.size, 22.0):
		printerr("FAIL: roda não aproxima"); quit(1); return
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_RIGHT
	down.pressed = true
	down.position = Vector2(1000, 650)
	root.push_input(down, true)
	var drag := InputEventMouseMotion.new()
	drag.position = Vector2(1050, 670)
	drag.relative = Vector2(50, 20)
	root.push_input(drag, true)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_RIGHT
	up.position = drag.position
	up.pressed = false
	root.push_input(up, true)
	await process_frame
	if main.camera.position.is_equal_approx(initial) or main.map_dragging:
		printerr("FAIL: arrastar mapa com botão direito"); quit(1); return
	main.move_city_camera(Vector2(10000, 10000))
	var offset: Vector3 = main.camera.position - Vector3(14, 17, 14)
	if absf(offset.x) > 10.001 or absf(offset.z) > 6.001:
		printerr("FAIL: limite do mapa"); quit(1); return
	main.zoom_city_camera(1000)
	if main.camera.size != 34.0:
		printerr("FAIL: limite de zoom afastado"); quit(1); return
	main.zoom_city_camera(-1000)
	if main.camera.size != 13.0:
		printerr("FAIL: limite de zoom próximo"); quit(1); return
	await key(KEY_R)
	main.move_city_camera(Vector2(3, 2))
	main.zoom_city_camera(4)
	var saved_position: Vector3 = main.camera.position
	var saved_size: float = main.camera.size
	main.start_challenge()
	if not main.camera.position.is_equal_approx(Vector3(14, 17, 14)) or main.camera.size != 19.0:
		printerr("FAIL: missão não enquadrou a coleta"); quit(1); return
	await process_frame
	await process_frame
	var target: Button = main.map_challenge.waste_buttons[0]
	var waste_pos := target.get_global_rect().get_center()
	for pressed in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		click.position = waste_pos
		click.global_position = waste_pos
		root.push_input(click, true)
		await process_frame
	if main.inventory != [0]:
		printerr("FAIL: coleta não recebeu clique após navegar"); quit(1); return
	main.show_city()
	if not main.camera.position.is_equal_approx(saved_position) or main.camera.size != saved_size:
		printerr("FAIL: posição da cidade não foi restaurada"); quit(1); return
	if state.city_sim.forest_cover != 59.0 or state.city_sim.police_level != 2:
		printerr("FAIL: navegação alterou a simulação"); quit(1); return
	print("PASS: mapa maior, câmera, entrada e retorno da missão")
	main.queue_free()
	quit()
