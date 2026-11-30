extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	var folder := "user://center_failure_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_path = folder + "/progress.json"
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.recycling_complete = true
	state.recycling_center = true
	state.recovered_materials = {"Plástico": 1, "Orgânico": 1}
	state.city_upgrades = []
	main.show_recycling_center()
	main.create_city_upgrade("jardineira")
	if not main.center_message.to_lower().contains("salvar"):
		fail("falha de salvamento foi confundida com falta de materiais"); return
	if state.recovered_materials["Plástico"] != 1 or state.recovered_materials["Orgânico"] != 1 or not state.city_upgrades.is_empty():
		fail("erro de gravação consumiu materiais ou criou melhoria"); return
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder)) != OK:
		fail("preparar diretório de teste"); return
	main.create_city_upgrade("jardineira")
	if "jardineira" not in state.city_upgrades or state.recovered_materials["Plástico"] != 0:
		fail("melhoria não pôde ser tentada novamente"); return
	var restored = load("res://scripts/core/game_state.gd").new()
	restored.save_path = state.save_path
	if not restored.load_progress() or "jardineira" not in restored.city_upgrades:
		fail("melhoria não persistiu após repetição"); return
	restored.free()
	main.queue_free()
	print("PASS: centro distingue falha de gravação e preserva materiais")
	quit()
