extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func _wait_frames(n: int = 8) -> void:
	for i in range(n):
		await process_frame

func capture() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _wait_frames(8)

	# 1. Menu inicial
	main.show_menu()
	await _wait_frames(6)
	root.get_texture().get_image().save_png("res://../apresentacao/EcoVille-menu.png")

	# 2. Intro narrativa
	main.start_intro()
	await _wait_frames(6)
	root.get_texture().get_image().save_png("res://../.tools/capture_intro.png")

	# 3. Cidade em jogo (estado inicial com novos assets + HUD compacto + badges)
	var state = root.get_node("GameState")
	state.recycling_center = false
	state.recycling_complete = false
	state.coins = 0
	main.show_city()
	await _wait_frames(8)
	root.get_texture().get_image().save_png("res://../apresentacao/EcoVille-em-jogo.png")

	# 4. Cidade evoluída sem UI (vitrine completa de todos os novos assets 3D)
	state.recycling_complete = true
	state.recycling_center = true
	state.city_upgrades = ["jardineira", "lixeira_praca"]
	state.city_sim.projects = ["electric_factory", "tv_campaign", "solar_grid", "water_recovery", "rain_capture"]
	state.city_sim.electric_share = 75.0
	state.city_sim.water_quality = 80.0
	state.city_sim.forest_cover = 100.0
	state.city_sim.police_level = 2
	state.city_sim.trips = 2
	state.garden = [2, 2, 2]
	main.show_city()
	await _wait_frames(6)
	main.set_process(false)
	main.panel.get_parent().visible = false
	for m in [main.home_marker, main.energy_marker, main.plaza_marker, main.center_marker, main.police_marker]:
		m.visible = false
	await _wait_frames(4)
	root.get_texture().get_image().save_png("res://../apresentacao/EcoVille.png")
	main.set_process(true)
	main.panel.get_parent().visible = true

	# 5. Missão de Água
	state.water_actions = [0]
	main.start_water_mission()
	await _wait_frames(6)
	root.get_texture().get_image().save_png("res://../.tools/capture_water.png")

	# 6. Missão de Energia
	state.water_actions = [0, 1, 2, 3]
	state.energy_actions = [0, 2]
	main.start_energy_mission()
	await _wait_frames(6)
	root.get_texture().get_image().save_png("res://../.tools/capture_energy.png")

	# 7. Certificado
	state.energy_actions = [0, 1, 2, 3]
	main.show_certificate()
	await _wait_frames(6)
	root.get_texture().get_image().save_png("res://../.tools/capture_certificate.png")

	main.queue_free()
	print("CAPTURE_PRESENTATION_OK")
	quit()
