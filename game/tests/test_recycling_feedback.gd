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
	state.save_path = "user://feedback_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	state.save_store = load("res://scripts/core/save_store.gd").new()
	state.recycling_complete = false
	state.recycling_center = false
	state.coins = 0
	state.recycling_inventory = []
	state.recycling_sorted = []
	state.bag_scraps = []
	state.bag_unlocked = false
	state.recovered_materials = {}
	main.start_challenge()
	var expected := ["limpo", "limpo", "vazia", "vazia", "adult", "compostagem"]
	for index in range(6):
		main.select_waste(index)
		main.open_station()
		if index == 0 and not main.feedback.to_lower().contains("arraste"):
			fail("instrução de arraste ausente"); return
		main.select_inventory(index)
		var wrong := "Metal" if main.ITEMS[index][1] != "Metal" else "Papel"
		main.choose_bin(wrong)
		if index not in main.inventory or not main.feedback.to_lower().contains(main.ITEMS[index][1].to_lower()):
			fail("erro não explicou o material ou removeu o item"); return
		main.choose_bin(main.ITEMS[index][1])
		if not main.feedback.to_lower().contains(expected[index]):
			fail("acerto sem orientação específica: " + str(index)); return
	if main.phase != "result" or state.coins != 50:
		fail("feedback impediu conclusão da missão"); return
	var last_tip_visible := false
	for child in main.panel.get_children():
		if child is Label and child.text.to_lower().contains("compostagem"): last_tip_visible = true
	if not last_tip_visible: fail("orientação do último item não aparece no resultado"); return
	main.queue_free()
	print("PASS: orientação por material e erros sem punição")
	quit()
