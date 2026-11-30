extends SceneTree
func _initialize() -> void:
	call_deferred("run_test")
func run_test() -> void:
	var state = root.get_node("GameState")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	state.coins = 0
	state.recycling_complete = false
	state.recycling_center = false
	state.bag_unlocked = false
	state.bag_scraps = []
	state.recycling_inventory = []
	state.recycling_sorted = []
	for repetition in range(2):
		main.start_challenge()
		for index in range(main.ITEMS.size()):
			main.select_waste(index)
			main.open_station()
			main.select_inventory(index)
			if index == 0:
				main.choose_bin("Metal")
				assert(main.inventory.has(index) and main.sorted_items.is_empty())
			main.choose_bin(main.ITEMS[index][1])
		assert(state.coins == (50 if repetition == 0 else 30) and state.recycling_complete)
		if repetition == 0:
			main.build_center()
			assert(state.coins == 0 and state.recycling_center)
	main.queue_free()
	print("PASS: fluxo, erro, construção e recompensa repetida")
	quit()
