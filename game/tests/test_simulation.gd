extends SceneTree
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func _initialize() -> void:
	var state = load("res://scripts/core/game_state.gd").new()
	state.coins = 100
	var sim = state.city_sim
	var baseline: Dictionary = sim.pollution()
	sim.advance_day()
	if sim.pollution() != baseline: fail("sem projetos, indicadores mudaram"); return
	if not state.activate_city_project("electric_factory") or state.activate_city_project("electric_factory") or state.activate_city_project("unknown"):
		fail("ativação ou duplicação de projeto"); return
	state.advance_city_day()
	var traffic: Dictionary = sim.pollution()
	if not (traffic.vehicles < baseline.vehicles and traffic.energy == baseline.energy and traffic.water == baseline.water and traffic.community == baseline.community):
		fail("efeito isolado dos veículos"); return
	for id in ["tv_campaign", "solar_grid", "water_recovery", "rain_capture"]:
		if not state.activate_city_project(id): fail("ativação de " + id); return
	for n in range(3): state.advance_city_day()
	var improved: Dictionary = sim.pollution()
	if not (improved.vehicles < traffic.vehicles and improved.community < baseline.community and improved.energy < baseline.energy and improved.water < baseline.water and improved.total < baseline.total and sim.water_waste < 70):
		fail("projetos não alteraram os indicadores esperados"); return
	var restored = load("res://scripts/core/game_state.gd").new()
	if not restored.load_progress() or restored.city_sim.to_dict() != sim.to_dict():
		fail("simulação não foi salva e recuperada"); return
	var bad: Dictionary = sim.to_dict()
	bad["electric_share"] = 999
	if restored.city_sim.load_dict(bad): fail("estado inválido aceito"); return
	for n in range(40): sim.advance_day()
	if sim.electric_share != 100.0 or sim.renewable_share != 100.0 or sim.water_waste != 25.0 or sim.water_quality != 80.0:
		fail("limites dos indicadores"); return
	state.free()
	restored.free()
	print("PASS: fontes, evolução, limites, projetos e persistência")
	quit()
