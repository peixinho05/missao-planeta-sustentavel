extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.bag_unlocked = false
	main.start_challenge()
	main.map_challenge.tween.set_speed_scale(100.0)
	await main.map_challenge.tween.finished
	await process_frame
	var before: Dictionary = state._save_snapshot().duplicate(true)
	var character_pos: Vector2 = main.camera.unproject_position(main.map_challenge.guide_node.global_position + Vector3(0, 0.5, 0))
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = character_pos
		event.global_position = character_pos
		root.push_input(event, true)
		await process_frame
	var dialogue: Node = main.get_node_or_null("RecicDialogue")
	if dialogue == null or not dialogue.visible:
		fail("clicar no corpo de Recic não abriu conversa visível"); return
	if state._save_snapshot() != before:
		fail("conversa alterou progresso"); return
	if not dialogue.dialog_text.to_lower().contains("reutilizar"):
		fail("conversa de Recic não traz orientação"); return
	if dialogue.size.y > root.get_visible_rect().size.y or dialogue.size.x > root.get_visible_rect().size.x:
		fail("conversa ficou maior que a janela"); return
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ENTER
		event.physical_keycode = KEY_ENTER
		event.pressed = down
		root.push_input(event, true)
		await process_frame
	await process_frame
	if dialogue.visible: fail("Enter não fechou conversa"); return
	if main.phase != "challenge": fail("fechar conversa saiu da coleta"); return
	main.queue_free()
	print("PASS: clique em Recic abre conversa e preserva a coleta")
	quit()
