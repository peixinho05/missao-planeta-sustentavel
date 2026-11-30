extends SceneTree
func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)
func write_text(path: String, content: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null: return false
	file.store_string(content)
	file.close()
	return true
func read_text(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	return "" if file == null else file.get_as_text()
func create_state(path: String):
	var state = load("res://scripts/core/game_state.gd").new()
	state.save_path = path
	return state
func _initialize() -> void:
	var probe = load("res://scripts/core/game_state.gd").new()
	if not "save_path" in probe:
		fail("salvamento ainda não oferece caminho isolado e recuperação")
		probe.free(); return
	probe.free()
	var folder := "user://safety_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder)) != OK:
		fail("diretório isolado"); return
	var path := folder + "/progress.json"
	var writer = create_state(path)
	if writer.load_progress(): fail("arquivo ausente carregado"); return
	writer.coins = 20
	if not writer.save_progress(): fail("primeira gravação"); return
	writer.coins = 30
	if not writer.save_progress(): fail("segunda gravação"); return
	var backup = JSON.parse_string(read_text(path + ".bak"))
	if not backup is Dictionary or backup.get("coins") != 20:
		fail("cópia anterior não preservada"); return
	var restart = create_state(path)
	if not restart.load_progress() or restart.coins != 30:
		fail("reinício com progresso válido"); return
	if not write_text(path, "{invalid"):
		fail("preparação do arquivo corrompido"); return
	var recovery = create_state(path)
	if not recovery.load_progress() or recovery.coins != 20 or recovery.load_status != "recovered":
		fail("recuperação da cópia anterior"); return
	if recovery.recovery_copy_path.is_empty() or read_text(recovery.recovery_copy_path) != "{invalid":
		fail("arquivo corrompido não foi preservado"); return
	recovery.coins = 25
	if not recovery.save_progress() or read_text(recovery.recovery_copy_path) != "{invalid":
		fail("gravação após recuperação"); return
	var after = JSON.parse_string(read_text(path))
	if not after is Dictionary or after.get("coins") != 25:
		fail("resultado recuperado"); return
	var first = create_state(path)
	var second = create_state(path)
	if not first.load_progress() or not second.load_progress(): fail("leituras concorrentes"); return
	second.coins = 50
	if not second.save_progress(): fail("segunda sessão não salvou"); return
	first.coins = 60
	if first.save_progress() or JSON.parse_string(read_text(path)).get("coins") != 50:
		fail("sessão antiga sobrescreveu a sessão mais recente"); return
	var future_path := folder + "/future.json"
	var future := '{"schema_version":999,"coins":999}'
	if not write_text(future_path, future): fail("preparação versão futura"); return
	var unsupported = create_state(future_path)
	if unsupported.load_progress() or unsupported.save_progress() or read_text(future_path) != future:
		fail("versão desconhecida não foi protegida"); return
	var broken_path := folder + "/broken.json"
	if not write_text(broken_path, "{bad"): fail("preparação do arquivo inválido"); return
	var broken = create_state(broken_path)
	if broken.load_progress() or broken.save_progress() or read_text(broken_path) != "{bad":
		fail("arquivo inválido foi sobrescrito"); return
	for item in [writer, restart, recovery, first, second, unsupported, broken]: item.free()
	print("PASS: gravação segura, backup, recuperação, versão e conflito")
	quit()
