extends SceneTree
func _initialize() -> void: call_deferred("run_test")
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func run_test() -> void:
	if not ResourceLoader.exists("res://scripts/core/education_data.gd"):
		fail("coleta educacional local não implementada"); return
	var metrics = load("res://scripts/core/education_data.gd").new()
	metrics.directory = "user://metrics_test_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	metrics.mission_started("recycling")
	metrics.record_attempt("recycling", false, 0)
	if metrics.enabled or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(metrics.directory)):
		fail("coleta criou dados antes da autorização"); return
	if not metrics.enable_session() or not metrics.enabled:
		fail("não iniciou sessão autorizada"); return
	metrics.mission_started("recycling")
	metrics.record_attempt("recycling", false, 0)
	metrics.record_attempt("recycling", true, 0)
	metrics.record_attempt("recycling", true, 1)
	metrics.tutorial_opened("recycling")
	var start_ms := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start_ms < 1100:
		await process_frame
	metrics.mission_completed("recycling")
	var data: Dictionary = metrics.read_data()
	if data.get("sessions", []).size() != 1: fail("sessão não persistiu"); return
	var s: Dictionary = data.sessions[0]
	var m: Dictionary = s.missions.recycling
	if s.id.length() != 32 or m.started != 1 or m.completed != 1 or m.attempts != 3 or m.correct != 2 or m.incorrect != 1 or m.first_try_correct != 1 or m.tutorial_views != 1 or m.duration_seconds < 1:
		fail("indicadores agregados incorretos"); return
	if JSON.stringify(data).contains("nome") or JSON.stringify(data).contains("email"):
		fail("dados pessoais inesperados"); return
	metrics.mission_started("energy")
	metrics.record_attempt("energy", false, 0)
	metrics.mission_started("energy")
	metrics.record_attempt("energy", true, 0)
	if metrics.read_data().sessions[0].missions.energy.first_try_correct != 0:
		fail("reentrada na missão apagou erro anterior da sessão"); return
	metrics.mission_completed("energy")
	metrics.mission_started("energy")
	metrics.record_attempt("energy", true, 0)
	if metrics.read_data().sessions[0].missions.energy.first_try_correct != 1:
		fail("nova rodada não reiniciou contagem da primeira tentativa"); return
	data = metrics.read_data()
	metrics.disable_session()
	var before := JSON.stringify(metrics.read_data())
	metrics.mission_started("water")
	metrics.record_attempt("water", true, 0)
	if JSON.stringify(metrics.read_data()) != before:
		fail("coleta continuou após desativação"); return
	var reopened = load("res://scripts/core/education_data.gd").new()
	reopened.directory = metrics.directory
	if reopened.enabled: fail("coleta foi reativada sem confirmação"); return
	var exported: String = reopened.export_json()
	if exported.is_empty() or not FileAccess.file_exists(exported): fail("exportação JSON não criada"); return
	var exported_file := FileAccess.open(exported, FileAccess.READ)
	if JSON.stringify(JSON.parse_string(exported_file.get_as_text())) != JSON.stringify(JSON.parse_string(JSON.stringify(data))):
		fail("exportação difere dos dados locais"); return
	exported_file.close()
	var unrelated_path: String = metrics.directory.path_join("notes.txt")
	var unrelated := FileAccess.open(unrelated_path, FileAccess.WRITE)
	unrelated.store_string("preserve")
	unrelated.close()
	var similar_path: String = metrics.directory.path_join("metrics.json.notes")
	unrelated = FileAccess.open(similar_path, FileAccess.WRITE)
	unrelated.store_string("preserve")
	unrelated.close()
	var similar_export: String = metrics.directory.path_join("export_notes.json")
	unrelated = FileAccess.open(similar_export, FileAccess.WRITE)
	unrelated.store_string("preserve")
	unrelated.close()
	if not reopened.clear_data(): fail("não excluiu dados locais"); return
	if FileAccess.file_exists(exported) or FileAccess.file_exists(metrics.directory + "/metrics.json"):
		fail("exclusão deixou dados ou exportação local"); return
	var dir := DirAccess.open(metrics.directory)
	dir.list_dir_begin()
	var name := dir.get_next()
	while not name.is_empty():
		if name != "metrics.json.notes" and name != "export_notes.json" and (name.begins_with("metrics.json") or name.begins_with("export_")):
			fail("exclusão deixou cópia ou exportação na pasta"); return
		name = dir.get_next()
	dir.list_dir_end()
	if not FileAccess.file_exists(unrelated_path) or not FileAccess.file_exists(similar_path) or not FileAccess.file_exists(similar_export):
		fail("exclusão removeu arquivo não pertencente à coleta"); return
	var bad = load("res://scripts/core/education_data.gd").new()
	bad.directory = metrics.directory
	var bad_file := FileAccess.open(bad.directory.path_join("metrics.json"), FileAccess.WRITE)
	bad_file.store_string('{"schema_version":1,"sessions":[],"nome":"não guardar"}')
	bad_file.close()
	var writer = load("res://scripts/core/education_data.gd").new()
	writer.directory = metrics.directory.path_join("recovery")
	if not writer.enable_session() or not writer.mission_started("water") or not writer.record_attempt("water", true, 0):
		fail("preparação da recuperação falhou"); return
	writer.disable_session()
	var damaged_path: String = writer.directory.path_join("metrics.json")
	var corrupt := FileAccess.open(damaged_path, FileAccess.WRITE)
	corrupt.store_string("{broken")
	corrupt.close()
	var recovered = load("res://scripts/core/education_data.gd").new()
	recovered.directory = writer.directory
	if not recovered.enable_session() or not recovered.last_error.contains("recuperados"):
		fail("recuperação da coleta não avisou sobre possível perda de dados"); return
	if not FileAccess.file_exists(recovered.store.recovery_copy_path):
		fail("arquivo educacional danificado não foi preservado"); return
	if not recovered.clear_data(): fail("limpeza da recuperação falhou"); return
	if recovered.enabled: fail("exclusão não desativou sessão ativa"); return
	var full = load("res://scripts/core/education_data.gd").new()
	full.directory = metrics.directory.path_join("full")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(full.directory))
	var full_data := {"schema_version": 1, "sessions": []}
	for i in range(full.MAX_SESSIONS):
		var missions := {}
		for mission in full.MISSIONS: missions[mission] = full._empty_mission()
		full_data.sessions.append({"id": "%032x" % i, "missions": missions})
	var full_file := FileAccess.open(full.directory.path_join("metrics.json"), FileAccess.WRITE)
	full_file.store_string(JSON.stringify(full_data))
	full_file.close()
	if full.enable_session() or not full.last_error.contains("outro local antes de excluir"):
		fail("limite não explicou que exportar não libera espaço"); return
	if full.export_json().is_empty() or full.enable_session():
		fail("exportação alterou incorretamente o limite"); return
	if not full.clear_data(): fail("limpeza do limite falhou"); return
	if bad.enable_session() or bad.enabled: fail("arquivo com campo inesperado foi aceito"); return
	bad_file = FileAccess.open(bad.directory.path_join("metrics.json"), FileAccess.READ)
	if not bad_file.get_as_text().contains("não guardar"):
		fail("arquivo inválido não foi preservado"); return
	bad_file.close()
	print("PASS: coleta desativada por padrão, métricas locais, exportação e exclusão")
	quit()
