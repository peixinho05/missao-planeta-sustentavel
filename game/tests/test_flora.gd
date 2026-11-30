extends "res://tests/test_s3_journey.gd"

func run_test() -> void:
	state = root.get_node("GameState")
	state.save_path = "user://flora_%d.json" % Time.get_ticks_usec()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	await click(button("Explorar EcoVille"))
	await click(button("Diário do Guardião"))
	await click(button("Cidade Verde • visitar Flora"))
	await click(button("Regador"))
	await click(button("Ipê • terra livre"))
	if state.garden != [0,0,0]: fail("regou terra vazia"); return
	await click(button("Muda"))
	var preview = main.panel.get_child(1)
	var point: Vector2 = preview.global_position + Vector2(75, 56)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = point
		event.global_position = point
		root.push_input(event, true)
		await process_frame
	await frame()
	if state.garden[0] != 1: fail("canteiro ilustrado sem interação"); return
	for plant in ["Pitangueira", "Quaresmeira"]:
		await click(button(plant + " • terra livre"))
	await click(button("Regador"))
	for plant in ["Ipê", "Pitangueira"]:
		await click(button(plant + " • muda plantada"))
	state.save_store.blocked = true
	await click(button("Quaresmeira • muda plantada"))
	if state.coins != 0 or state.garden[2] != 1: fail("falha pagou recompensa"); return
	state.save_store.blocked = false
	await click(button("Quaresmeira • muda plantada"))
	await click(button("Quaresmeira • árvore cuidada"))
	if not state.load_progress() or state.garden != [2,2,2] or state.coins != 15:
		fail("recompensa ou persistência"); return
	print("PASS: Flora, plantio, cuidado, erro, recompensa única e recarga")
	quit()
