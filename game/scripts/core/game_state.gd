extends Node

signal changed
signal save_status_changed(message: String)
const SAVE_PATH := "user://progress.json"
const VERSION := 1
const MATERIALS := ["Papel", "Plástico", "Vidro", "Metal", "Orgânico"]
const FIRST_RECYCLING_REWARD := 50
const REPEAT_RECYCLING_REWARD := 30
const WATER_REWARD := 20
const ENERGY_REWARD := 20
const POLICE_COSTS := [20, 30, 40]
const PROJECT_COSTS := {"electric_factory": 20, "tv_campaign": 20, "solar_grid": 20, "water_recovery": 20, "rain_capture": 20}
const UPGRADE_COSTS := {
	"jardineira": {"Plástico": 1, "Orgânico": 1},
	"lixeira_praca": {"Plástico": 1, "Metal": 1}
}
var save_path := SAVE_PATH
var save_store = preload("res://scripts/core/save_store.gd").new()
var load_status := "missing"
var recovery_copy_path := ""
var save_notice := ""
var coins := 0
var recycling_complete := false
var recycling_center := false
var bag_unlocked := false
var recycling_inventory: Array = []
var recycling_sorted: Array = []
var bag_scraps: Array = []
var water_actions: Array = []
var energy_actions: Array = []
var recovered_materials: Dictionary = {}
var city_upgrades: Array = []
var garden: Array = [0, 0, 0]

func finish_trip(previous: int) -> bool:
	if previous != city_sim.trips or previous not in [0, 1]: return false
	city_sim.trips += 1
	var reward := 15 if city_sim.trips == 2 else 0
	coins += reward
	if not save_progress():
		city_sim.trips -= 1
		coins -= reward
		return false
	changed.emit()
	return true

func tend_plot(index: int, tool: int) -> bool:
	if index < 0 or index >= garden.size() or tool < 0 or tool > 1 or garden[index] != tool:
		return false
	garden[index] += 1
	var reward := 15 if garden.count(2) == 3 else 0
	coins += reward
	if not save_progress():
		garden[index] -= 1
		coins -= reward
		return false
	changed.emit()
	return true

var city_sim = preload("res://scripts/core/city_simulation.gd").new()
var police_upgrade_error := ""
var economy_error := ""
var city_upgrade_error := ""

func complete_recycling() -> int:
	var was_complete := recycling_complete
	var previous_coins := coins
	var reward := REPEAT_RECYCLING_REWARD if was_complete else FIRST_RECYCLING_REWARD
	recycling_complete = true
	coins += reward
	if not save_progress():
		recycling_complete = was_complete
		coins = previous_coins
		return 0
	changed.emit()
	return reward

func install_recycling_center() -> bool:
	if not recycling_complete or recycling_center or coins < 50:
		return false
	coins -= 50
	recycling_center = true
	if not save_progress():
		coins += 50
		recycling_center = false
		return false
	changed.emit()
	return true

func cleanliness() -> int:
	if recycling_complete: return 80
	return 20 + 10 * recycling_sorted.size()

func _save_snapshot() -> Dictionary:
	return {"schema_version": VERSION, "coins": coins, "recycling_complete": recycling_complete, "recycling_center": recycling_center, "bag_unlocked": bag_unlocked, "recycling_inventory": recycling_inventory, "recycling_sorted": recycling_sorted, "bag_scraps": bag_scraps, "water_actions": water_actions, "energy_actions": energy_actions, "recovered_materials": recovered_materials, "city_upgrades": city_upgrades, "garden": garden, "city_sim": city_sim.to_dict()}

func complete_energy_action(id: int) -> bool:
	if id < 0 or id >= 4 or id in energy_actions: return false
	energy_actions.append(id)
	var reward := ENERGY_REWARD if energy_actions.size() == 4 else 0
	coins += reward
	if not save_progress():
		energy_actions.erase(id)
		coins -= reward
		return false
	changed.emit()
	return true

func complete_water_action(id: int) -> bool:
	if id < 0 or id >= 4 or id in water_actions: return false
	water_actions.append(id)
	var reward := WATER_REWARD if water_actions.size() == 4 else 0
	var previous_water_waste: float = city_sim.water_waste
	if reward > 0: city_sim.water_waste = minf(previous_water_waste, maxf(previous_water_waste - 5.0, 25.0))
	coins += reward
	if not save_progress():
		water_actions.erase(id)
		coins -= reward
		city_sim.water_waste = previous_water_waste
		return false
	changed.emit()
	return true

func _payload_valid(data: Variant) -> bool:
	var probe = get_script().new()
	var valid: bool = probe._apply_save_data(data)
	probe.free()
	return valid

func _publish_save_status() -> void:
	load_status = save_store.status
	recovery_copy_path = save_store.recovery_copy_path
	save_notice = save_store.notice
	save_status_changed.emit(save_notice)

func save_progress() -> bool:
	var success: bool = save_store.write(save_path, _save_snapshot(), _payload_valid)
	_publish_save_status()
	if not success:
		save_notice += " Alterações nesta sessão podem não ser salvas."
		save_status_changed.emit(save_notice)
	return success

func load_progress() -> bool:
	var data = save_store.read(save_path, _payload_valid)
	_publish_save_status()
	if data == null:
		return false
	return _apply_save_data(data)

func _apply_save_data(data: Variant) -> bool:
	if not data is Dictionary or data.get("schema_version") != VERSION:
		return false
	if not data.get("coins") is int and not data.get("coins") is float:
		return false
	if not data.get("recycling_complete") is bool or not data.get("recycling_center") is bool:
		return false
	var saved_coins = data["coins"]
	if saved_coins < 0 or saved_coins != floor(saved_coins):
		return false
	if data["recycling_center"] and not data["recycling_complete"]:
		return false
	var unlocked = data.get("bag_unlocked", false)
	var inventory = data.get("recycling_inventory", [])
	var sorted = data.get("recycling_sorted", [])
	var scraps = data.get("bag_scraps", [])
	var saved_water_actions = data.get("water_actions", [])
	var saved_energy_actions = data.get("energy_actions", [])
	var materials = data.get("recovered_materials", {})
	var beds = data.get("garden", [0, 0, 0])
	if not beds is Array or beds.size() != 3:
		return false
	for stage in beds:
		if not (stage is float or stage is int) or not is_finite(stage) or stage != floor(stage) or stage < 0 or stage > 2:
			return false
	var upgrades = data.get("city_upgrades", [])
	var loaded_sim = preload("res://scripts/core/city_simulation.gd").new()
	if data.has("city_sim") and not loaded_sim.load_dict(data["city_sim"]):
		return false
	if not unlocked is bool or not _valid_ids(inventory, 6) or not _valid_ids(sorted, 6) or not _valid_ids(scraps, 3) or not _valid_ids(saved_water_actions, 4) or not _valid_ids(saved_energy_actions, 4):
		return false
	if not _valid_materials(materials) or not _valid_upgrades(upgrades):
		return false
	if inventory.size() > (6 if unlocked else 3):
		return false
	for value in inventory:
		if value in sorted:
			return false
	coins = int(saved_coins)
	recycling_complete = data["recycling_complete"]
	recycling_center = data["recycling_center"]
	bag_unlocked = unlocked
	recycling_inventory = inventory.map(func(value): return int(value))
	recycling_sorted = sorted.map(func(value): return int(value))
	bag_scraps = scraps.map(func(value): return int(value))
	water_actions = saved_water_actions.map(func(value): return int(value))
	energy_actions = saved_energy_actions.map(func(value): return int(value))
	recovered_materials = materials.duplicate()
	garden = beds.map(func(stage): return int(stage))
	city_upgrades = upgrades.duplicate()
	city_sim = loaded_sim
	changed.emit()
	return true

func _valid_ids(values: Variant, limit: int) -> bool:
	if not values is Array:
		return false
	var seen: Array = []
	for value in values:
		if not (value is int or value is float):
			return false
		if value != floor(value) or value < 0 or value >= limit or value in seen:
			return false
		seen.append(value)
	return true

# O material e o descarte são gravados juntos por _save_mission.
func record_material(category: String, notify: bool = true) -> bool:
	if category not in MATERIALS:
		return false
	recovered_materials[category] = int(recovered_materials.get(category, 0)) + 1
	if notify: changed.emit()
	return true

func build_city_upgrade(id: String) -> bool:
	city_upgrade_error = ""
	if not recycling_center or id not in UPGRADE_COSTS or id in city_upgrades:
		city_upgrade_error = "indisponivel"
		return false
	var cost: Dictionary = UPGRADE_COSTS[id]
	for category in cost:
		if int(recovered_materials.get(category, 0)) < cost[category]:
			city_upgrade_error = "materiais"
			return false
	for category in cost:
		recovered_materials[category] = int(recovered_materials.get(category, 0)) - cost[category]
	city_upgrades.append(id)
	if not save_progress():
		for category in cost:
			recovered_materials[category] = int(recovered_materials.get(category, 0)) + cost[category]
		city_upgrades.erase(id)
		city_upgrade_error = "salvamento"
		return false
	changed.emit()
	return true

func _valid_materials(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	for category in value:
		var amount = value[category]
		if category not in MATERIALS or not (amount is int or amount is float):
			return false
		if amount < 0 or amount != floor(amount):
			return false
	return true

func _valid_upgrades(value: Variant) -> bool:
	if not value is Array:
		return false
	var seen: Array = []
	for id in value:
		if not id is String or id not in UPGRADE_COSTS or id in seen:
			return false
		seen.append(id)
	return true

func activate_city_project(id: String) -> bool:
	economy_error = ""
	if id not in PROJECT_COSTS or id in city_sim.projects:
		economy_error = "indisponivel"
		return false
	var cost: int = PROJECT_COSTS[id]
	if coins < cost:
		economy_error = "pontos"
		return false
	coins -= cost
	city_sim.activate(id)
	if not save_progress():
		city_sim.projects.erase(id)
		coins += cost
		economy_error = "salvamento"
		return false
	changed.emit()
	return true

func advance_city_day() -> void:
	var previous: Dictionary = city_sim.to_dict()
	city_sim.advance_day()
	if not save_progress():
		city_sim.load_dict(previous)
		return
	changed.emit()

func upgrade_police() -> bool:
	police_upgrade_error = ""
	var level: int = city_sim.police_level
	if level < 0 or level >= POLICE_COSTS.size():
		police_upgrade_error = "maximo"
		return false
	var cost: int = POLICE_COSTS[level]
	if coins < cost:
		police_upgrade_error = "pontos"
		return false
	coins -= cost
	city_sim.police_level += 1
	if not save_progress():
		coins += cost
		city_sim.police_level = level
		police_upgrade_error = "salvamento"
		return false
	changed.emit()
	return true
