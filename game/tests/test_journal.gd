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
	if target == null: fail("botão ausente"); return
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
	state.save_path = "user://journal_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.recycling_complete = false
	state.recycling_center = false
	state.bag_unlocked = false
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.water_actions = []
	state.energy_actions = []
	state.city_upgrades = []
	state.coins = 0
	state.city_sim = load("res://scripts/core/city_simulation.gd").new()
	main.show_city()
	await frame()
	var entry := button(main, "Diário do Guardião")
	if entry == null: fail("diário não disponível na cidade"); return
	var before: Dictionary = state._save_snapshot().duplicate(true)
	await click(entry)
	if main.phase != "journal" or not text_present(main, "Cidade Limpa") or not text_present(main, "Cada Gota Conta") or not text_present(main, "Energia do Futuro"):
		fail("missões não aparecem no diário"); return
	if not text_present(main, "Cada Gota Conta • bloqueada") or not text_present(main, "Energia do Futuro • bloqueada"):
		fail("diário não diferencia missões ainda bloqueadas"); return
	if button(main, "Ver certificado") != null:
		fail("certificado acessível antes das três missões"); return
	main.show_certificate()
	if main.phase == "certificate": fail("acesso direto ignorou as missões"); return
	await click(button(main, "Ver medalhas"))
	if main.phase != "medals" or not text_present(main, "Primeira coleta"):
		fail("medalhas não abriram"); return
	if state._save_snapshot() != before: fail("consultar diário alterou o progresso"); return
	await click(button(main, "Voltar ao diário"))
	await click(button(main, "Como está EcoVille?"))
	if main.phase != "indicators" or not text_present(main, "Sustentabilidade geral") or state._save_snapshot() != before:
		fail("indicadores ausentes ou alteraram o progresso"); return
	var original_share = state.city_sim.renewable_share
	state.city_sim.renewable_share = 75
	main.show_city_indicators()
	if not text_present(main, "Energia sustentável • 75 de 100"):
		fail("indicador não acompanhou a rede renovável"); return
	state.city_sim.renewable_share = original_share
	await frame()
	await click(button(main, "Voltar ao diário"))
	await click(button(main, "Voltar à cidade"))
	state.recycling_complete = true
	state.water_actions = [0, 1, 2, 3]
	state.energy_actions = [0, 1, 2]
	if not state.save_progress(): fail("não salvou progresso parcial"); return
	main.show_city()
	await frame()
	await click(button(main, "Diário do Guardião"))
	if not text_present(main, "Energia do Futuro • em andamento"):
		fail("diário não apresenta missão liberada em andamento"); return
	if button(main, "Ver certificado") != null:
		fail("certificado liberado com energia incompleta"); return
	await click(button(main, "Ver medalhas"))
	if not text_present(main, "Primeira coleta • conquistada") or not text_present(main, "Amigo da água • conquistada") or not text_present(main, "Energia do futuro • ainda não conquistada"):
		fail("medalhas não refletem o progresso salvo"); return
	await click(button(main, "Voltar ao diário"))
	await click(button(main, "Voltar à cidade"))
	if not state.complete_energy_action(3): fail("não completou energia"); return
	main.show_city()
	await frame()
	before = state._save_snapshot().duplicate(true)
	await click(button(main, "Diário do Guardião"))
	await click(button(main, "Ver certificado"))
	if main.phase != "certificate" or not text_present(main, "Guardião do Planeta"):
		fail("certificado não apresentou conclusão simbólica"); return
	if not "certificate_art" in main or not is_instance_valid(main.certificate_art) or not main.certificate_art.visible:
		fail("certificado sem apresentação visual"); return
	if main.certificate_art.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		fail("arte do certificado intercepta controles"); return
	if state._save_snapshot() != before:
		fail("certificado alterou o progresso"); return
	await click(button(main, "Continuar explorando"))
	if main.phase != "city": fail("não voltou à cidade"); return
	if is_instance_valid(main.certificate_art): fail("certificado permaneceu sobre a cidade"); return
	state.energy_actions = []
	if not state.load_progress() or state.energy_actions.size() != 4:
		fail("missão não persistiu"); return
	main.show_city()
	await frame()
	await click(button(main, "Diário do Guardião"))
	if button(main, "Ver certificado") == null:
		fail("certificado não retornou após recarga"); return
	main.queue_free()
	print("PASS: diário, medalhas, certificado e exploração")
	quit()
