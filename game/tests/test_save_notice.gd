extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	if not "save_notice_panel" in main:
		printerr("FAIL: aviso de salvamento ausente"); quit(1); return
	var state = root.get_node("GameState")
	state.save_status_changed.emit("Não foi possível salvar.")
	if not main.save_notice_panel.visible or not "Não foi possível salvar." in main.save_notice_label.text:
		printerr("FAIL: erro de salvamento não está visível"); quit(1); return
	state.save_status_changed.emit("")
	if main.save_notice_panel.visible:
		printerr("FAIL: aviso não desapareceu"); quit(1); return
	main.queue_free()
	print("PASS: avisos de salvamento visíveis e atualizados")
	quit()
