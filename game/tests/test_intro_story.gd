extends SceneTree

var main: Node

func _initialize() -> void:
	call_deferred("run_test")

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func button(title: String) -> Button:
	for child in main.panel.get_children():
		if child is Button and child.text == title: return child
	return null

func contains_text(value: String) -> bool:
	for child in main.panel.get_children():
		if child is Label and child.text.contains(value): return true
	return false

func click(control: Control) -> void:
	var pos := control.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = pos
		event.global_position = pos
		root.push_input(event, true)
		await process_frame
	await process_frame

func key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		root.push_input(event, true)
		await process_frame
	await process_frame

func run_test() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var state = root.get_node("GameState")
	var before: Dictionary = state._save_snapshot().duplicate(true)
	if button("Conhecer a história") == null:
		fail("entrada da história ausente"); return
	await click(button("Conhecer a história"))
	if main.phase != "intro" or not contains_text("Eco") or button("Próximo") == null or button("Pular história") == null:
		fail("apresentação inicial ou opções ausentes"); return
	var portrait: Node = main.panel.get_node_or_null("CharacterPortrait")
	if portrait == null or not portrait.visible or portrait.speaker != "Eco":
		fail("representação visual de Eco ausente"); return
	await key(KEY_ENTER)
	if not contains_text("Recic") or button("Anterior") == null:
		fail("avanço por teclado não apresentou Recic"); return
	portrait = main.panel.get_node_or_null("CharacterPortrait")
	if portrait == null or portrait.speaker != "Recic":
		fail("representação visual de Recic ausente"); return
	for control in main.panel.get_children():
		if control is Control and not root.get_visible_rect().encloses(control.get_global_rect()):
			fail("controle da introdução fora da tela"); return
	await click(button("Anterior"))
	if not contains_text("Eco"):
		fail("não retornou à fala anterior"); return
	await click(button("Pular história"))
	if main.phase != "city" or state._save_snapshot() != before:
		fail("pular não abriu cidade preservando progresso"); return
	main.show_menu()
	await process_frame
	await click(button("Conhecer a história"))
	await click(button("Próximo"))
	await click(button("Próximo"))
	if button("Explorar EcoVille") == null:
		fail("final da história não oferece entrada na cidade"); return
	await click(button("Explorar EcoVille"))
	if main.phase != "city" or state._save_snapshot() != before:
		fail("final da história alterou progresso ou não abriu cidade"); return
	main.show_menu()
	await process_frame
	if button("Explorar EcoVille") == null or button("Como jogar") == null:
		fail("menu perdeu acesso direto ou ajuda"); return
	main.queue_free()
	print("PASS: história repetível, navegável e sem alterar progresso")
	quit()
