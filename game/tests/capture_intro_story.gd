extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.start_intro()
	await create_timer(0.3).timeout
	var err := root.get_texture().get_image().save_png("res://../.tools/intro_eco.png")
	if err != OK: printerr("FAIL: captura da introdução: ", err); quit(1); return
	main.intro_next()
	await create_timer(0.3).timeout
	err = root.get_texture().get_image().save_png("res://../.tools/intro_recic.png")
	if err != OK: printerr("FAIL: captura de Recic: ", err); quit(1); return
	main.queue_free()
	print("PASS: capturas da introdução")
	quit()
