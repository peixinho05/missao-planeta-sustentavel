extends SceneTree
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func _initialize() -> void:
	var state = load("res://scripts/core/game_state.gd").new()
	var sim = state.city_sim
	if sim.forest_cover != 80.0 or sim.police_level != 0: fail("condições iniciais"); return
	var sources: Dictionary = sim.pollution()
	state.advance_city_day()
	if sim.forest_cover != 77.0 or sim.pollution() != sources: fail("desmatamento inicial e fontes existentes"); return
	if state.upgrade_police() or sim.police_level != 0: fail("melhoria sem EcoPoints"); return
	state.coins = 90
	state.recovered_materials = {"Papel": 2, "Metal": 2, "Plástico": 1}
	if not state.upgrade_police(): fail("nível 1"); return
	state.advance_city_day()
	if sim.forest_cover != 75.0: fail("efeito do nível 1"); return
	if not state.upgrade_police(): fail("nível 2"); return
	state.advance_city_day()
	if sim.forest_cover != 74.0: fail("efeito do nível 2"); return
	if not state.upgrade_police(): fail("nível 3"); return
	state.advance_city_day()
	if sim.forest_cover != 75.0 or state.upgrade_police(): fail("recuperação ou limite de nível"); return
	if state.coins != 0 or state.recovered_materials["Papel"] != 2 or state.recovered_materials["Metal"] != 2:
		fail("custos incorretos"); return
	var restored = load("res://scripts/core/game_state.gd").new()
	if not restored.load_progress() or restored.city_sim.police_level != 3 or restored.city_sim.forest_cover != 75.0:
		fail("persistência"); return
	var legacy: Dictionary = sim.to_dict()
	legacy.erase("police_level")
	legacy.erase("forest_cover")
	if not restored.city_sim.load_dict(legacy) or restored.city_sim.police_level != 0 or restored.city_sim.forest_cover != 80.0:
		fail("compatibilidade com simulação anterior"); return
	var legacy_file := FileAccess.open("user://progress.json", FileAccess.WRITE)
	legacy_file.store_string(JSON.stringify({"schema_version": 1, "coins": 15, "recycling_complete": false, "recycling_center": false, "city_sim": legacy}))
	legacy_file.close()
	var legacy_state = load("res://scripts/core/game_state.gd").new()
	if not legacy_state.load_progress() or legacy_state.coins != 15 or legacy_state.city_sim.forest_cover != 80.0 or legacy_state.city_sim.police_level != 0:
		fail("compatibilidade do salvamento anterior"); return
	legacy_state.free()
	var invalid: Dictionary = sim.to_dict()
	invalid["police_level"] = 4
	if restored.city_sim.load_dict(invalid): fail("nível inválido aceito"); return
	sim.forest_cover = 20.0
	sim.police_level = 0
	sim.advance_day()
	if sim.forest_cover != 20.0: fail("limite inferior"); return
	sim.forest_cover = 100.0
	sim.police_level = 3
	sim.advance_day()
	if sim.forest_cover != 100.0: fail("limite superior"); return
	var failing = load("res://tests/helpers/state_write_failure.gd").new()
	failing.coins = 20
	if failing.upgrade_police() or failing.city_sim.police_level != 0 or failing.coins != 20 or failing.police_upgrade_error != "salvamento":
		fail("falha de salvamento não reverteu a evolução"); return
	failing.free()
	state.free()
	restored.free()
	print("PASS: policiamento, custos, floresta, limites e compatibilidade")
	quit()
