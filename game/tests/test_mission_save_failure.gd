extends SceneTree

var main: Node
var state: Node
var base := ""
var changed_count := 0

func _on_changed() -> void:
	changed_count += 1

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func prepare_failure(name: String) -> String:
	var folder := base + "/" + name
	state.save_path = folder + "/progress.json"
	state.save_store = load("res://scripts/core/save_store.gd").new()
	return folder

func enable_save(folder: String) -> bool:
	return DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder)) == OK

func run_test() -> void:
	base = "user://mission_failure_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	state = root.get_node("GameState")
	state.recycling_complete = false
	state.recycling_center = false
	state.coins = 0
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.bag_unlocked = false
	state.recovered_materials = {}
	state.changed.connect(_on_changed)
	main.start_challenge()
	var folder := prepare_failure("collect")
	main.select_waste(0)
	if not main.inventory.is_empty() or not state.recycling_inventory.is_empty() or not main.map_challenge.waste_nodes[0].visible or main.tutorial.step != "collect":
		fail("coleta sem gravação alterou inventário, mapa ou tutorial"); return
	if not main.save_notice_panel.visible:
		fail("falha de gravação não informada"); return
	if not enable_save(folder): fail("preparar diretório"); return
	main.select_waste(0)
	if main.inventory != [0] or state.recycling_inventory != [0] or main.map_challenge.waste_nodes[0].visible:
		fail("coleta não pôde ser repetida após falha"); return
	main.open_station()
	main.select_inventory(0)
	folder = prepare_failure("sort")
	changed_count = 0
	main.choose_bin("Papel")
	if main.inventory != [0] or not main.sorted_items.is_empty() or not state.recovered_materials.is_empty() or not main.selected or main.tutorial.step != "bin":
		fail("descarte sem gravação alterou inventário, material ou tutorial"); return
	if changed_count != 0: fail("descarte sem gravação notificou uma mudança temporária"); return
	if not enable_save(folder): fail("preparar diretório"); return
	main.choose_bin("Papel")
	if not main.inventory.is_empty() or main.sorted_items != [0] or state.recovered_materials.get("Papel") != 1:
		fail("descarte não pôde ser repetido após falha"); return
	if changed_count != 1: fail("descarte salvo não notificou mudança"); return
	folder = prepare_failure("scrap")
	main.collect_bag_scrap(0)
	if not main.bag_scraps.is_empty() or not state.bag_scraps.is_empty() or not main.map_challenge.scrap_nodes[0].visible:
		fail("retalho sem gravação desapareceu"); return
	if not enable_save(folder): fail("preparar diretório"); return
	main.collect_bag_scrap(0)
	main.collect_bag_scrap(1)
	main.collect_bag_scrap(2)
	if main.bag_scraps != [0, 1, 2]: fail("retalhos não puderam ser recolhidos"); return
	folder = prepare_failure("bag")
	main.start_bag_quest()
	if main.bag_scraps != [0, 1, 2] or state.bag_unlocked or main.inventory_capacity() != 3 or not main.map_challenge.quest_button.visible:
		fail("sacola desbloqueada sem gravação"); return
	if not enable_save(folder): fail("preparar diretório"); return
	main.start_bag_quest()
	if not state.bag_unlocked or main.inventory_capacity() != 6 or not main.bag_scraps.is_empty():
		fail("troca não pôde ser repetida após falha"); return
	var restored = load("res://scripts/core/game_state.gd").new()
	restored.save_path = state.save_path
	if not restored.load_progress() or not restored.bag_unlocked or restored.recovered_materials.get("Papel") != 1 or restored.recycling_sorted != [0]:
		fail("progresso após repetição não persistiu"); return
	restored.free()
	main.show_city()
	state.recycling_sorted = [0, 1, 2, 3, 4]
	state.recycling_inventory = [5]
	main.start_challenge()
	main.open_station()
	main.select_inventory(5)
	folder = prepare_failure("final")
	changed_count = 0
	main.choose_bin("Orgânico")
	if main.phase != "challenge" or main.inventory != [5] or main.sorted_items != [0, 1, 2, 3, 4] or state.coins != 0 or state.recycling_complete or state.recovered_materials.has("Orgânico") or changed_count != 0:
		fail("último descarte sem gravação concedeu progresso ou recompensa"); return
	if not enable_save(folder): fail("preparar diretório"); return
	main.choose_bin("Orgânico")
	if main.phase != "result" or state.coins != 50 or not state.recycling_complete or state.recovered_materials.get("Orgânico") != 1 or changed_count != 1:
		fail("último descarte não pôde ser repetido após falha"); return
	var final_state = load("res://scripts/core/game_state.gd").new()
	final_state.save_path = state.save_path
	if not final_state.load_progress() or final_state.coins != 50 or not final_state.recycling_complete or final_state.recovered_materials.get("Orgânico") != 1:
		fail("recompensa e materiais não persistiram após repetição"); return
	final_state.free()
	main.queue_free()
	print("PASS: falhas de gravação revertem coleta, descarte, retalho, sacola e recompensa")
	quit()
