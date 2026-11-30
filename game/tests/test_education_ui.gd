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
func text_present(main: Node, value: String) -> bool:
	for child in main.panel.get_children():
		if child is Label and child.text.contains(value): return true
	return false
func click(target: Button) -> void:
	if target == null: fail("botão não encontrado"); return
	var p := target.get_global_rect().get_center()
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = p
		e.global_position = p
		e.pressed = down
		root.push_input(e, true)
		await process_frame
	await frame()
func enter() -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = KEY_ENTER
		e.physical_keycode = KEY_ENTER
		e.pressed = down
		root.push_input(e, true)
		await process_frame
	await frame()
func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	if not "education" in main: fail("controle educacional não integrado"); return
	main.education.directory = "user://education_ui_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	main.show_settings()
	await frame()
	await click(button(main, "Dados educacionais"))
	if main.phase != "education" or main.education.enabled:
		fail("tela não abriu desativada"); return
	if not text_present(main, "Sessões registradas: 0"):
		fail("consulta de sessões indisponível"); return
	if not text_present(main, "exportações nesta pasta"):
		fail("exclusão das exportações locais não foi informada"); return
	if not text_present(main, "tempo") or not text_present(main, "tentativas"):
		fail("os tipos de dados coletados não foram apresentados"); return
	if not text_present(main, "progresso") or not text_present(main, "medalhas"):
		fail("progresso e medalhas não foram informados antes da autorização"); return
	if not text_present(main, "satisfação"):
		fail("pesquisa opcional de satisfação não foi informada antes da autorização"); return
	var game = root.get_node("GameState")
	game.recycling_complete = true
	game.water_actions = []
	game.energy_actions = []
	await click(button(main, "Ativar nesta sessão"))
	if not is_instance_valid(main.education_confirm) or not main.education_confirm.visible:
		fail("ativação sem confirmação do responsável"); return
	if main.education_confirm.size.x > root.get_visible_rect().size.x or main.education_confirm.size.y > root.get_visible_rect().size.y:
		fail("confirmação de autorização ficou fora da tela"); return
	main.education_confirm.hide()
	await frame()
	if main.education.enabled or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(main.education.directory)):
		fail("cancelamento ativou ou criou dados"); return
	await click(button(main, "Ativar nesta sessão"))
	await enter()
	if not main.education.enabled: fail("confirmação não ativou a sessão"); return
	var session: Dictionary = main.education.read_data().sessions[0]
	if session.progress.initial != 1 or not session.achievements.is_empty():
		fail("progresso inicial ou conquistas anteriores incorretos na autorização"); return
	await click(button(main, "Parar coleta"))
	if main.education.enabled: fail("parada não desativou a coleta"); return
	if not text_present(main, "Sessões registradas: 1"):
		fail("quantidade de sessões não foi atualizada"); return
	await click(button(main, "Exportar JSON"))
	if not main.education_message.contains("export"):
		fail("exportação não comunicada"); return
	await click(button(main, "Excluir dados locais"))
	if not is_instance_valid(main.education_delete_confirm) or not main.education_delete_confirm.visible:
		fail("exclusão sem confirmação"); return
	if main.education_delete_confirm.size.x > root.get_visible_rect().size.x or main.education_delete_confirm.size.y > root.get_visible_rect().size.y:
		fail("confirmação de exclusão ficou fora da tela"); return
	await enter()
	if not main.education.read_data().sessions.is_empty():
		fail("exclusão não removeu sessões"); return
	await click(button(main, "Voltar"))
	if main.phase != "settings": fail("voltar não retornou às configurações"); return
	main.queue_free()
	print("PASS: autorização por sessão, exportação e exclusão na interface")
	quit()
