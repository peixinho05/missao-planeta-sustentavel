extends SceneTree
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in range(8):
		await process_frame
	root.get_texture().get_image().save_png("res://../.tools/menu.png")
	root.get_node("GameState").recycling_center = false
	root.get_node("GameState").recycling_complete = false
	root.get_node("GameState").coins = 0
	main.show_city()
	for i in range(8):
		await process_frame
	root.get_texture().get_image().save_png("res://../.tools/city.png")
	main.queue_free()
	quit()
