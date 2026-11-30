extends SceneTree
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func _initialize() -> void:
	var state = load("res://scripts/core/game_state.gd").new()
	if state.complete_recycling() != 50 or state.coins != 50 or not state.recycling_complete:
		fail("primeira coleta"); return
	if state.complete_recycling() != 30 or state.coins != 80:
		fail("coleta repetida"); return
	state.coins = 19
	if state.activate_city_project("solar_grid") or state.coins != 19 or state.economy_error != "pontos":
		fail("projeto sem saldo"); return
	state.coins = 20
	if not state.activate_city_project("solar_grid") or state.coins != 0:
		fail("compra do projeto"); return
	if state.activate_city_project("solar_grid") or state.activate_city_project("inexistente") or state.coins != 0:
		fail("compra duplicada ou inválida"); return
	state.coins = 90
	for cost in [20, 30, 40]:
		var previous: int = state.coins
		if not state.upgrade_police() or state.coins != previous - cost:
			fail("custos da delegacia"); return
	if state.coins != 0 or state.upgrade_police():
		fail("limite da delegacia"); return
	var restored = load("res://scripts/core/game_state.gd").new()
	if not restored.load_progress() or restored.coins != 0 or restored.city_sim.police_level != 3 or "solar_grid" not in restored.city_sim.projects:
		fail("persistência da economia"); return
	var broke = load("res://scripts/core/game_state.gd").new()
	broke.recycling_complete = true
	broke.coins = 49
	if broke.install_recycling_center() or broke.coins != 49 or broke.recycling_center:
		fail("centro sem saldo"); return
	broke.free()
	var failing = load("res://tests/helpers/state_write_failure.gd").new()
	if failing.complete_recycling() != 0 or failing.coins != 0 or failing.recycling_complete:
		fail("recompensa não reverteu na falha de gravação"); return
	failing.coins = 100
	if failing.activate_city_project("solar_grid") or failing.coins != 100 or "solar_grid" in failing.city_sim.projects:
		fail("projeto não reverteu na falha de gravação"); return
	if failing.upgrade_police() or failing.coins != 100 or failing.city_sim.police_level != 0:
		fail("delegacia não reverteu na falha de gravação"); return
	failing.recycling_complete = true
	if failing.install_recycling_center() or failing.coins != 100 or failing.recycling_center:
		fail("centro não reverteu na falha de gravação"); return
	failing.recycling_center = true
	failing.recovered_materials = {"Plástico": 1, "Orgânico": 1}
	if failing.build_city_upgrade("jardineira") or failing.recovered_materials["Plástico"] != 1 or "jardineira" in failing.city_upgrades:
		fail("melhoria não reverteu na falha de gravação"); return
	var before_day: Dictionary = failing.city_sim.to_dict()
	failing.advance_city_day()
	if failing.city_sim.to_dict() != before_day:
		fail("dia não reverteu na falha de gravação"); return
	var old_sim = load("res://scripts/core/city_simulation.gd").new()
	old_sim.activate("tv_campaign")
	var old_file := FileAccess.open("user://progress.json", FileAccess.WRITE)
	old_file.store_string(JSON.stringify({"schema_version": 1, "coins": 37, "recycling_complete": true, "recycling_center": false, "city_sim": old_sim.to_dict()}))
	old_file.close()
	var legacy = load("res://scripts/core/game_state.gd").new()
	if not legacy.load_progress() or legacy.coins != 37 or "tv_campaign" not in legacy.city_sim.projects:
		fail("saldo ou projeto antigo não foi preservado"); return
	if legacy.activate_city_project("tv_campaign") or legacy.coins != 37:
		fail("projeto antigo foi cobrado novamente"); return
	if legacy.complete_recycling() != 30 or legacy.coins != 67:
		fail("repetição com saldo anterior"); return
	legacy.free()
	state.free()
	restored.free()
	failing.free()
	print("PASS: recompensas, custos, persistência e reversão em erro")
	quit()
