extends RefCounted

signal recording_failed(message: String)

const MISSIONS := ["recycling", "water", "energy"]
const KEYS := ["started", "completed", "attempts", "correct", "incorrect", "first_try_correct", "tutorial_views", "duration_seconds"]
const ACHIEVEMENTS := ["recycling", "bag", "water", "energy", "center", "guardian"]
const PROGRESSION := preload("res://scripts/core/progression.gd")
const ASSESSMENT := preload("res://scripts/education/assessment_bank.gd")
const RATINGS := ["gostei", "mais_ou_menos", "nao_gostei"]
const MAX_SESSIONS := 1000
var directory := "user://educational"
var store = _new_store()
var enabled := false
var last_error := ""
var _data: Dictionary = {}
var _active_index := -1
var _attempted := {}
var _starts := {}

func _new_store():
	var result = preload("res://scripts/core/save_store.gd").new()
	result.supported_versions = [1, 2, 3]
	return result

func _path() -> String:
	return directory.path_join("metrics.json")

func _empty_data() -> Dictionary:
	return {"schema_version": 3, "sessions": []}

func _empty_mission() -> Dictionary:
	return {"started": 0, "completed": 0, "attempts": 0, "correct": 0, "incorrect": 0, "first_try_correct": 0, "tutorial_views": 0, "duration_seconds": 0}

func read_data() -> Dictionary:
	if enabled: return _data.duplicate(true)
	var loaded = store.read(_path(), _valid_data)
	if loaded == null:
		if store.blocked:
			last_error = "Não foi possível ler os dados educacionais; o arquivo foi preservado."
			return {}
		last_error = ""
		return _empty_data()
	last_error = "Dados recuperados da cópia anterior; registros recentes podem faltar." if store.status == "recovered" else ""
	return loaded.duplicate(true)

func enable_session(state: Node = null) -> bool:
	if enabled: return true
	var existing := read_data()
	var recovery_notice := last_error
	if existing.is_empty() or existing.sessions.size() >= MAX_SESSIONS:
		if not existing.is_empty(): last_error = "Limite de sessões atingido. Exporte e copie o JSON para outro local antes de excluir os dados locais para continuar."
		return false
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory)) != OK:
		last_error = "Não foi possível criar a pasta de dados educacionais."
		return false
	var bytes := Crypto.new().generate_random_bytes(16)
	if bytes.size() != 16:
		last_error = "Não foi possível criar o identificador da sessão."
		return false
	var missions := {}
	for id in MISSIONS: missions[id] = _empty_mission()
	var baseline: Variant = PROGRESSION.snapshot(state).completed if state != null else null
	existing.schema_version = 3
	existing.sessions.append({"id": bytes.hex_encode(), "missions": missions, "progress": {"initial": baseline, "latest": baseline}, "achievements": [], "assessment": {"bank_version": ASSESSMENT.VERSION, "pre": null, "post": null, "satisfaction": null}})
	if not store.write(_path(), existing, _valid_data):
		last_error = "Não foi possível salvar os dados educacionais. A coleta permanece desligada."
		return false
	_data = existing
	_active_index = _data.sessions.size() - 1
	_attempted.clear()
	_starts.clear()
	enabled = true
	last_error = recovery_notice
	return true

func disable_session() -> void:
	enabled = false
	_active_index = -1
	_attempted.clear()
	_starts.clear()

func mission_started(mission: String) -> bool:
	if not enabled or mission not in MISSIONS: return false
	var previous := _data.duplicate(true)
	_data.sessions[_active_index].missions[mission].started += 1
	if not _commit(previous): return false
	_starts[mission] = Time.get_ticks_msec()
	return true

func record_attempt(mission: String, correct: bool, item: int) -> bool:
	if not enabled or mission not in MISSIONS or item < 0 or item >= (6 if mission == "recycling" else 4): return false
	var previous := _data.duplicate(true)
	var values: Dictionary = _data.sessions[_active_index].missions[mission]
	var key := "%s:%d" % [mission, item]
	values.attempts += 1
	if correct:
		values.correct += 1
		if not _attempted.has(key): values.first_try_correct += 1
	else:
		values.incorrect += 1
	if not _commit(previous): return false
	_attempted[key] = true
	return true

func tutorial_opened(mission: String) -> bool:
	if not enabled or mission not in MISSIONS: return false
	var previous := _data.duplicate(true)
	_data.sessions[_active_index].missions[mission].tutorial_views += 1
	return _commit(previous)

func observe_progress(before: Dictionary, after: Dictionary) -> bool:
	if not enabled or not _valid_snapshot(before) or not _valid_snapshot(after): return false
	var session: Dictionary = _data.sessions[_active_index]
	var previous := _data.duplicate(true)
	var changed: bool = session.progress.latest != after.completed
	session.progress.latest = after.completed
	for id in after.achievements:
		if id not in before.achievements and id not in session.achievements:
			session.achievements.append(id)
			changed = true
	if not changed: return true
	return _commit(previous)

func _valid_snapshot(value: Dictionary) -> bool:
	if value.size() != 2 or not _valid_progress_count(value.get("completed")) or not value.get("achievements") is Array: return false
	return _valid_achievements(value.achievements)

func _valid_progress_count(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(value) and value >= 0 and value <= 3 and value == floor(value)

func _valid_achievements(value: Variant) -> bool:
	if not value is Array or value.size() > ACHIEVEMENTS.size(): return false
	var seen := {}
	for id in value:
		if not id is String or id not in ACHIEVEMENTS or seen.has(id): return false
		seen[id] = true
	return true

func can_assess(kind: String) -> bool:
	if not enabled or kind not in ["pre", "post", "satisfaction"]: return false
	var session: Dictionary = _data.sessions[_active_index]
	if session.assessment[kind] != null: return false
	var started := 0
	var completed := 0
	for mission in MISSIONS:
		started += int(session.missions[mission].started)
		completed += int(session.missions[mission].completed)
	if kind == "pre": return started == 0
	if kind == "post": return completed > 0 and session.progress.latest == 3
	return completed > 0

func record_assessment(kind: String, result: Variant) -> bool:
	if not can_assess(kind): return false
	if kind == "satisfaction":
		if not result is String or result not in RATINGS: return false
	else:
		if not (result is int or result is float) or not is_finite(result) or result < 0 or result > ASSESSMENT.QUESTIONS.size() or result != floor(result): return false
	var previous := _data.duplicate(true)
	_data.sessions[_active_index].assessment[kind] = result
	return _commit(previous)

func mission_completed(mission: String) -> bool:
	if not enabled or mission not in MISSIONS: return false
	var previous := _data.duplicate(true)
	var values: Dictionary = _data.sessions[_active_index].missions[mission]
	values.completed += 1
	if _starts.has(mission):
		values.duration_seconds += maxi(0, floori((Time.get_ticks_msec() - int(_starts[mission])) / 1000.0))
	if not _commit(previous): return false
	_starts.erase(mission)
	for key in _attempted.keys():
		if str(key).begins_with(mission + ":"): _attempted.erase(key)
	return true

func _commit(previous: Dictionary) -> bool:
	if store.write(_path(), _data, _valid_data):
		last_error = ""
		return true
	_data = previous
	last_error = "Não foi possível registrar os dados educacionais. A partida continua."
	disable_session()
	recording_failed.emit(last_error)
	return false

func export_json() -> String:
	var data := read_data()
	if data.is_empty() or data.sessions.is_empty():
		if last_error.is_empty(): last_error = "Ainda não há dados para exportar."
		return ""
	var path := directory.path_join("export_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		last_error = "Não foi possível criar a exportação."
		return ""
	file.store_string(JSON.stringify(data, "  "))
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		last_error = "Não foi possível gravar a exportação."
		return ""
	last_error = ""
	return path

func clear_data() -> bool:
	disable_session()
	var dir := DirAccess.open(directory)
	if dir == null:
		if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(directory)):
			last_error = "Não foi possível acessar a pasta de dados educacionais."
			return false
		store = _new_store()
		last_error = ""
		return true
	var ok := true
	dir.list_dir_begin()
	var name := dir.get_next()
	while not name.is_empty():
		if not dir.current_is_dir() and _generated_file(name):
			if dir.remove(name) != OK: ok = false
		name = dir.get_next()
	dir.list_dir_end()
	store = _new_store()
	_data = {}
	last_error = "" if ok else "Não foi possível excluir todos os arquivos educacionais."
	return ok

func _generated_file(name: String) -> bool:
	if name in ["metrics.json", "metrics.json.bak"]: return true
	for prefix in ["metrics.json.corrompido.", "metrics.json.novo.", "metrics.json.backup.", "metrics.json.bak.invalido."]:
		if name.begins_with(prefix): return _numeric_pair(name.trim_prefix(prefix), ".")
	if name.begins_with("export_") and name.ends_with(".json"):
		return _numeric_pair(name.trim_prefix("export_").trim_suffix(".json"), "_")
	return false

func _numeric_pair(value: String, separator: String) -> bool:
	var parts := value.split(separator, false)
	return parts.size() == 2 and parts[0].is_valid_int() and parts[1].is_valid_int() and int(parts[0]) >= 0 and int(parts[1]) >= 0

func _valid_data(value: Variant) -> bool:
	if not value is Dictionary or value.size() != 2 or (value.get("schema_version") != 1 and value.get("schema_version") != 2 and value.get("schema_version") != 3) or not value.get("sessions") is Array: return false
	if value.sessions.size() > MAX_SESSIONS: return false
	var seen := {}
	for session in value.sessions:
		if not session is Dictionary or session.size() < 2 or session.size() > 5 or not session.get("id") is String or not session.get("missions") is Dictionary: return false
		for key in session:
			if key not in ["id", "missions", "progress", "achievements", "assessment"]: return false
		if session.has("progress") != session.has("achievements"): return false
		if session.has("progress"):
			if not session.progress is Dictionary or session.progress.size() != 2 or not session.progress.has("initial") or not session.progress.has("latest"): return false
			for key in ["initial", "latest"]:
				if session.progress[key] != null and not _valid_progress_count(session.progress[key]): return false
			if not _valid_achievements(session.achievements): return false
		if session.has("assessment"):
			if value.get("schema_version") != 3 or not session.assessment is Dictionary or session.assessment.size() != 4: return false
			var assessment: Dictionary = session.assessment
			if assessment.get("bank_version") != ASSESSMENT.VERSION or not assessment.has("pre") or not assessment.has("post") or not assessment.has("satisfaction"): return false
			for kind in ["pre", "post"]:
				var score = assessment[kind]
				if score != null and (not (score is int or score is float) or not is_finite(score) or score < 0 or score > ASSESSMENT.QUESTIONS.size() or score != floor(score)): return false
			if assessment.satisfaction != null and (not assessment.satisfaction is String or assessment.satisfaction not in RATINGS): return false
		if session.id.length() != 32 or not session.id.is_valid_hex_number(false) or seen.has(session.id): return false
		seen[session.id] = true
		if session.missions.size() != MISSIONS.size(): return false
		for id in MISSIONS:
			if not session.missions.has(id) or not session.missions[id] is Dictionary: return false
			var m: Dictionary = session.missions[id]
			if m.size() != KEYS.size(): return false
			for key in KEYS:
				var n = m.get(key)
				if not (n is int or n is float) or not is_finite(n) or n < 0 or n != floor(n) or n > 1000000000: return false
			if m.correct + m.incorrect != m.attempts or m.first_try_correct > m.correct: return false
	return true
