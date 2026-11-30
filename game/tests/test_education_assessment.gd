extends SceneTree
func _initialize() -> void: call_deferred("run_test")
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func frame() -> void:
	await process_frame
	await process_frame
func button(main: Node, title: String) -> Button:
	for child in main.panel.get_children():
		if child is Button and child.text == title: return child
	return null
func click(target: Button) -> void:
	if target == null: fail("controle da avaliação ausente"); return
	var point := target.get_global_rect().get_center()
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = point
		e.global_position = point
		e.pressed = down
		root.push_input(e, true)
		await process_frame
	await frame()
func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	var state = root.get_node("GameState")
	state.save_path = "user://assessment_game_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.recycling_complete = true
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
	main.education.directory = "user://assessment_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not main.education.has_method("record_assessment"):
		fail("registro opcional de avaliações não implementado"); return
	if main.education.record_assessment("pre", 3) or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(main.education.directory)):
		fail("avaliação gravou sem autorização"); return
	if not main.education.enable_session(state): fail("sessão não ativou"); return
	if main.education.record_assessment("pre", 4) or main.education.record_assessment("pre", "nome pessoal"):
		fail("resultado inválido ou texto pessoal foi aceito"); return
	main.show_education_data()
	await frame()
	await click(button(main, "Atividades opcionais"))
	if main.phase != "assessments": fail("menu opcional não abriu"); return
	if button(main, "Avaliação final") != null: fail("avaliação final liberada antes da missão"); return
	await click(button(main, "Avaliação inicial"))
	await click(button(main, "Papel"))
	await click(button(main, "Sair sem salvar"))
	var session: Dictionary = main.education.read_data().sessions[0]
	if session.assessment.pre != null: fail("respostas parciais foram gravadas"); return
	await click(button(main, "Avaliação inicial"))
	await click(button(main, "Papel"))
	await click(button(main, "Anterior"))
	await click(button(main, "Vidro"))
	await click(button(main, "Fechar a torneira"))
	await click(button(main, "Apagar a luz"))
	await click(button(main, "Enviar respostas"))
	session = main.education.read_data().sessions[0]
	if session.assessment.pre != 2 or session.assessment.post != null:
		fail("resultado inicial incorreto"); return
	if main.education.record_assessment("pre", 3): fail("avaliação inicial foi sobrescrita"); return
	main.show_city()
	main.start_challenge()
	for i in range(6):
		main.select_waste(i)
		main.open_station()
		main.select_inventory(i)
		main.choose_bin(main.ITEMS[i][1])
	if main.phase != "result": fail("missão não concluiu"); return
	main.show_city()
	main.show_education_data()
	await frame()
	await click(button(main, "Atividades opcionais"))
	if button(main, "Avaliação final") != null:
		fail("avaliação final liberada sem concluir as três missões"); return
	main.show_city()
	main.start_water_mission()
	for i in range(4): main._water_action(i)
	main.show_city()
	main.start_energy_mission()
	for i in range(4): main._energy_action(i)
	main.show_city()
	main.show_education_data()
	await frame()
	await click(button(main, "Atividades opcionais"))
	await click(button(main, "Avaliação final"))
	await click(button(main, "Papel"))
	await click(button(main, "Fechar a torneira"))
	await click(button(main, "Apagar a luz"))
	await click(button(main, "Enviar respostas"))
	if main.education.record_assessment("satisfaction", "texto pessoal"):
		fail("texto livre foi aceito como satisfação"); return
	await click(button(main, "Avaliar experiência"))
	await click(button(main, "Gostei"))
	await click(button(main, "Enviar resposta"))
	session = main.education.read_data().sessions[0]
	if session.assessment.bank_version != 1 or session.assessment.pre != 2 or session.assessment.post != 3 or session.assessment.satisfaction != "gostei":
		fail("avaliação final ou satisfação incorreta"); return
	if session.assessment.has("answers") or main.education.record_assessment("satisfaction", "texto pessoal"):
		fail("respostas individuais ou texto livre foram aceitos"); return
	var exported: String = main.education.export_json()
	if exported.is_empty(): fail("exportação sem avaliações"); return
	var copy = JSON.parse_string(FileAccess.get_file_as_string(exported))
	if copy.sessions[0].assessment.pre != 2 or copy.sessions[0].assessment.post != 3:
		fail("exportação perdeu resultados"); return
	main.education.disable_session()
	if main.education.record_assessment("post", 3): fail("gravação após parada"); return
	if not main.education.enable_session(state): fail("segunda sessão não ativou"); return
	main.education.mission_started("recycling")
	if main.education.record_assessment("pre", 2) or main.education.record_assessment("post", 2):
		fail("etapas foram aceitas fora da ordem"); return
	main.education.mission_completed("recycling")
	main.education.store.blocked = true
	if main.education.record_assessment("post", 2) or main.education.enabled:
		fail("falha de gravação não bloqueou registro e desligou coleta"); return
	var write_error: String = main.education.last_error
	var saved_after_failure: Dictionary = main.education.read_data().sessions.back()
	if saved_after_failure.assessment.post != null or write_error.is_empty():
		fail("falha persistiu resultado ou não informou o problema"); return
	if not main.education.clear_data(): fail("limpeza falhou"); return
	main.queue_free()
	print("PASS: avaliações opcionais e satisfação sem dados pessoais")
	quit()
