extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func run_test() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var state = root.get_node("GameState")
	state.recycling_inventory = [0]
	state.recycling_sorted = []
	main.start_challenge()
	main.open_station()
	var seen: Array = []
	for bin in main.map_challenge.bin_buttons:
		var symbol: Node = bin.get_node_or_null("BinSymbol")
		if symbol == null or not symbol.visible or symbol.category != bin.text or bin.text in seen:
			printerr("FAIL: coletor sem símbolo e nome identificável"); quit(1); return
		if symbol.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			printerr("FAIL: símbolo intercepta o coletor"); quit(1); return
		seen.append(bin.text)
	if seen.size() != 5:
		printerr("FAIL: categorias ausentes"); quit(1); return
	main.queue_free()
	print("PASS: coletores com símbolo, nome e sem interceptar clique")
	quit()
