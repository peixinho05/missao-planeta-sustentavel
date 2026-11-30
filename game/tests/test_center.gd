extends SceneTree
func _initialize() -> void:
	var state = load("res://scripts/core/game_state.gd").new()
	if not state.has_method("build_city_upgrade"):
		printerr("FAIL: centro sem melhorias"); state.free(); quit(1); return
	assert(not state.build_city_upgrade("jardineira"))
	assert(state.record_material("Plástico"))
	assert(state.record_material("Orgânico"))
	assert(not state.record_material("desconhecido"))
	assert(not state.build_city_upgrade("jardineira"))
	state.recycling_complete = true
	state.recycling_center = true
	assert(not state.build_city_upgrade("lixeira_praca"))
	assert(state.recovered_materials["Plástico"] == 1)
	assert(state.build_city_upgrade("jardineira"))
	assert(state.recovered_materials["Plástico"] == 0 and state.recovered_materials["Orgânico"] == 0)
	assert(not state.build_city_upgrade("jardineira"))
	state.record_material("Plástico")
	state.record_material("Metal")
	assert(state.build_city_upgrade("lixeira_praca"))
	assert(state.coins == 0)
	var restored = load("res://scripts/core/game_state.gd").new()
	# O centro construído é coerente somente após concluir a missão.
	state.recycling_complete = true
	assert(state.save_progress())
	assert(restored.load_progress())
	assert(restored.city_upgrades == ["jardineira", "lixeira_praca"])
	assert(restored.recovered_materials["Plástico"] == 0 and restored.recovered_materials["Metal"] == 0)
	state.free()
	restored.free()
	var legacy_file := FileAccess.open("user://progress.json", FileAccess.WRITE)
	legacy_file.store_string(JSON.stringify({"schema_version": 1, "coins": 0, "recycling_complete": true, "recycling_center": true}))
	legacy_file.close()
	var legacy = load("res://scripts/core/game_state.gd").new()
	assert(legacy.load_progress())
	assert(legacy.recycling_center and legacy.recovered_materials.is_empty() and legacy.city_upgrades.is_empty() and legacy.city_sim.day == 0)
	legacy.free()
	print("PASS: custos, pré-requisitos, duplicidade e persistência das melhorias")
	quit()
