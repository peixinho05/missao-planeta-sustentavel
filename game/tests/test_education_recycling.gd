extends SceneTree
func _initialize() -> void: call_deferred("run_test")
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.save_path = "user://education_recycle_progress_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.recycling_complete = false
	state.recycling_center = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.bag_unlocked = false
	state.water_actions = []
	state.energy_actions = []
	state.city_upgrades = []
	state.coins = 0
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	main.education.directory = "user://education_recycle_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not main.education.enable_session(): fail("não ativou sessão"); return
	for round_index in range(2):
		main.start_challenge()
		for i in range(6):
			main.select_waste(i)
			main.open_station()
			main.select_inventory(i)
			main.choose_bin(main.ITEMS[i][1])
		if main.phase != "result": fail("coleta não foi concluída"); return
		main.show_city()
	var session: Dictionary = main.education.read_data().sessions[0]
	var metrics: Dictionary = session.missions.recycling
	if metrics.started != 2 or metrics.completed != 2 or metrics.attempts != 12 or metrics.correct != 12 or metrics.first_try_correct != 12 or state.coins != 80:
		fail("conclusões ou primeiras tentativas das duas rodadas incorretas"); return
	if session.progress.initial != null or session.progress.latest != 1 or session.achievements != ["recycling"]:
		fail("rodadas duplicaram conquista ou inventaram progresso anterior"); return
	if not main.education.clear_data(): fail("limpeza do teste falhou"); return
	main.queue_free()
	print("PASS: duas coletas registram conclusão e primeiras tentativas")
	quit()
