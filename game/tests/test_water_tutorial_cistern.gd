extends SceneTree

func _initialize() -> void: call_deferred("run_test")
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func frame() -> void:
	await process_frame
	await process_frame

func click(target: Button) -> void:
	if target == null: fail("botão não encontrado"); return
	var point := target.get_global_rect().get_center()
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.global_position = point
		event.pressed = down
		root.push_input(event, true)
		await process_frame
	await frame()

func panel_button(main: Node, title: String) -> Button:
	for child in main.panel.get_children():
		if child is Button and child.text == title: return child
	return null

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	var state = root.get_node("GameState")
	state.save_path = "user://water_tutorial_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.coins = 0
	state.recycling_complete = true
	state.recycling_center = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.water_actions = []
	state.city_upgrades = []
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	main.start_water_mission()
	await frame()
	if not "guided_index" in main.water_scene or main.water_scene.guided_index != 0:
		fail("primeira ação não tem orientação visual"); return
	var before_demo: Dictionary = state._save_snapshot().duplicate(true)
	await click(panel_button(main, "Ver demonstração"))
	if not "water_demo_window" in main or not is_instance_valid(main.water_demo_window) or not main.water_demo_window.visible:
		fail("demonstração de água não abriu"); return
	if state._save_snapshot() != before_demo:
		fail("demonstração alterou o progresso"); return
	main.water_demo_tween.pause()
	main.water_demo_tween.custom_step(1.2)
	if not main.water_demo_tap.text.contains("fechada") or main.water_demo_drop.modulate.a >= 1.0:
		fail("demonstração não animou o fechamento da torneira"); return
	for down in [true, false]:
		var enter := InputEventKey.new()
		enter.keycode = KEY_ENTER
		enter.physical_keycode = KEY_ENTER
		enter.pressed = down
		root.push_input(enter, true)
		await process_frame
	if main.water_demo_window.visible: fail("Enter não fechou demonstração"); return
	await click(main.water_scene.object_buttons[0])
	if state.water_actions != [0] or main.water_scene.guided_index != -1:
		fail("ação guiada não iniciou prática independente"); return
	var before: Dictionary = state._save_snapshot().duplicate(true)
	await click(panel_button(main, "Repetir tutorial"))
	if not main.water_practice_mode or main.water_scene.guided_index != 0:
		fail("tutorial não abriu prática repetível"); return
	for index in range(4): await click(main.water_scene.action_buttons[index])
	if state._save_snapshot() != before:
		fail("prática repetida alterou progresso ou recompensa"); return
	await click(panel_button(main, "Voltar à missão"))
	if main.water_practice_mode or state.water_actions != [0]:
		fail("voltar da prática alterou missão"); return
	for index in range(1, 4): await click(main.water_scene.action_buttons[index])
	if state.coins != 20 or state.water_actions.size() != 4:
		fail("conclusão ou recompensa incorreta"); return
	var cistern := panel_button(main, "Instalar cisterna • 20 EcoPoints")
	if cistern == null: fail("conclusão não ofereceu cisterna"); return
	state.coins = 0
	await click(cistern)
	if state.coins != 0 or "rain_capture" in state.city_sim.projects or not main.water_feedback.contains("Faltam"):
		fail("saldo insuficiente não foi tratado"); return
	state.coins = 20
	cistern = panel_button(main, "Instalar cisterna • 20 EcoPoints")
	state.save_store.blocked = true
	await click(cistern)
	if state.coins != 20 or "rain_capture" in state.city_sim.projects:
		fail("falha de salvamento instalou ou cobrou cisterna"); return
	state.save_store.blocked = false
	await click(panel_button(main, "Instalar cisterna • 20 EcoPoints"))
	if state.coins != 0 or "rain_capture" not in state.city_sim.projects:
		fail("cisterna não instalada por meio da missão"); return
	if main.city_objects.get_node_or_null("Cisterna") == null:
		fail("cisterna não apareceu no cenário da cidade"); return
	if panel_button(main, "Instalar cisterna • 20 EcoPoints") != null:
		fail("cisterna oferecida novamente"); return
	main.show_city()
	state.city_sim.projects.clear()
	if not state.load_progress() or "rain_capture" not in state.city_sim.projects:
		fail("instalação não persistiu"); return
	main.start_water_mission()
	await frame()
	if panel_button(main, "Instalar cisterna • 20 EcoPoints") != null or state.coins != 0:
		fail("cisterna já instalada foi cobrada novamente"); return
	main.show_city()
	state.water_actions = []
	main.start_water_mission()
	await frame()
	for index in range(4): await click(main.water_scene.action_buttons[index])
	if state.coins != 20 or panel_button(main, "Instalar cisterna • 20 EcoPoints") != null:
		fail("projeto instalado antes da missão foi cobrado ou duplicado"); return
	main.queue_free()
	print("PASS: tutorial de água repetível e cisterna integrada")
	quit()
