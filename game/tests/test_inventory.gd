extends SceneTree
func _initialize() -> void:
	call_deferred("run_test")
func verify(value: bool, message: String) -> bool:
	if not value: printerr("FAIL: ", message)
	return value
func run_test() -> void:
	var state = root.get_node("GameState")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	state.bag_unlocked = false
	state.bag_scraps = []
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.recycling_complete = false
	state.recycling_center = false
	state.coins = 0
	main.start_challenge()
	if not verify(main.inventory_capacity() == 3, "capacidade inicial deve ser 3"): quit(1); return
	main.select_waste(0)
	main.select_waste(1)
	main.select_waste(2)
	main.select_waste(3)
	if not verify(main.inventory == [0, 1, 2], "limite de 3"): quit(1); return
	main.collect_bag_scrap(0)
	main.collect_bag_scrap(0)
	main.start_bag_quest()
	if not verify(main.bag_scraps == [0] and not state.bag_unlocked, "troca antes de reunir 3 retalhos"): quit(1); return
	main.show_city()
	main.start_challenge()
	if not verify(main.inventory == [0, 1, 2] and main.bag_scraps == [0], "retomada"): quit(1); return
	main.collect_bag_scrap(1)
	main.collect_bag_scrap(2)
	if not verify(not state.bag_unlocked and main.inventory_capacity() == 3, "sacola concedida antes da troca"): quit(1); return
	main.show_city()
	main.start_challenge()
	if not verify(main.bag_scraps.size() == 3 and not state.bag_unlocked, "retalhos antes da troca não foram preservados"): quit(1); return
	main.start_bag_quest()
	if not verify(state.bag_unlocked and main.inventory_capacity() == 6 and main.bag_scraps.is_empty(), "troca e sacola de 6 espaços"): quit(1); return
	for index in [3, 4, 5]: main.select_waste(index)
	if not verify(main.inventory == [0, 1, 2, 3, 4, 5], "capacidade de 6"): quit(1); return
	var full_restore = load("res://scripts/core/game_state.gd").new()
	if not verify(full_restore.load_progress() and full_restore.bag_unlocked and full_restore.recycling_inventory.size() == 6, "salvar e carregar seis itens"): quit(1); return
	full_restore.free()
	main.open_station()
	main.select_inventory(1)
	main.choose_bin("Metal")
	if not verify(main.inventory.size() == 6, "erro removeu item"): quit(1); return
	main.choose_bin("Papel")
	if not verify(main.inventory == [0, 2, 3, 4, 5] and main.sorted_items == [1], "escolha do item"): quit(1); return
	var restored = load("res://scripts/core/game_state.gd").new()
	if not verify(restored.load_progress() and restored.bag_unlocked and restored.recycling_inventory == [0, 2, 3, 4, 5] and restored.recycling_sorted == [1], "persistência da nova capacidade"): quit(1); return
	restored.free()
	var file := FileAccess.open("user://progress.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema_version": 1, "coins": 50, "recycling_complete": true, "recycling_center": false}))
	file.close()
	var legacy = load("res://scripts/core/game_state.gd").new()
	if not verify(legacy.load_progress() and legacy.coins == 50 and not legacy.bag_unlocked and legacy.recycling_inventory.is_empty(), "compatibilidade com progresso anterior"): quit(1); return
	legacy.free()
	print("PASS: capacidade 3/6, troca, erro, retomada e progresso anterior")
	main.queue_free()
	quit()
