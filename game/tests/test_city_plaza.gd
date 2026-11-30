extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func click_at(position: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = position
		event.global_position = position
		root.push_input(event, true)
		await process_frame

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.recycling_complete = false
	state.recycling_center = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	main.show_city()
	await process_frame
	await process_frame
	if not "plaza_marker" in main:
		fail("ponto de coleta no mapa ausente"); return
	if not main.plaza_marker.visible:
		fail("ponto de coleta não aparece no mapa inicial"); return
	if main.plaza_marker.get_global_rect().intersects(main.panel.get_parent().get_global_rect()):
		fail("marcador encobre o painel"); return
	var fallback := false
	for control in main.panel.get_children():
		if control is Button and control.text.begins_with("Operação Cidade Limpa"):
			fallback = true
	if not fallback:
		fail("acesso alternativo por botão foi perdido"); return
	state.recycling_complete = true
	state.recycling_center = true
	for zoom in [13.0, 24.0, 34.0]:
		main.camera.size = zoom
		for offset in [Vector2.ZERO, Vector2(5, 0), Vector2(-5, 0), Vector2(0, 4), Vector2(0, -4)]:
			main.camera.position = Vector3(14, 17, 14)
			main.move_city_camera(offset)
			main._process(0.0)
			for marker in [main.center_marker, main.police_marker]:
				if main.plaza_marker.visible and marker.visible and main.plaza_marker.get_global_rect().intersects(marker.get_global_rect()):
					fail("marcador da praça sobrepõe outro ponto da cidade"); return
	state.recycling_complete = false
	state.recycling_center = false
	main.camera.position = Vector3(14, 17, 14)
	main.camera.size = 24.0
	main._process(0.0)
	await click_at(main.plaza_marker.get_global_rect().get_center())
	if main.phase != "challenge" or main.map_challenge == null:
		fail("clique na praça não abriu a coleta"); return
	if main.plaza_marker.visible:
		fail("marcador da cidade sobrepõe a missão"); return
	if state.recycling_complete or not main.inventory.is_empty():
		fail("entrada alterou progresso"); return
	main.show_city()
	await process_frame
	if not main.plaza_marker.visible:
		fail("marcador não voltou ao retornar à cidade"); return
	main.queue_free()
	print("PASS: praça abre coleta no mapa e preserva progresso")
	quit()
