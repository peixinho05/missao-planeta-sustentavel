extends RefCounted

# Pontos fictícios; o avanço é determinístico e não mede impacto ambiental real.
const PROJECTS := ["electric_factory", "tv_campaign", "solar_grid", "water_recovery", "rain_capture"]
var trips := 0
var day := 0
var electric_share := 0.0
var awareness := 0.0
var renewable_share := 0.0
var water_quality := 30.0
var water_waste := 70.0
var forest_cover := 80.0
var police_level := 0
var projects: Array = []

func activate(id: String) -> bool:
	if id not in PROJECTS or id in projects:
		return false
	projects.append(id)
	return true

func advance_day() -> void:
	day += 1
	if "electric_factory" in projects: electric_share = minf(electric_share + 10.0, 100.0)
	if "tv_campaign" in projects: awareness = minf(awareness + 10.0, 80.0)
	if "solar_grid" in projects: renewable_share = minf(renewable_share + 10.0, 100.0)
	if "water_recovery" in projects: water_quality = minf(water_quality + 5.0, 80.0)
	if "rain_capture" in projects: water_waste = maxf(water_waste - 5.0, 25.0)
	var forest_change: Array = [-3.0, -2.0, -1.0, 1.0]
	forest_cover = clampf(forest_cover + forest_change[police_level], 20.0, 100.0)

func pollution() -> Dictionary:
	var cars := roundi(75.0 - electric_share * 0.6 - trips * 2)
	var community := roundi(70.0 - awareness * 0.5)
	var energy := roundi(80.0 - renewable_share * 0.65)
	var water := roundi(100.0 - water_quality)
	return {"vehicles": cars, "community": community, "energy": energy, "water": water, "total": roundi((cars + community + energy + water) / 4.0)}

func to_dict() -> Dictionary:
	return {"trips": trips, "day": day, "electric_share": electric_share, "awareness": awareness, "renewable_share": renewable_share, "water_quality": water_quality, "water_waste": water_waste, "forest_cover": forest_cover, "police_level": police_level, "projects": projects.duplicate()}

func load_dict(data: Variant) -> bool:
	if not data is Dictionary: return false
	var saved_trips = data.get("trips", 0)
	if not _number_in_range(saved_trips, 0, 2) or saved_trips != floor(saved_trips): return false
	var saved_day = data.get("day")
	if not _number_in_range(saved_day, 0, 1000000) or saved_day != floor(saved_day): return false
	for key in ["electric_share", "awareness", "renewable_share", "water_quality", "water_waste"]:
		if not _number_in_range(data.get(key), 0, 100): return false
	var saved_forest = data.get("forest_cover", 80.0)
	var saved_police = data.get("police_level", 0)
	if not _number_in_range(saved_forest, 20, 100): return false
	if not _number_in_range(saved_police, 0, 3) or saved_police != floor(saved_police): return false
	var saved_projects = data.get("projects")
	if not saved_projects is Array: return false
	var seen: Array = []
	for id in saved_projects:
		if not id is String or id not in PROJECTS or id in seen: return false
		seen.append(id)
	trips = int(saved_trips)
	day = int(saved_day)
	electric_share = float(data["electric_share"])
	awareness = float(data["awareness"])
	renewable_share = float(data["renewable_share"])
	water_quality = float(data["water_quality"])
	water_waste = float(data["water_waste"])
	forest_cover = float(saved_forest)
	police_level = int(saved_police)
	projects = seen
	return true

func _number_in_range(value: Variant, low: float, high: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= low and value <= high
