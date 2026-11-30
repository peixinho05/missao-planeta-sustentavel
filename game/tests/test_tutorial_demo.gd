extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	main.start_challenge()
	await process_frame
	var demo_button: Button
	for child in main.panel.get_children():
		if child is Button and child.text == "Ver demonstração": demo_button = child
	if demo_button == null:
		printerr("FAIL: demonstração não está disponível"); quit(1); return
	demo_button.pressed.emit()
	await process_frame
	var demo = main.get_node_or_null("RecyclingDemo")
	if demo == null or not demo.visible:
		printerr("FAIL: demonstração não abriu"); quit(1); return
	if demo.size.y > root.get_visible_rect().size.y:
		printerr("FAIL: demonstração ultrapassa a altura da tela: ", demo.size); quit(1); return
	if main.inventory != [] or main.sorted_items != []:
		printerr("FAIL: demonstração alterou a missão"); quit(1); return
	if demo.get_node_or_null("Example") == null:
		printerr("FAIL: exemplo visual não foi criado"); quit(1); return
	var start_x: float = main.demo_item.position.x
	await create_timer(0.4).timeout
	if main.demo_item.position.x <= start_x:
		printerr("FAIL: exemplo não foi animado"); quit(1); return
	demo.hide()
	await process_frame
	if main.demo_tween and main.demo_tween.is_running():
		printerr("FAIL: animação continuou após fechar a demonstração"); quit(1); return
	demo_button.pressed.emit()
	if not demo.visible:
		printerr("FAIL: demonstração não pode ser repetida"); quit(1); return
	main.queue_free()
	print("PASS: demonstração abre, repete e preserva a missão")
	quit()
