extends SceneTree
func _initialize() -> void: call_deferred("run_test")
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func legacy_valid(data: Variant) -> bool:
	if not data is Dictionary or data.size() != 2 or data.get("schema_version") != 1 or not data.get("sessions") is Array: return false
	for session in data.sessions:
		if not session is Dictionary or session.size() != 2 or not session.has("id") or not session.has("missions"): return false
	return true
func run_test() -> void:
	var collector = load("res://scripts/core/education_data.gd").new()
	collector.directory = "user://education_compat_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(collector.directory))
	var missions := {}
	for id in collector.MISSIONS: missions[id] = collector._empty_mission()
	var legacy := {"schema_version": 1, "sessions": [{"id": "00000000000000000000000000000001", "missions": missions}]}
	if not collector._valid_data(legacy): fail("dados anteriores não passaram no validador novo"); return
	var path: String = collector.directory.path_join("metrics.json")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	var original_hash := FileAccess.get_sha256(path)
	var loaded: Dictionary = collector.read_data()
	if loaded.is_empty(): fail("leitura anterior bloqueada: " + collector.last_error + " / " + str(collector.store.supported_versions)); return
	if loaded.sessions.size() != 1 or loaded.sessions[0].has("progress") or FileAccess.get_sha256(path) != original_hash:
		fail("leitura da versão anterior alterou dados existentes"); return
	var state = load("res://scripts/core/game_state.gd").new()
	state.recycling_complete = true
	if not collector.enable_session(state): fail("não adicionou sessão nova ao arquivo anterior"); return
	var extended: Dictionary = collector.read_data()
	if extended.schema_version != 3 or extended.sessions.size() != 2 or extended.sessions[0].has("progress") or extended.sessions[1].progress.initial != 1:
		fail("arquivo anterior não foi preservado na extensão"); return
	var invalid: Dictionary = extended.duplicate(true)
	invalid.sessions[1].progress.initial = "nome pessoal"
	if collector._valid_data(invalid): fail("progresso aceitou dado textual inesperado"); return
	invalid = extended.duplicate(true)
	invalid.sessions[1].achievements = ["nome pessoal"]
	if collector._valid_data(invalid): fail("conquistas aceitaram campo inesperado"); return
	invalid = extended.duplicate(true)
	invalid.sessions[1].achievements = ["water", "water"]
	if collector._valid_data(invalid): fail("conquistas duplicadas aceitas"); return
	invalid = extended.duplicate(true)
	invalid.sessions[1].assessment.pre = 4
	if collector._valid_data(invalid): fail("pontuação inválida aceita"); return
	invalid = extended.duplicate(true)
	invalid.sessions[1].assessment.satisfaction = "texto pessoal"
	if collector._valid_data(invalid): fail("satisfação com texto livre aceita"); return
	invalid = extended.duplicate(true)
	invalid.sessions[1].assessment["answers"] = [0, 1, 2]
	if collector._valid_data(invalid): fail("respostas individuais aceitas no arquivo"); return
	var before := JSON.stringify(collector.read_data())
	if collector.observe_progress({"completed": 1, "achievements": []}, {"completed": 2, "achievements": ["nome pessoal"]}) or JSON.stringify(collector.read_data()) != before:
		fail("evento de progresso inválido foi aceito"); return
	var future = load("res://scripts/core/education_data.gd").new()
	future.directory = collector.directory.path_join("future")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(future.directory))
	var future_file := FileAccess.open(future.directory.path_join("metrics.json"), FileAccess.WRITE)
	future_file.store_string('{"schema_version":4,"sessions":[]}')
	future_file.close()
	var future_backup := FileAccess.open(future.directory.path_join("metrics.json.bak"), FileAccess.WRITE)
	future_backup.store_string(JSON.stringify(extended))
	future_backup.close()
	var future_hash := FileAccess.get_sha256(future.directory.path_join("metrics.json"))
	if not future.read_data().is_empty() or future.enable_session(state) or FileAccess.get_sha256(future.directory.path_join("metrics.json")) != future_hash:
		fail("versão futura não foi bloqueada e preservada"); return
	if not future.clear_data(): fail("limpeza da versão futura falhou"); return
	collector.disable_session()
	var extended_hash := FileAccess.get_sha256(path)
	var old_reader = load("res://scripts/core/save_store.gd").new()
	var old_view = old_reader.read(path, legacy_valid)
	if old_view != null or old_reader.status != "blocked" or not old_reader.blocked:
		fail("leitor anterior não bloqueou formato novo"); return
	if old_reader.write(path, legacy, legacy_valid) or FileAccess.get_sha256(path) != extended_hash:
		fail("leitor anterior sobrescreveu arquivo estendido"); return
	var version_two_reader = load("res://scripts/core/save_store.gd").new()
	version_two_reader.supported_versions = [1, 2]
	if version_two_reader.read(path, legacy_valid) != null or not version_two_reader.blocked or FileAccess.get_sha256(path) != extended_hash:
		fail("leitor versão 2 não protegeu arquivo versão 3"); return
	var v2 = load("res://scripts/core/education_data.gd").new()
	v2.directory = collector.directory.path_join("v2")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(v2.directory))
	var v2_data: Dictionary = extended.duplicate(true)
	v2_data.schema_version = 2
	v2_data.sessions[1].erase("assessment")
	var v2_file := FileAccess.open(v2.directory.path_join("metrics.json"), FileAccess.WRITE)
	v2_file.store_string(JSON.stringify(v2_data))
	v2_file.close()
	var v2_hash := FileAccess.get_sha256(v2.directory.path_join("metrics.json"))
	var v2_loaded: Dictionary = v2.read_data()
	if v2_loaded.is_empty() or v2_loaded.sessions[1].has("assessment") or FileAccess.get_sha256(v2.directory.path_join("metrics.json")) != v2_hash:
		fail("leitura da versão 2 foi alterada"); return
	if not v2.enable_session(state) or v2.read_data().sessions.size() != 3 or v2.read_data().schema_version != 3:
		fail("migração da versão 2 não preservou sessões anteriores"); return
	if not v2.clear_data(): fail("limpeza da versão 2 falhou"); return
	if not collector.clear_data(): fail("limpeza falhou"); return
	state.free()
	print("PASS: arquivo anterior preservado e versão antiga não sobrescreve formato novo")
	quit()
