extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	await process_frame

func positions(main: Node) -> Array:
	var result := []
	for node in main.map_challenge.waste_nodes: result.append(node.position)
	return result

func scrap_positions(main: Node) -> Array:
	var result := []
	for node in main.map_challenge.scrap_nodes: result.append(node.position)
	return result

func finish_camera(main: Node) -> void:
	if main.map_challenge.tween and main.map_challenge.tween.is_running():
		main.map_challenge.tween.set_speed_scale(100.0)
		await main.map_challenge.tween.finished
	await process_frame

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.save_path = "user://daily_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.recycling_complete = false
	state.recycling_center = false
	state.city_upgrades = []
	main.show_city()
	main.start_challenge()
	await finish_camera(main)
	var day_zero := positions(main)
	var scraps_zero := scrap_positions(main)
	main.zoom_city_camera(1000)
	if main.camera.size > 30.0:
		fail("zoom distante demais sobrepõe resíduos à lixeira"); return
	main.camera.size = 19.0
	var before: Vector3 = main.camera.position
	await key(KEY_D)
	if main.camera.position.is_equal_approx(before): fail("D não move o mapa na coleta"); return
	var moved: Vector3 = main.camera.position
	var old_size: float = main.camera.size
	await key(KEY_E)
	if main.camera.size >= old_size: fail("zoom não funciona na coleta"); return
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	wheel.position = Vector2(1000, 650)
	var before_wheel: float = main.camera.size
	root.push_input(wheel, true)
	await process_frame
	if main.camera.size <= before_wheel: fail("roda do mouse não funciona na coleta"); return
	var moved_size: float = main.camera.size
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_RIGHT
	down.pressed = true
	down.position = Vector2(1000, 650)
	root.push_input(down, true)
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(1050, 670)
	motion.relative = Vector2(50, 20)
	root.push_input(motion, true)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_RIGHT
	up.position = motion.position
	root.push_input(up, true)
	await process_frame
	if main.camera.position.is_equal_approx(moved) or main.map_dragging:
		fail("arrastar o mapa não funcionou na coleta"); return
	moved = main.camera.position
	var point: Vector2 = main.map_challenge.waste_buttons[0].get_global_rect().get_center()
	for pressed in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = point
		click.global_position = point
		click.pressed = pressed
		root.push_input(click, true)
		await process_frame
	if main.inventory != [0]: fail("resíduo não recebeu clique após mover o mapa"); return
	main.open_station()
	await finish_camera(main)
	main.close_station()
	await finish_camera(main)
	if not main.camera.position.is_equal_approx(moved) or not is_equal_approx(main.camera.size, moved_size):
		fail("posição da coleta não foi restaurada após usar lixeira"); return
	main.show_city()
	main.start_challenge()
	await finish_camera(main)
	if positions(main) != day_zero or main.map_challenge.waste_nodes[0].visible:
		fail("retomar o mesmo dia mudou posições ou esqueceu item coletado"); return
	main.show_city()
	main._advance_city()
	if state.city_sim.day != 1: fail("avanço de dia não foi salvo"); return
	var city_positions := []
	for i in range(6):
		var city_item = main.city_objects.get_node_or_null("street_waste_%d" % i)
		city_positions.append(null if city_item == null else city_item.position)
	main.start_challenge()
	await finish_camera(main)
	var day_one := positions(main)
	var scraps_one := scrap_positions(main)
	if day_one == day_zero: fail("resíduos não mudaram de lugar com o dia"); return
	if scraps_one == scraps_zero: fail("retalhos não mudaram de lugar com o dia"); return
	for scrap in main.map_challenge.scrap_buttons:
		for target in main.map_challenge.waste_buttons + [main.map_challenge.station_button, main.map_challenge.quest_button, main.map_challenge.guide_button]:
			if scrap.get_global_rect().intersects(target.get_global_rect()):
				fail("retalho sobrepõe outro alvo da coleta"); return
	if main.map_challenge.waste_nodes[0].visible or main.inventory != [0]:
		fail("mudança de dia perdeu progresso"); return
	for i in range(1, 6):
		if city_positions[i] != day_one[i]: fail("cidade e coleta mostram posições diferentes"); return
	if day_one.duplicate().size() != 6: fail("quantidade de resíduos mudou"); return
	for i in range(6):
		if day_one.count(day_one[i]) != 1: fail("resíduos ocupam a mesma posição"); return
	main.show_city()
	if not state.save_progress(): fail("não salvou dia e inventário"); return
	state.city_sim.day = 0
	state.recycling_inventory = []
	if not state.load_progress() or state.city_sim.day != 1 or state.recycling_inventory != [0]:
		fail("dia e inventário não sobreviveram à recarga"); return
	main.start_challenge()
	await finish_camera(main)
	if positions(main) != day_one or scrap_positions(main) != scraps_one:
		fail("distribuição do mesmo dia mudou ao reabrir"); return
	main.queue_free()
	print("PASS: câmera na coleta e distribuição estável por dia")
	quit()
