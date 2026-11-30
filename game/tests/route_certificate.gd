extends "res://tests/test_s3_journey.gd"

func click(target: Button) -> bool:
	if not is_instance_valid(target):
		fail("Controle ausente em " + main.phase)
		return false
	var point := target.get_global_rect().get_center().round()
	print("CLICK ", int(point.x), " ", int(point.y), " ", target.text)
	return await super.click(target)

func run_test() -> void:
	state = root.get_node("GameState")
	state.save_path = "user://certificate_route_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	if state.recycling_complete or state.coins != 0:
		fail("Use um perfil novo"); return
	await click(button("Explorar EcoVille"))
	await click(main.plaza_marker)
	await finish_camera()
	for i in range(3): await click(main.map_challenge.scrap_buttons[i])
	await click(main.map_challenge.quest_button)
	if not await collect_all() or not await sort_all():
		fail("separação"); return
	await click(button("Voltar à cidade"))
	await click(main.home_marker)
	await click(button("Ajudar Gota"))
	for i in range(4): await click(main.water_scene.action_buttons[i])
	await click(button("Voltar à cidade"))
	await click(button("Projetos para EcoVille"))
	await click(button("Ajudar Volt"))
	for i in range(4): await click(main.energy_scene.action_buttons[i])
	await click(button("Ver certificado"))
	if main.phase != "certificate": fail("certificado"); return
	await click(button("Continuar explorando"))
	await click(button("Construir centro de coleta • 50 EcoPoints"))
	if not state.recycling_center or state.coins != 40:
		fail("centro após certificado"); return
	print("PASS: três missões, certificado e centro")
	quit()
