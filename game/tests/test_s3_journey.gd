extends SceneTree

var main: Node
var state: Node

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func frame() -> void:
	await process_frame
	await process_frame

func press_enter() -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ENTER
		event.physical_keycode = KEY_ENTER
		event.pressed = down
		root.push_input(event, true)
		await process_frame
	await frame()

func button(title: String) -> Button:
	for child in main.panel.get_children():
		if child is Button and child.text == title: return child
	return null

func click(target: Button) -> bool:
	if target == null or not target.visible:
		printerr("FAIL: botão ausente ou invisível")
		return false
	var pos := target.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = pos
		event.global_position = pos
		root.push_input(event, true)
		await process_frame
	await frame()
	return true

func finish_camera() -> void:
	if is_instance_valid(main.map_challenge) and main.map_challenge.tween:
		main.map_challenge.tween.set_speed_scale(100.0)
		await main.map_challenge.tween.finished
	await frame()

func collect_all() -> bool:
	for index in range(6):
		if not await click(main.map_challenge.waste_buttons[index]): return false
	return main.inventory.size() == 6

func sort_all() -> bool:
	if not await click(main.map_challenge.station_button): return false
	await finish_camera()
	var categories := ["Papel", "Plástico", "Vidro", "Metal", "Orgânico"]
	for index in range(6):
		if not await click(button("Escolher: " + main.ITEMS[index][0])): return false
		if index == 0:
			if not await click(main.map_challenge.bin_buttons[3]): return false
			if not main.inventory.has(0) or not main.sorted_items.is_empty(): return false
		if not await click(main.map_challenge.bin_buttons[categories.find(main.ITEMS[index][1])]): return false
	return main.phase == "result"

func run_test() -> void:
	state = root.get_node("GameState")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	state.save_path = "user://journey_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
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
	if not await click(button("Conhecer a história")) or not await click(button("Próximo")) or not await click(button("Pular história")):
		fail("história e entrada na cidade"); return
	await frame()
	if main.phase != "city" or not await click(main.plaza_marker): fail("entrada pela praça"); return
	await finish_camera()
	if not await click(main.map_challenge.guide_button) or not main.feedback.contains("reutilizar"):
		fail("diálogo com Recic"); return
	await press_enter()
	if main.recic_dialog.visible: fail("não foi possível fechar diálogo de Recic"); return
	for index in range(3):
		if not await click(main.map_challenge.waste_buttons[index]): fail("coleta inicial"); return
	for index in range(3):
		if not await click(main.map_challenge.scrap_buttons[index]): fail("retalhos"); return
	if not await click(main.map_challenge.quest_button) or not state.bag_unlocked:
		fail("troca pela sacola"); return
	for index in [3, 4, 5]:
		if not await click(main.map_challenge.waste_buttons[index]): fail("coleta após sacola"); return
	if not await sort_all() or state.coins != 50 or not state.recycling_complete:
		fail("primeira conclusão"); return
	if not await click(button("Voltar à cidade")) or not await click(button("Construir centro de coleta • 50 EcoPoints")):
		fail("construção do centro"); return
	if not state.recycling_center or state.coins != 0: fail("custo do centro"); return
	await frame()
	if not await click(main.center_marker) or not await click(button("Criar jardineira • 1 plástico + 1 orgânico")):
		fail("melhoria com materiais"); return
	if "jardineira" not in state.city_upgrades: fail("jardineira não construída"); return
	main.queue_free()
	await frame()
	state.coins = 999
	state.recycling_center = false
	state.city_upgrades = []
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	if state.coins != 0 or not state.recycling_center or not state.bag_unlocked or "jardineira" not in state.city_upgrades:
		fail("reinício não recuperou centro, sacola e melhoria"); return
	if not await click(button("Explorar EcoVille")) or not await click(button("Operação Cidade Limpa • +30 EcoPoints")):
		fail("reinício da coleta"); return
	await finish_camera()
	if not await collect_all() or not await sort_all() or state.coins != 30:
		fail("repetição da coleta e recompensa"); return
	if not await click(button("Voltar à cidade")) or not await click(button("Projetos para EcoVille")) or not await click(button("Campanha de conscientização na TV • 20 EcoPoints")):
		fail("aplicação dos EcoPoints"); return
	if state.coins != 10 or "tv_campaign" not in state.city_sim.projects:
		fail("projeto não foi comprado"); return
	var restored = load("res://scripts/core/game_state.gd").new()
	restored.save_path = state.save_path
	if not restored.load_progress() or restored.coins != 10 or "tv_campaign" not in restored.city_sim.projects or "jardineira" not in restored.city_upgrades:
		fail("resultado final não foi preservado"); return
	restored.free()
	main.queue_free()
	print("PASS: jornada integrada, reinício, repetição e projeto")
	quit()
