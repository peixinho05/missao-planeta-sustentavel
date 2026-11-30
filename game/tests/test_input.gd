extends SceneTree

var main: Node

func _initialize() -> void:
	call_deferred("run_test")

func frame() -> void:
	await process_frame
	await process_frame

func find_button(text: String) -> Button:
	for child in main.panel.get_children():
		if child is Button and child.text == text:
			return child
	return null

func click_button(text: String) -> bool:
	var button := find_button(text)
	if button == null:
		printerr("FAIL: botão não encontrado: ", text)
		return false
	var pos := button.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = pos
		event.global_position = pos
		root.push_input(event, true)
		await process_frame
	await frame()
	var viewport_size := Vector2(root.get_visible_rect().size)
	for child in main.panel.get_children():
		if child is Control:
			var rect: Rect2 = child.get_global_rect()
			if rect.end.x > viewport_size.x or rect.end.y > viewport_size.y:
				printerr("FAIL: controle fora da tela após ", text, ": ", child.name, " ", rect)
				return false
	return true

func click_target(button: Button) -> void:
	var pos := button.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = pos
		event.global_position = pos
		root.push_input(event, true)
		await process_frame
	await frame()

func finish_camera() -> void:
	if main.map_challenge and main.map_challenge.tween:
		main.map_challenge.tween.set_speed_scale(100.0)
		await main.map_challenge.tween.finished
	await frame()

func press_key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		root.push_input(event, true)
		await process_frame
	await frame()

func require(condition: bool, message: String) -> bool:
	if not condition:
		printerr("FAIL: ", message)
	return condition

func run_test() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	var state = root.get_node("GameState")
	state.coins = 0
	state.recycling_complete = false
	state.recycling_center = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.bag_unlocked = false
	state.recovered_materials = {}
	state.city_upgrades = []
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	if not await click_button("Explorar EcoVille") or not require(main.phase == "city", "clique não abriu cidade"):
		quit(1); return
	if not await click_button("Operação Cidade Limpa • +50 EcoPoints") or not require(main.phase == "challenge", "clique não abriu desafio no mapa"):
		quit(1); return
	await finish_camera()
	for index in [0, 1, 2, 3]:
		await click_target(main.map_challenge.waste_buttons[index])
	if not require(main.inventory == [0, 1, 2] and main.map_challenge.mode == "waste", "limite inicial de três"):
		quit(1); return
	for index in range(3):
		await click_target(main.map_challenge.scrap_buttons[index])
	if not require(main.bag_scraps.size() == 3 and not state.bag_unlocked, "retalhos antes da troca"):
		quit(1); return
	await click_target(main.map_challenge.quest_button)
	if not require(state.bag_unlocked and main.inventory_capacity() == 6 and main.bag_scraps.is_empty(), "troca não liberou sacola"):
		quit(1); return
	for index in [3, 4, 5]:
		await click_target(main.map_challenge.waste_buttons[index])
	if not require(main.inventory.size() == 6, "capacidade de seis"):
		quit(1); return
	await click_target(main.map_challenge.station_button)
	if not require(main.map_challenge.mode == "bins", "lixeira não abriu"):
		quit(1); return
	await finish_camera()
	var categories := ["Papel", "Plástico", "Vidro", "Metal", "Orgânico"]
	for index in range(6):
		if not await click_button("Escolher: " + main.ITEMS[index][0]):
			quit(1); return
		if index == 0:
			await click_target(main.map_challenge.bin_buttons[3])
			if not require(main.inventory.has(0) and main.sorted_items.is_empty() and state.recovered_materials.is_empty(), "erro removeu item ou gerou material"):
				quit(1); return
		var bin_index: int = categories.find(main.ITEMS[index][1])
		await click_target(main.map_challenge.bin_buttons[bin_index])
	if not require(state.coins == 50 and state.recycling_complete, "recompensa não concedida"):
		quit(1); return
	if not await click_button("Voltar à cidade") or not await click_button("Construir centro de coleta • 50 EcoPoints"):
		quit(1); return
	if not require(state.coins == 0 and state.recycling_center, "construção não instalada"):
		quit(1); return
	await frame()
	await click_target(main.center_marker)
	if not require(main.phase == "center", "clique no centro não abriu"):
		quit(1); return
	if not await click_button("Criar jardineira • 1 plástico + 1 orgânico"):
		quit(1); return
	if not require("jardineira" in state.city_upgrades and state.recovered_materials.get("Plástico", -1) == 0, "materiais não transformados"):
		quit(1); return
	if not await click_button("Voltar à cidade"):
		quit(1); return
	if not require(main.phase == "city", "retorno à cidade falhou"):
		quit(1); return
	if not await click_button("Operação Cidade Limpa • +30 EcoPoints"):
		quit(1); return
	await finish_camera()
	for index in range(6):
		await click_target(main.map_challenge.waste_buttons[index])
	if not require(main.inventory.size() == 6, "repetição não permitiu recolher itens"):
		quit(1); return
	await click_target(main.map_challenge.station_button)
	await finish_camera()
	for index in range(6):
		if not await click_button("Escolher: " + main.ITEMS[index][0]):
			quit(1); return
		await click_target(main.map_challenge.bin_buttons[categories.find(main.ITEMS[index][1])])
	if not require(state.coins == 30 and main.phase == "result", "repetição não concedeu 30 EcoPoints"):
		quit(1); return
	if not await click_button("Voltar à cidade") or not await click_button("Projetos para EcoVille"):
		quit(1); return
	if not await click_button("Campanha de conscientização na TV • 20 EcoPoints"):
		quit(1); return
	if not require(state.coins == 10 and "tv_campaign" in state.city_sim.projects, "compra com recompensa da coleta"):
		quit(1); return
	if not await click_button("Voltar à cidade"):
		quit(1); return
	print("PASS: coleta, repetição, centro e compra por cliques")
	main.show_menu()
	await frame()
	var focused := root.gui_get_focus_owner()
	if not require(focused is Button and focused.text == "Explorar EcoVille", "menu sem foco inicial"):
		quit(1); return
	await press_key(KEY_TAB)
	focused = root.gui_get_focus_owner()
	if not require(focused is Button and focused.text == "Como jogar", "Tab não avançou para ajuda"):
		quit(1); return
	await press_key(KEY_ENTER)
	if not require(find_button("Voltar") != null, "Enter não abriu ajuda"):
		quit(1); return
	print("PASS: foco inicial, Tab e Enter no menu")
	main.queue_free()
	quit()
