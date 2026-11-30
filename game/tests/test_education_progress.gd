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
	state.save_path = "user://education_progress_game_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.recycling_complete = true
	state.recycling_center = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.bag_unlocked = false
	state.water_actions = [0, 1, 2]
	state.energy_actions = []
	state.city_upgrades = []
	state.coins = 0
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	main.education.directory = "user://education_progress_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not main.education.has_method("observe_progress"):
		fail("métricas de progresso e conquistas não implementadas"); return
	if not main.education.enable_session(state): fail("não ativou coleta com progresso inicial"); return
	var session: Dictionary = main.education.read_data().sessions[0]
	if session.progress.initial != 1 or session.progress.latest != 1 or not session.achievements.is_empty():
		fail("estado inicial incorreto ou conquista anterior atribuída à sessão"); return
	main.start_water_mission()
	state.save_store.blocked = true
	main._water_action(3)
	session = main.education.read_data().sessions[0]
	if session.progress.latest != 1 or not session.achievements.is_empty():
		fail("falha do jogo registrou progresso ou conquista"); return
	state.save_store.blocked = false
	main._water_action(3)
	session = main.education.read_data().sessions[0]
	if session.progress.latest != 2 or session.achievements != ["water"]:
		fail("conclusão da água não registrou progresso e conquista"); return
	main.show_city()
	main.start_energy_mission()
	for i in range(4): main._energy_action(i)
	session = main.education.read_data().sessions[0]
	if session.progress.latest != 3 or session.achievements != ["water", "energy", "guardian"]:
		fail("energia e guardião não registraram conquistas corretas"); return
	main.show_city()
	state.coins = 50
	state.save_store.blocked = true
	main.build_center()
	session = main.education.read_data().sessions[0]
	if state.recycling_center or "center" in session.achievements:
		fail("centro não salvo apareceu como conquista"); return
	state.save_store.blocked = false
	main.build_center()
	session = main.education.read_data().sessions[0]
	if session.achievements != ["water", "energy", "guardian", "center"]:
		fail("centro de coleta não registrou conquista"); return
	main.start_challenge()
	main.bag_scraps = [0, 1, 2]
	state.save_store.blocked = true
	main.start_bag_quest()
	session = main.education.read_data().sessions[0]
	if state.bag_unlocked or "bag" in session.achievements:
		fail("sacola não salva apareceu como conquista"); return
	state.save_store.blocked = false
	main.start_bag_quest()
	session = main.education.read_data().sessions[0]
	if session.achievements != ["water", "energy", "guardian", "center", "bag"]:
		fail("sacola não registrou conquista"); return
	var before := JSON.stringify(JSON.parse_string(JSON.stringify(main.education.read_data())))
	main.education.disable_session()
	main.show_city()
	if JSON.stringify(JSON.parse_string(JSON.stringify(main.education.read_data()))) != before:
		fail("progresso mudou após interrupção"); return
	var exported: String = main.education.export_json()
	if exported.is_empty(): fail("exportação com progresso falhou"); return
	var saved = JSON.parse_string(FileAccess.get_file_as_string(exported))
	if saved.sessions[0].progress.latest != 3 or saved.sessions[0].achievements.size() != 5:
		fail("exportação perdeu progresso ou conquistas"); return
	if not main.education.clear_data(): fail("limpeza falhou"); return
	state.recycling_center = false
	state.coins = 50
	if not main.education.enable_session(state): fail("não iniciou novo teste de falha"); return
	main.education.store.blocked = true
	main.build_center()
	if not state.recycling_center or main.education.enabled or not main.education_notice_panel.visible:
		fail("falha de registro bloqueou construção ou deixou de avisar"); return
	if not main.education.clear_data(): fail("limpeza após falha não terminou"); return
	main.queue_free()
	print("PASS: progresso e conquistas observados somente após autorização")
	quit()
