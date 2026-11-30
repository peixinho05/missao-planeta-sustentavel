extends RefCounted

var observed := false
var expected_present := false
var expected_hash := ""
var blocked := false
var allow_quarantined_primary := false
var status := "missing"
var notice := ""
var recovery_copy_path := ""
var supported_versions: Array = [1]

func read(path: String, validator: Callable) -> Variant:
	observed = true
	expected_present = FileAccess.file_exists(path)
	expected_hash = FileAccess.get_sha256(path) if expected_present else ""
	blocked = false
	allow_quarantined_primary = false
	recovery_copy_path = ""
	status = "missing"
	notice = ""
	var primary = _read_data(path) if expected_present else null
	if expected_present and _unsupported_version(primary):
		_block("O progresso usa uma versão incompatível. Nada será sobrescrito.")
		return null
	if expected_present and validator.call(primary):
		status = "loaded"
		return primary
	var backup_path := path + ".bak"
	if FileAccess.file_exists(backup_path):
		var backup = _read_data(backup_path)
		if validator.call(backup):
			if expected_present:
				recovery_copy_path = _unique_path(path + ".corrompido")
				if DirAccess.copy_absolute(_absolute(path), _absolute(recovery_copy_path)) != OK:
					_block("Não foi possível preservar o arquivo danificado. Nada será sobrescrito.")
					return null
				allow_quarantined_primary = true
			status = "recovered"
			notice = "Progresso recuperado da cópia anterior; ações recentes podem estar ausentes."
			return backup
		if _unsupported_version(backup):
			_block("A cópia de segurança usa versão incompatível. Nada será sobrescrito.")
			return null
	if expected_present or FileAccess.file_exists(backup_path):
		_block("Não foi possível ler o progresso ou a cópia. Nada será sobrescrito.")
	return null

func write(path: String, data: Dictionary, validator: Callable) -> bool:
	if blocked:
		return false
	var present := FileAccess.file_exists(path)
	var current_hash := FileAccess.get_sha256(path) if present else ""
	if observed and (present != expected_present or (present and current_hash != expected_hash)):
		_block("O progresso foi alterado por outra sessão. Feche as cópias e reabra o jogo.")
		return false
	var primary_valid := false
	if present:
		primary_valid = validator.call(_read_data(path))
		if not primary_valid and not allow_quarantined_primary:
			_block("O arquivo de progresso é inválido. Nada será sobrescrito.")
			return false
	var encoded := JSON.stringify(data)
	if not validator.call(JSON.parse_string(encoded)):
		_block("O progresso atual é inválido. Nada será sobrescrito.")
		return false
	var temporary := _unique_path(path + ".novo")
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		notice = "Não foi possível salvar o progresso."
		return false
	file.store_string(encoded)
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		_remove_temporary(temporary)
		notice = "Não foi possível gravar o progresso."
		return false
	if primary_valid:
		var old_backup_path := path + ".bak"
		if FileAccess.file_exists(old_backup_path):
			var old_backup = _read_data(old_backup_path)
			if _unsupported_version(old_backup):
				_remove_temporary(temporary)
				_block("A cópia de segurança usa versão incompatível. Nada será sobrescrito.")
				return false
			if not validator.call(old_backup):
				var preserved := _unique_path(old_backup_path + ".invalido")
				if DirAccess.copy_absolute(_absolute(old_backup_path), _absolute(preserved)) != OK:
					_remove_temporary(temporary)
					notice = "Não foi possível preservar a cópia de segurança anterior."
					return false
		var backup_temp := _unique_path(path + ".backup")
		if DirAccess.copy_absolute(_absolute(path), _absolute(backup_temp)) != OK:
			_remove_temporary(temporary)
			notice = "Não foi possível preparar a cópia de segurança."
			return false
		if _replace_file(backup_temp, path + ".bak") != OK:
			_remove_temporary(backup_temp)
			_remove_temporary(temporary)
			notice = "Não foi possível atualizar a cópia de segurança."
			return false
	if _replace_file(temporary, path) != OK:
		_remove_temporary(temporary)
		notice = "Não foi possível finalizar o salvamento."
		return false
	observed = true
	expected_present = true
	expected_hash = FileAccess.get_sha256(path)
	allow_quarantined_primary = false
	if status != "recovered":
		status = "saved"
		notice = ""
	return true

func _read_data(path: String) -> Variant:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return null
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return null
	return parser.data

func _unsupported_version(data: Variant) -> bool:
	if not data is Dictionary or not data.has("schema_version"): return false
	for version in supported_versions:
		if data["schema_version"] == version: return false
	return true

func _block(message: String) -> void:
	blocked = true
	status = "blocked"
	notice = message

func _unique_path(prefix: String) -> String:
	return "%s.%d.%d" % [prefix, OS.get_process_id(), Time.get_ticks_usec()]

func _absolute(path: String) -> String:
	return ProjectSettings.globalize_path(path)

func _replace_file(source: String, destination: String) -> Error:
	return DirAccess.rename_absolute(_absolute(source), _absolute(destination))

func _remove_temporary(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(_absolute(path))
