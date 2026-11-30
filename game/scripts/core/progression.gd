extends RefCounted

static func mission_status(state: Node) -> Array:
	return [
		{"title": "Operação Cidade Limpa", "done": state.recycling_complete, "unlocked": true},
		{"title": "Cada Gota Conta", "done": state.water_actions.size() == 4, "unlocked": state.recycling_complete},
		{"title": "Energia do Futuro", "done": state.energy_actions.size() == 4, "unlocked": state.water_actions.size() == 4}
	]

static func completed(state: Node) -> bool:
	return state.recycling_complete and state.water_actions.size() == 4 and state.energy_actions.size() == 4

static func snapshot(state: Node) -> Dictionary:
	var count := 0
	for mission in mission_status(state):
		if mission.done: count += 1
	var earned: Array[String] = []
	for medal in medals(state):
		if medal.done: earned.append(medal.id)
	return {"completed": count, "achievements": earned}

static func medals(state: Node) -> Array:
	return [
		{"id": "recycling", "title": "Primeira coleta", "done": state.recycling_complete},
		{"id": "bag", "title": "Sacola reutilizável", "done": state.bag_unlocked},
		{"id": "water", "title": "Amigo da água", "done": state.water_actions.size() == 4},
		{"id": "energy", "title": "Energia do futuro", "done": state.energy_actions.size() == 4},
		{"id": "center", "title": "Centro de coleta", "done": state.recycling_center},
		{"id": "guardian", "title": "Guardião do Planeta", "done": completed(state)}
	]

static func city_indicators(state: Node) -> Dictionary:
	var sim = state.city_sim
	var environment := 100 - int(sim.pollution().total)
	var water := roundi((sim.water_quality + 100.0 - sim.water_waste) / 2.0)
	var energy := roundi(sim.renewable_share)
	var biodiversity := mini(100, roundi(sim.forest_cover) + state.garden.count(2) * 2)
	var happiness := clampi(roundi((environment + water) / 2.0) + 5 * state.city_upgrades.size(), 0, 100)
	return {
		"Qualidade ambiental": environment, "Preservação da água": water,
		"Energia sustentável": energy, "Biodiversidade": biodiversity,
		"Felicidade dos moradores": happiness,
		"Sustentabilidade geral": roundi((environment + water + energy + biodiversity + happiness) / 5.0)
	}
