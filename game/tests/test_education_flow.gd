extends SceneTree
func _initialize() -> void: call_deferred("run_test")
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func frame() -> void:
	await process_frame
	await process_frame
func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	var state = root.get_node("GameState")
	state.save_path = "user://education_flow_progress_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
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
	main.education.directory = "user://education_flow_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	main.start_challenge()
	main.select_waste(0)
	main.open_station()
	main.select_inventory(0)
	main.choose_bin("Metal")
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(main.education.directory)):
		fail("coleta iniciou antes da autorização"); return
	main.show_city()
	if not main.education.enable_session(): fail("não iniciou sessão de teste"); return
	main.start_challenge()
	main.open_station()
	main.select_inventory(0)
	main.choose_bin("Metal")
	main.choose_bin("Papel")
	main.show_recycling_demo()
	await frame()
	main.demo_window.hide()
	main.show_city()
	state.recycling_complete = true
	main.start_water_mission()
	main.repeat_water_tutorial()
	main._water_action(0)
	main._leave_water_practice()
	state.save_store.blocked = true
	main._water_action(0)
	if not state.water_actions.is_empty() or main.education.read_data().sessions[0].missions.water.attempts != 0:
		fail("falha do salvamento foi contada como ação educativa"); return
	state.save_store.blocked = false
	for i in range(4): main._water_action(i)
	main.show_city()
	main.start_energy_mission()
	main._energy_shadow()
	for i in range(4): main._energy_action(i)
	var data: Dictionary = main.education.read_data()
	if data.sessions.size() != 1: fail("sessão não encontrada"); return
	var missions: Dictionary = data.sessions[0].missions
	if missions.recycling.started != 1 or missions.recycling.attempts != 2 or missions.recycling.correct != 1 or missions.recycling.incorrect != 1 or missions.recycling.first_try_correct != 0 or missions.recycling.tutorial_views != 1:
		fail("eventos reais da reciclagem incorretos"); return
	if missions.water.started != 1 or missions.water.attempts != 4 or missions.water.correct != 4 or missions.water.first_try_correct != 4 or missions.water.completed != 1 or missions.water.tutorial_views != 1:
		fail("missão de água ou exclusão de treino incorreta"); return
	if missions.energy.started != 1 or missions.energy.attempts != 5 or missions.energy.correct != 4 or missions.energy.incorrect != 1 or missions.energy.first_try_correct != 3 or missions.energy.completed != 1:
		fail("missão de energia incorreta"); return
	main.education.disable_session()
	var before := JSON.stringify(main.education.read_data())
	main.show_city()
	main.start_challenge()
	if JSON.stringify(main.education.read_data()) != before:
		fail("registro persistiu após desligar"); return
	main.show_city()
	state.water_actions = []
	if not main.education.enable_session(): fail("não reiniciou coleta"); return
	main.education.store.blocked = true
	main.start_water_mission()
	if main.education.enabled or main.education.last_error.is_empty():
		fail("falha de registro não desativou a coleta ou não informou"); return
	if not "education_notice_panel" in main or not main.education_notice_panel.visible:
		fail("falha na coleta não foi avisada durante o jogo"); return
	main._water_action(0)
	if 0 not in state.water_actions:
		fail("falha de dados educacionais impediu o progresso do jogo"); return
	main.show_education_data()
	var displayed := false
	for child in main.panel.get_children():
		if child is Label and child.text.contains("Não foi possível registrar"): displayed = true
	if not displayed: fail("erro da coleta não permaneceu disponível nas configurações"); return
	if not main.education.clear_data(): fail("limpeza do teste falhou"); return
	main.queue_free()
	print("PASS: métricas por autorização integradas às missões")
	quit()
