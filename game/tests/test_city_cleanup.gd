extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func visible_litter(main: Node) -> int:
	var count := 0
	for child in main.city_objects.get_children():
		if str(child.name).begins_with("street_waste_") and child.visible:
			count += 1
	return count

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.save_path = "user://city_cleanup_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.recycling_complete = false
	state.recycling_center = false
	state.coins = 0
	state.bag_unlocked = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.recovered_materials = {}
	state.city_upgrades = []
	main.show_city()
	if visible_litter(main) != 6 or state.cleanliness() != 20:
		fail("cidade inicial não apresenta seis resíduos e limpeza inicial"); return
	main.start_challenge()
	main.select_waste(0)
	main.select_waste(1)
	main.open_station()
	main.select_inventory(0)
	main.choose_bin("Papel")
	main.show_city()
	if visible_litter(main) != 4 or state.cleanliness() != 30:
		fail("cidade não reflete coleta e separação parciais"); return
	state.recycling_inventory = []
	state.recycling_sorted = []
	if not state.load_progress(): fail("não recuperou progresso parcial"); return
	main.show_city()
	if visible_litter(main) != 4 or state.cleanliness() != 30 or state.recycling_inventory != [1]:
		fail("progresso visual parcial não sobrevive à recuperação"); return
	main.start_challenge()
	main.open_station()
	main.select_inventory(1)
	main.choose_bin("Papel")
	for index in [2, 3, 4, 5]:
		main.select_waste(index)
		main.open_station()
		main.select_inventory(index)
		main.choose_bin(main.ITEMS[index][1])
	if main.phase != "result" or state.coins != 50: fail("primeira recompensa"); return
	main.show_city()
	if visible_litter(main) != 0 or state.cleanliness() != 80 or state.recycling_center:
		fail("cidade não ficou limpa ao terminar a coleta"); return
	main.start_challenge()
	if not main.map_challenge.waste_nodes[0].visible: fail("coleta repetida ficou indisponível"); return
	main.show_city()
	if visible_litter(main) != 0 or state.cleanliness() != 80: fail("repetição apagou a transformação"); return
	main.queue_free()
	print("PASS: limpeza visual progressiva, recuperação e repetição")
	quit()
