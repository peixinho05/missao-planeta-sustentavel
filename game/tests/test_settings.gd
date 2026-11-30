extends SceneTree
func _initialize() -> void: call_deferred("run_test")
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func frame() -> void:
	await process_frame
	await process_frame
func button(main: Node, label: String) -> Button:
	for child in main.panel.get_children():
		if child is Button and child.text == label: return child
	return null
func click(target: Button) -> void:
	if target == null: fail("botão de configurações ausente"); return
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
func run_test() -> void:
	if not ResourceLoader.exists("res://scripts/core/preferences.gd"):
		fail("preferências independentes não implementadas"); return
	var prefs = load("res://scripts/core/preferences.gd").new()
	prefs.path = "user://settings_test_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	prefs.load_settings()
	if prefs.volume != 100 or prefs.reduce_motion: fail("padrões incorretos"); return
	if not prefs.set_volume(30) or not prefs.set_reduce_motion(true):
		fail("preferências não foram salvas"); return
	if not prefs.has_method("set_panel_contrast") or not prefs.set_panel_contrast(true):
		fail("fundo escuro do painel não configurável"); return
	var bus := AudioServer.get_bus_index("Master")
	if absf(db_to_linear(AudioServer.get_bus_volume_db(bus)) - 0.3) > 0.01:
		fail("volume não alterou saída geral"); return
	if not prefs.set_volume(0) or not AudioServer.is_bus_mute(bus):
		fail("volume zero não silenciou a saída"); return
	if not prefs.set_volume(30) or AudioServer.is_bus_mute(bus):
		fail("volume positivo não restaurou a saída"); return
	var loaded = load("res://scripts/core/preferences.gd").new()
	loaded.path = prefs.path
	if not loaded.load_settings() or loaded.volume != 30 or not loaded.reduce_motion or not loaded.panel_contrast:
		fail("preferências não sobreviveram à recarga"); return
	loaded.store.blocked = true
	if loaded.set_volume(70) or loaded.volume != 30 or absf(db_to_linear(AudioServer.get_bus_volume_db(bus)) - 0.3) > 0.01:
		fail("falha de salvamento alterou volume"); return
	loaded.store.blocked = false
	var bad_path: String = prefs.path + ".bad"
	var file := FileAccess.open(bad_path, FileAccess.WRITE)
	file.store_string("{invalid")
	file.close()
	var legacy_path: String = prefs.path + ".legacy"
	file = FileAccess.open(legacy_path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema_version": 1, "volume": 70, "reduce_motion": true}))
	file.close()
	var legacy = load("res://scripts/core/preferences.gd").new()
	legacy.path = legacy_path
	if not legacy.load_settings() or legacy.volume != 70 or not legacy.reduce_motion or legacy.panel_contrast:
		fail("configurações anteriores não foram carregadas com padrão para o painel"); return
	var damaged = load("res://scripts/core/preferences.gd").new()
	damaged.path = bad_path
	if damaged.load_settings() or damaged.set_volume(20): fail("configuração danificada foi sobrescrita"); return
	file = FileAccess.open(bad_path, FileAccess.READ)
	if file.get_as_text() != "{invalid": fail("arquivo danificado não foi preservado"); return
	file.close()
	var backup_writer = load("res://scripts/core/preferences.gd").new()
	backup_writer.path = prefs.path + ".recovery"
	backup_writer.load_settings()
	if not backup_writer.set_volume(40) or not backup_writer.set_volume(60):
		fail("preparação da cópia anterior"); return
	file = FileAccess.open(backup_writer.path, FileAccess.WRITE)
	file.store_string("{broken")
	file.close()
	var recovered = load("res://scripts/core/preferences.gd").new()
	recovered.path = backup_writer.path
	if not recovered.load_settings() or recovered.volume != 40 or recovered.store.status != "recovered":
		fail("cópia de configurações não foi recuperada"); return
	file = FileAccess.open(recovered.store.recovery_copy_path, FileAccess.READ)
	if file == null or file.get_as_text() != "{broken":
		fail("configuração danificada não foi copiada na recuperação"); return
	file.close()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	var state = root.get_node("GameState")
	var game_before: Dictionary = state._save_snapshot().duplicate(true)
	main.preferences = loaded
	main.show_menu()
	await frame()
	await click(button(main, "Configurações"))
	if main.phase != "settings": fail("configurações não abriram"); return
	var panel_style: StyleBox = main.panel.get_parent().get_theme_stylebox("panel")
	if not panel_style is StyleBoxFlat or panel_style.bg_color.a < 0.99:
		fail("fundo escuro não foi aplicado ao painel"); return
	loaded.store.blocked = true
	await click(button(main, "Fundo escuro do painel: Sim"))
	if not loaded.panel_contrast or not main.settings_notice_label.text.contains("salvar"):
		fail("falha ao salvar contraste não foi revertida ou avisada"); return
	loaded.store.blocked = false
	await click(button(main, "Fundo escuro do painel: Sim"))
	if loaded.panel_contrast: fail("fundo escuro não desligou"); return
	await click(button(main, "Fundo escuro do painel: Não"))
	if not loaded.panel_contrast: fail("fundo escuro não ligou"); return
	var slider: HSlider
	for child in main.panel.get_children():
		if child is HSlider: slider = child
	if slider == null: fail("controle de volume não encontrado"); return
	button(main, "Voltar").grab_focus()
	var slider_reached := false
	for attempt in range(8):
		for down in [true, false]:
			var tab := InputEventKey.new()
			tab.keycode = KEY_TAB
			tab.physical_keycode = KEY_TAB
			tab.pressed = down
			root.push_input(tab, true)
			await process_frame
		if root.gui_get_focus_owner() == slider:
			slider_reached = true
			break
	if not slider_reached: fail("Tab não alcançou o volume"); return
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_RIGHT
		key.physical_keycode = KEY_RIGHT
		key.pressed = down
		root.push_input(key, true)
		await process_frame
	if loaded.volume != 40: fail("teclado não alterou volume"); return
	loaded.store.blocked = true
	slider.value = 50
	if loaded.volume != 40 or slider.value != 40 or not main.settings_notice_label.text.contains("salvar"):
		fail("falha de configuração não foi avisada ou revertida"); return
	loaded.store.blocked = false
	await click(button(main, "Movimento reduzido: Sim"))
	if loaded.reduce_motion: fail("opção de movimento não mudou"); return
	await click(button(main, "Movimento reduzido: Não"))
	if not loaded.reduce_motion: fail("opção de movimento não foi ativada"); return
	await click(button(main, "Voltar"))
	if main.phase != "menu": fail("voltar não retornou ao menu"); return
	if state._save_snapshot() != game_before: fail("configurações alteraram o progresso da partida"); return
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	main.start_challenge()
	await frame()
	if not main.map_challenge.reduce_motion: fail("coleta não recebeu a preferência de movimento"); return
	main._process(0.2)
	if not is_instance_valid(main.tutorial_target): fail("destaque do tutorial ausente"); return
	var static_color: Color = main.tutorial_target.modulate
	main._process(0.7)
	if main.tutorial_target.modulate != static_color:
		fail("destaque continua piscando com movimento reduzido"); return
	main.map_challenge.focus_bins()
	await frame()
	if not is_equal_approx(main.camera.size, 10.5): fail("câmera não chegou aos coletores com movimento reduzido"); return
	main.map_challenge.focus_waste()
	await frame()
	main.show_recycling_demo()
	await frame()
	if main.demo_tween and main.demo_tween.is_running(): fail("demonstração ainda anima com movimento reduzido"); return
	main.demo_window.hide()
	main.show_city()
	await frame()
	var initial_x: float = main.cars[0].position.x
	main.city_clock = 0.0
	var previous_clock: float = main.city_clock
	main._process(1.0)
	if not is_equal_approx(main.cars[0].position.x, initial_x) or main.city_clock == previous_clock:
		fail("movimento reduzido não preservou simulação ou parou carros"); return
	if not loaded.set_reduce_motion(false): fail("não conseguiu restaurar movimento"); return
	main._process(1.0)
	if is_equal_approx(main.cars[0].position.x, initial_x):
		fail("carros não retomaram movimento ao desativar a opção"); return
	if not loaded.set_reduce_motion(true): fail("não conseguiu reativar movimento reduzido"); return
	state.recycling_complete = true
	state.water_actions = []
	main.start_water_mission()
	main.show_water_demo()
	await frame()
	if main.water_demo_tween and main.water_demo_tween.is_running(): fail("demonstração da água ainda anima"); return
	if not main.water_demo_tap.text.contains("fechada"): fail("orientação estática da água ausente"); return
	main.water_demo_window.hide()
	main.show_city()
	state.water_actions = [0, 1, 2, 3]
	main.start_energy_mission()
	main.show_energy_demo()
	await frame()
	if main.energy_demo_tween and main.energy_demo_tween.is_running(): fail("demonstração da energia ainda anima"); return
	if not main.energy_demo_light.text.contains("apagada"): fail("orientação estática da energia ausente"); return
	main.energy_demo_window.hide()
	main.show_city()
	main.show_help()
	await frame()
	await click(button(main, "Configurações"))
	await click(button(main, "Voltar"))
	if main.phase != "city": fail("configurações não retornaram à cidade"); return
	main.queue_free()
	AudioServer.set_bus_mute(bus, false)
	AudioServer.set_bus_volume_db(bus, 0.0)
	print("PASS: configurações, volume, persistência e movimento reduzido")
	quit()
