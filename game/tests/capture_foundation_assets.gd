extends SceneTree

# Mostra os modelos em escala de apresentação, não em escala relativa entre si.
func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var scene := Node3D.new()
	root.add_child(scene)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color("d6ecf1")
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color.WHITE
	environment.environment.ambient_light_energy = 0.8
	scene.add_child(environment)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -30, 0)
	scene.add_child(light)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 19.0
	scene.add_child(camera)
	camera.look_at_from_position(Vector3(0, 7, 16), Vector3(0, 1, 0), Vector3.UP)
	var names := ["house_basic", "road_basic", "tree_basic", "waste_pet", "bin_plastic"]
	var sizes := [1.0, 0.85, 1.3, 4.0, 2.5]
	var layer := CanvasLayer.new()
	scene.add_child(layer)
	for index in range(names.size()):
		var model = load("res://assets/models/" + names[index] + ".glb").instantiate()
		model.position = Vector3((index - 2) * 5.2, 0, 0)
		model.scale = Vector3.ONE * sizes[index]
		scene.add_child(model)
		var label := Label.new()
		label.text = names[index]
		label.add_theme_color_override("font_color", Color("1d3835"))
		label.position = camera.unproject_position(model.position) + Vector2(-45, 35)
		layer.add_child(label)
	await create_timer(0.5).timeout
	var err := root.get_texture().get_image().save_png("res://../.tools/foundation_assets.png")
	if err != OK:
		printerr("FAIL: captura dos modelos: ", err)
		quit(1); return
	print("PASS: captura dos cinco modelos; escalas de apresentação independentes")
	scene.queue_free()
	quit()
