extends "res://tests/test_s3_journey.gd"

func run_test() -> void:
	state = root.get_node("GameState")
	state.save_path = "user://mobility_%d.json" % Time.get_ticks_usec()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frame()
	await click(button("Explorar EcoVille"))
	await click(button("Diário do Guardião"))
	await click(button("Mobilidade Sustentável"))
	for mode in ["Ir a pé", "Ir de bicicleta"]:
		await click(button(mode))
		await click(button("Seguir pela avenida"))
		if main.travel_stop != 0: fail("avenida avançou"); return
		await click(button("Avançar • Calçada" if mode == "Ir a pé" else "Avançar • Ciclovia"))
		var finish = "Avançar • Faixa de pedestres" if mode == "Ir a pé" else "Avançar • Travessia sinalizada"
		if mode == "Ir de bicicleta":
			state.save_store.blocked = true
			await click(button(finish))
			if state.city_sim.trips != 1 or state.coins != 0: fail("gravação parcial"); return
			state.save_store.blocked = false
		await click(button(finish))
	if not state.load_progress() or state.city_sim.trips != 2 or state.coins != 15 or state.city_sim.pollution().vehicles != 71 or state.finish_trip(2):
		fail("persistência, trânsito ou recompensa incorretos"); return
	print("PASS: trajetos, ciclovia, recuperação e recompensa")
	quit()
