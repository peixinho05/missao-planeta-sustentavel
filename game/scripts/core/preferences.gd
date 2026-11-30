extends RefCounted

var path := "user://settings.json"
var store = preload("res://scripts/core/save_store.gd").new()
var volume := 100
var reduce_motion := false
var panel_contrast := false
var notice := ""

func load_settings() -> bool:
	var data = store.read(path, _valid_data)
	if data == null:
		if store.blocked:
			notice = "Não foi possível ler as configurações. O arquivo foi preservado."
		_apply_audio()
		return false
	volume = int(data["volume"])
	reduce_motion = data["reduce_motion"]
	panel_contrast = data.get("panel_contrast", false)
	notice = "Configurações recuperadas da cópia anterior." if store.status == "recovered" else ""
	_apply_audio()
	return true

func set_volume(value: int) -> bool:
	if value < 0 or value > 100: return false
	return _save(value, reduce_motion, panel_contrast)

func set_reduce_motion(value: bool) -> bool:
	return _save(volume, value, panel_contrast)

func set_panel_contrast(value: bool) -> bool:
	return _save(volume, reduce_motion, value)

func _save(new_volume: int, new_reduce_motion: bool, new_panel_contrast: bool) -> bool:
	var data := {"schema_version": 1, "volume": new_volume, "reduce_motion": new_reduce_motion, "panel_contrast": new_panel_contrast}
	if not store.write(path, data, _valid_data):
		notice = "Não foi possível salvar as configurações. Tente novamente."
		return false
	volume = new_volume
	reduce_motion = new_reduce_motion
	panel_contrast = new_panel_contrast
	notice = ""
	_apply_audio()
	return true

func _valid_data(data: Variant) -> bool:
	if not data is Dictionary or data.get("schema_version") != 1: return false
	var level = data.get("volume")
	if not (level is int or level is float) or not is_finite(level): return false
	if level < 0 or level > 100 or level != floor(level): return false
	return data.get("reduce_motion") is bool and data.get("panel_contrast", false) is bool

func _apply_audio() -> void:
	var bus := AudioServer.get_bus_index("Master")
	if bus < 0: return
	AudioServer.set_bus_mute(bus, volume == 0)
	AudioServer.set_bus_volume_db(bus, linear_to_db(float(volume) / 100.0) if volume > 0 else -80.0)
