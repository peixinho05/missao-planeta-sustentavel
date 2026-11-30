extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func find_button(main: Node, title: String) -> Button:
	for child in main.panel.get_children():
		if child is Button and child.text == title: return child
	return null

func mouse_event(pos: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = pos
	event.global_position = pos
	root.push_input(event, true)
	await process_frame

func drag(from: Vector2, to: Vector2) -> void:
	await mouse_event(from, true)
	var movement := InputEventMouseMotion.new()
	movement.position = to
	movement.global_position = to
	movement.relative = to - from
	movement.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(movement, true)
	await process_frame
	await process_frame
	await mouse_event(to, false)
	await process_frame

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.save_path = "user://drag_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.recycling_complete = false
	state.recycling_center = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.bag_unlocked = false
	state.recovered_materials = {}
	main.start_challenge()
	main.select_waste(0)
	main.open_station()
	main.map_challenge.tween.set_speed_scale(100.0)
	await main.map_challenge.tween.finished
	await process_frame
	await process_frame
	var item := find_button(main, "Escolher: Jornal")
	if item == null: fail("item de inventário não encontrado"); return
	var target: Button = main.map_challenge.bin_buttons[0]
	if target._can_drop_data(Vector2.ZERO, {"kind": "recycling_waste", "index": 0, "mission": 0}) or target._can_drop_data(Vector2.ZERO, "jornal"):
		fail("aceitou arraste inválido ou de outra missão"); return
	await drag(item.get_global_rect().get_center(), Vector2(1200, 680))
	if main.inventory != [0] or not main.sorted_items.is_empty():
		fail("soltar fora de um coletor alterou a coleta"); return
	item = find_button(main, "Escolher: Jornal")
	await drag(item.get_global_rect().get_center(), main.map_challenge.bin_buttons[3].get_global_rect().get_center())
	if main.inventory != [0] or not main.sorted_items.is_empty() or not state.recovered_materials.is_empty():
		fail("arraste ao coletor incorreto mudou a coleta"); return
	item = find_button(main, "✓ Jornal")
	if item == null: item = find_button(main, "Escolher: Jornal")
	await drag(item.get_global_rect().get_center(), main.map_challenge.bin_buttons[0].get_global_rect().get_center())
	if not main.inventory.is_empty() or main.sorted_items != [0] or state.recovered_materials.get("Papel") != 1:
		fail("arraste ao coletor correto não separou o item"); return
	var restored = load("res://scripts/core/game_state.gd").new()
	restored.save_path = state.save_path
	if not restored.load_progress() or restored.recycling_sorted != [0] or restored.recovered_materials.get("Papel") != 1:
		fail("arraste correto não foi salvo"); return
	restored.free()
	main.select_waste(1)
	main.open_station()
	main.map_challenge.tween.set_speed_scale(100.0)
	await main.map_challenge.tween.finished
	await process_frame
	state.save_path = "user://drag_missing_%d_%d/progress.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	item = find_button(main, "Escolher: Caixa de papelão")
	await drag(item.get_global_rect().get_center(), main.map_challenge.bin_buttons[0].get_global_rect().get_center())
	if main.inventory != [1] or main.sorted_items != [0] or state.recovered_materials.get("Papel") != 1 or not main.save_notice_panel.visible:
		fail("falha de salvamento no arraste não reverteu descarte"); return
	main.queue_free()
	print("PASS: arrastar, errar, separar e salvar")
	quit()
