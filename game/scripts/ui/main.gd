extends Node3D

const ITEMS := [
	["Jornal", "Papel"], ["Caixa de papelão", "Papel"],
	["Garrafa PET", "Plástico"], ["Lata de alumínio", "Metal"],
	["Garrafa de vidro", "Vidro"], ["Casca de banana", "Orgânico"]
]
const RECYCLING_MAP := preload("res://scripts/missions/recycling_map.gd")
const WASTE_VISUALS := preload("res://scripts/missions/waste_visuals.gd")
const PROGRESSION := preload("res://scripts/core/progression.gd")
const ASSESSMENT_BANK := preload("res://scripts/education/assessment_bank.gd")
const ECO_THEME := preload("res://scripts/ui/eco_theme.gd")
const RECYCLING_TIPS := {
	"Papel": "Papel limpo e seco ajuda na reciclagem.",
	"Plástico": "Deixe a embalagem vazia antes de separar.",
	"Metal": "Separe a lata vazia para a coleta.",
	"Vidro": "Se houver vidro quebrado, avise uma pessoa adulta.",
	"Orgânico": "Restos de alimentos podem ir para compostagem."
}
const INTRO_LINES := [
	{"speaker": "Eco", "text": "Bem-vindo a EcoVille! Nossa cidade precisa de guardiões como você."},
	{"speaker": "Recic", "text": "Há resíduos pelas ruas. Vamos recolher e separar cada material!"},
	{"speaker": "Eco", "text": "Com EcoPoints e boas ideias, poderemos melhorar a cidade aos poucos."}
]
var intro_dialogue = preload("res://scripts/dialogue/dialogue_sequence.gd").new()
var panel: VBoxContainer
var status_label: Label
var save_notice_panel: PanelContainer
var save_notice_label: Label
var tutorial = preload("res://scripts/tutorials/recycling_tutorial.gd").new()
var tutorial_target: Control
var tutorial_time := 0.0
var demo_window: AcceptDialog
var demo_item: Label
var demo_tween: Tween
var recic_dialog: AcceptDialog
var city_objects: Node3D
var camera: Camera3D
var terrain_mesh: MeshInstance3D
var map_dragging := false
var return_city_position := Vector3(14, 17, 14)
var return_city_size := 24.0
var map_challenge: Node3D
var water_layer: CanvasLayer
var water_scene: Control
var water_feedback := ""
var water_tutorial = preload("res://scripts/tutorials/water_tutorial.gd").new()
var water_practice_mode := false
var water_practice_actions: Array = []
var water_demo_window: AcceptDialog
var water_demo_drop: Label
var water_demo_tap: Label
var water_demo_tween: Tween
var energy_layer: CanvasLayer
var energy_scene: Control
var energy_feedback := ""
var energy_tutorial = preload("res://scripts/tutorials/energy_tutorial.gd").new()
var energy_practice_mode := false
var energy_practice_actions: Array = []
var energy_demo_window: AcceptDialog
var energy_demo_light: Label
var energy_demo_tween: Tween
var certificate_layer: CanvasLayer
var certificate_art: Control
var preferences = preload("res://scripts/core/preferences.gd").new()
var education = preload("res://scripts/core/education_data.gd").new()
var education_message := ""
var education_confirm: ConfirmationDialog
var education_delete_confirm: ConfirmationDialog
var education_notice_panel: PanelContainer
var education_notice_label: Label
var assessment_kind := ""
var assessment_index := 0
var assessment_answers: Array = []
var assessment_rating := ""
var assessment_message := ""
var settings_back := "menu"
var settings_volume_label: Label
var settings_notice_label: Label
var settings_slider: HSlider
var sorted_items: Array = []
var inventory: Array = []
var bag_scraps: Array = []
var phase := "menu"
var item_index := 0
var selected := false
var feedback := ""
var center_marker: Button
var police_marker: Button
var plaza_marker: Button
var home_marker: Button
var energy_marker: Button
var police_message := ""
var officers: Array[Node3D] = []
var forest_trees: Array[Node3D] = []
var center_message := ""
var city_message := ""
var project_message := ""
var simulation_label: Label
var cars: Array[Node3D] = []
var water_mesh: MeshInstance3D
var city_clock := 0.0
const DAY_SECONDS := 12.0

func _ready() -> void:
	preferences.load_settings()
	GameState.load_progress()
	_build_world()
	_build_ui()
	education.recording_failed.connect(_education_recording_failed)
	show_menu()

func _build_world() -> void:
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 24
	camera.position = Vector3(14, 17, 14)
	add_child(camera)
	camera.look_at_from_position(camera.position, Vector3.ZERO, Vector3.UP)
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("e2f2f7")
	environment.ambient_light_energy = 0.50
	world_environment.environment = environment
	add_child(world_environment)
	var light := DirectionalLight3D.new()
	light.light_color = Color("fff6e6")
	light.light_energy = 0.72
	light.shadow_opacity = 0.42
	light.shadow_enabled = true
	light.directional_shadow_max_distance = 58
	light.rotation_degrees = Vector3(-52, -32, 0)
	add_child(light)
	city_objects = Node3D.new()
	add_child(city_objects)
	_refresh_city()

func _box(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material_override = material
	mesh.position = pos
	city_objects.add_child(mesh)
	return mesh

func _asset(asset_name: String, pos: Vector3) -> Node3D:
	var packed := load("res://assets/models/" + asset_name + ".glb") as PackedScene
	if packed == null:
		push_warning("Modelo não disponível: " + asset_name)
		return null
	var wrapper := Node3D.new()
	wrapper.name = asset_name
	wrapper.position = pos
	city_objects.add_child(wrapper)
	var model := packed.instantiate()
	wrapper.add_child(model)
	if asset_name == "house_basic":
		var palette := [Color("b95d40"), Color("477e78"), Color("9d6947")]
		var variant := posmod(roundi(pos.x / 4.0), palette.size())
		for part in model.find_children("*", "MeshInstance3D", true, false):
			var piece := part as MeshInstance3D
			for surface in piece.mesh.get_surface_count():
				var paint := piece.mesh.surface_get_material(surface) as StandardMaterial3D
				if paint and paint.resource_name == "red":
					var roof_paint := paint.duplicate() as StandardMaterial3D
					roof_paint.albedo_color = palette[variant]
					piece.set_surface_override_material(surface, roof_paint)
	return wrapper

func _refresh_city() -> void:
	cars.clear()
	officers.clear()
	forest_trees.clear()
	for child in city_objects.get_children():
		city_objects.remove_child(child)
		child.queue_free()
	terrain_mesh = _box(Vector3(0, -0.25, 0), Vector3(32, 0.5, 20), Color("a2d687"))
	_box(Vector3(0, -0.68, 0), Vector3(31.7, 0.36, 19.7), Color("c4a882"))
	_box(Vector3(0, -1.02, 0), Vector3(31.3, 0.34, 19.3), Color("8d7a65"))
	_box(Vector3(11.4, -0.19, 2.0), Vector3(8.0, 0.36, 5.0), Color("70ab64"))
	_box(Vector3(0, 0.03, -5.02), Vector3(32, 0.10, 0.18), Color("c5bdab"))
	_box(Vector3(0, 0.03, -5.98), Vector3(32, 0.10, 0.18), Color("c5bdab"))
	water_mesh = _box(Vector3(0, 0.015, -5.5), Vector3(32, 0.08, 0.84), Color("738775"))
	(water_mesh.material_override as StandardMaterial3D).roughness = 0.18
	_box(Vector3(0, 0.08, -5.5), Vector3(1.8, 0.16, 1.44), Color("c9b493"))
	_box(Vector3(0, 0.03, -7.0), Vector3(1.8, 0.06, 2.0), Color("868b85"))
	if GameState.city_sim.trips >= 1:
		_box(Vector3(-4, 0.045, 1.25), Vector3(19, 0.08, 0.46), Color("3ca995"))
		for stripe_x in range(-12, 6, 2):
			_box(Vector3(stripe_x, 0.095, 1.25), Vector3(0.48, 0.02, 0.048), Color("fff1c3"))
	for x in [-14, -10, -6, -2, 2, 6, 10, 14]:
		_asset("road_basic", Vector3(x, 0, 0))
	for x in [-14, -10, -6, -4, 6, 7.6]:
		_asset("tree_basic", Vector3(x, 0, 4))
	for rail_x in [-0.82, 0.82]:
		_box(Vector3(rail_x, 0.44, -5.5), Vector3(0.08, 0.09, 1.42), Color("846448"))
		for rail_z in [-6.1, -4.9]:
			_box(Vector3(rail_x, 0.27, rail_z), Vector3(0.12, 0.42, 0.12), Color("a17754"))
	for bank_x in [-14.0, -10.5, -5.0, 3.0, 10.0, 14.8]:
		for reed in range(3):
			var height := 0.23 + reed * 0.075
			_box(Vector3(bank_x + reed * 0.11, height / 2, -5.02), Vector3(0.08, height, 0.09), Color("568352"))
	_asset("riverside", Vector3.ZERO)
	for x in [8]:
		_box(Vector3(x + 0.23, 0.03, -6.72), Vector3(0.64, 0.06, 0.53), Color("cfb891"))
		_asset("house_basic", Vector3(x, 0, -8))
	_box(Vector3(-11, 0.05, 3), Vector3(4, 0.1, 3), Color("94cc88"))
	_box(Vector3(-11, 0.3, 3), Vector3(1.2, 0.6, 0.8), Color("d6a16b"))
	for i in range(3):
		if GameState.garden[i] > 0:
			var tree := _asset("tree_basic", Vector3(2.2 + i * 1.5, 0, 8.8))
			if tree:
				tree.scale = Vector3.ONE * (0.4 if GameState.garden[i] == 1 else 0.8)
	# Praça de coleta, com geometria provisória separada das melhorias.
	
	
	_asset("house_basic", Vector3(-4, 0, -3))
	_asset("house_basic", Vector3(4, 0, -3))
	# Estação de energia e estruturas cívicas modeladas no estilo EcoVille.
	_asset("energy_station", Vector3(12, 0, -3.0))
	_asset("bin_plastic", Vector3(3, 0, 2))
	if GameState.recycling_center:
		_asset("recycling_center", Vector3(0, 0, 3))
	if not GameState.recycling_complete:
		for index in range(ITEMS.size()):
			if index in GameState.recycling_inventory or index in GameState.recycling_sorted: continue
			var waste: Node3D = WASTE_VISUALS.create_waste(index)
			if waste:
				waste.name = "street_waste_%d" % index
				waste.position = RECYCLING_MAP.positions_for_day(GameState.city_sim.day)[index]
				city_objects.add_child(waste)
	if "jardineira" in GameState.city_upgrades:
		_asset("jardineira", Vector3(3.8, 0, 4.4))
	if "lixeira_praca" in GameState.city_upgrades:
		_asset("lixeira_praca", Vector3(2.0, 0, 4.8))

	var projects: Array = GameState.city_sim.projects
	if "electric_factory" in projects:
		_asset("electric_factory", Vector3(7, 0, -4.3))
	if "tv_campaign" in projects:
		_asset("tv_campaign", Vector3(6.9, 0, 5.0))
	if "solar_grid" in projects:
		var solar_panel := _asset("solar_panel", Vector3(-4, 2.24, -3))
		if solar_panel: solar_panel.name = "PainelSolar"
	if "rain_capture" in projects:
		var cistern := _asset("cistern", Vector3(-6, 0, -3))
		if cistern: cistern.name = "Cisterna"
	_asset("police_station", Vector3(4.7, 0, 2.5))
	_spawn_forest()
	_spawn_cars()
	_spawn_officers()
	_update_simulation_visuals()

func _spawn_forest() -> void:
	for z in [0.8, 2.5]:
		for x in [8.5, 10.0, 11.5, 13.0, 14.5]:
			var root := Node3D.new()
			root.position = Vector3(x, 0, z)
			city_objects.add_child(root)
			var tree := preload("res://assets/models/tree_basic.glb").instantiate() as Node3D
			tree.name = "Tree"
			tree.scale = Vector3.ONE * 0.72
			root.add_child(tree)
			var bark := StandardMaterial3D.new()
			bark.albedo_color = Color("805c3f")
			var stump := MeshInstance3D.new()
			stump.name = "Stump"
			var stump_mesh := BoxMesh.new()
			stump_mesh.size = Vector3(0.32, 0.18, 0.32)
			stump.mesh = stump_mesh
			stump.position.y = 0.09
			stump.material_override = bark
			root.add_child(stump)
			forest_trees.append(root)

func _spawn_officers() -> void:
	var officer_scene := load("res://assets/models/officer_model.glb") as PackedScene
	for index in range(GameState.city_sim.police_level + 1):
		var officer := Node3D.new()
		officer.position = Vector3(5.0 + index * 1.7, 0, 1.6)
		if officer_scene:
			officer.add_child(officer_scene.instantiate())
		city_objects.add_child(officer)
		officers.append(officer)

func _extract_mesh(packed: PackedScene) -> Mesh:
	if packed == null: return null
	var temp := packed.instantiate()
	var found: Mesh = null
	for child in temp.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if mi and mi.mesh:
			found = mi.mesh
			break
	temp.free()
	return found

func _spawn_cars() -> void:
	var body_mesh := _extract_mesh(load("res://assets/models/car_body.glb") as PackedScene)
	var trim_scene := load("res://assets/models/car_trim.glb") as PackedScene
	for index in range(4):
		var car := Node3D.new()
		car.position = Vector3(-12.0 + index * 8.0, 0.08, 0)
		var body := MeshInstance3D.new()
		if body_mesh:
			body.mesh = body_mesh
		else:
			var fallback := BoxMesh.new()
			fallback.size = Vector3(1.0, 0.4, 0.6)
			body.mesh = fallback
			body.position.y = 0.25
		body.material_override = StandardMaterial3D.new()
		car.add_child(body)
		if trim_scene:
			car.add_child(trim_scene.instantiate())
		city_objects.add_child(car)
		cars.append(car)

func _update_simulation_visuals() -> void:
	var electric_count := roundi(GameState.city_sim.electric_share * cars.size() / 100.0)
	for index in range(cars.size()):
		var body: MeshInstance3D = cars[index].get_child(0)
		var material: StandardMaterial3D = body.material_override
		material.albedo_color = Color("42b8dd") if index < electric_count else Color("d96758")
	var visible_trees := clampi(roundi(GameState.city_sim.forest_cover / 10.0), 0, forest_trees.size())
	for index in range(forest_trees.size()):
		forest_trees[index].get_node("Tree").visible = index < visible_trees
		forest_trees[index].get_node("Stump").visible = index >= visible_trees
	if is_instance_valid(water_mesh):
		var material: StandardMaterial3D = water_mesh.material_override
		material.albedo_color = Color("6b8273").lerp(Color("45b7cc"), clampf((GameState.city_sim.water_quality - 30.0) / 50.0, 0.0, 1.0))

func _build_ui() -> void:
	var notice_layer := CanvasLayer.new()
	notice_layer.layer = 4
	add_child(notice_layer)
	save_notice_panel = PanelContainer.new()
	save_notice_panel.theme = ECO_THEME.build_theme(false)
	ECO_THEME.style_notice_panel(save_notice_panel)
	save_notice_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	save_notice_panel.position = Vector2(-410, 18)
	save_notice_panel.custom_minimum_size = Vector2(390, 0)
	save_notice_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notice_layer.add_child(save_notice_panel)
	save_notice_label = Label.new()
	save_notice_label.custom_minimum_size.x = 360
	save_notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	save_notice_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	save_notice_panel.add_child(save_notice_label)
	GameState.save_status_changed.connect(_show_save_notice)
	_show_save_notice(GameState.save_notice)
	education_notice_panel = PanelContainer.new()
	education_notice_panel.theme = ECO_THEME.build_theme(false)
	ECO_THEME.style_notice_panel(education_notice_panel, Color("e6f4f7"), Color("4b9cb0"))
	education_notice_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	education_notice_panel.position = Vector2(-410, 90)
	education_notice_panel.custom_minimum_size = Vector2(390, 0)
	education_notice_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	education_notice_panel.visible = false
	notice_layer.add_child(education_notice_panel)
	education_notice_label = Label.new()
	education_notice_label.custom_minimum_size.x = 360
	education_notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	education_notice_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	education_notice_panel.add_child(education_notice_label)
	var layer := CanvasLayer.new()
	add_child(layer)
	var background := PanelContainer.new()
	background.set_anchors_preset(Control.PRESET_TOP_LEFT)
	background.position = Vector2(18, 18)
	background.custom_minimum_size = Vector2(396, 0)
	layer.add_child(background)
	panel = VBoxContainer.new()
	panel.add_theme_constant_override("separation", 6)
	background.add_child(panel)
	_apply_panel_contrast()
	var city_layer := CanvasLayer.new()
	city_layer.layer = 2
	add_child(city_layer)
	home_marker = _city_marker(city_layer, "CASA • ÁGUA", "Visitar casa", show_home, Color("2886bd"), Vector2(132, 36))
	energy_marker = _city_marker(city_layer, "ENERGIA • PROJETOS", "Ver projetos de energia", show_city_projects, Color("cf841f"), Vector2(162, 36))
	plaza_marker = _city_marker(city_layer, "PRAÇA • COLETA", "Iniciar coleta na praça", start_tutorial, Color("2a9461"), Vector2(142, 36))
	center_marker = _city_marker(city_layer, "CENTRO ♻", "Visitar centro de coleta", show_recycling_center, Color("228578"), Vector2(114, 36))
	police_marker = _city_marker(city_layer, "DELEGACIA", "Visitar delegacia ambiental", show_police_station, Color("325c87"), Vector2(112, 36))

func _city_marker(layer: CanvasLayer, title: String, hint: String, action: Callable, badge_color: Color = Color("2a9461"), badge_size: Vector2 = Vector2(144, 36)) -> Button:
	var marker := Button.new()
	marker.text = title
	marker.tooltip_text = hint
	marker.custom_minimum_size = badge_size
	marker.size = badge_size
	marker.visible = false
	ECO_THEME.style_map_badge(marker, badge_color)
	marker.pressed.connect(action)
	layer.add_child(marker)
	return marker

func _show_save_notice(message: String) -> void:
	save_notice_label.text = message
	save_notice_panel.visible = not message.is_empty()

func _education_recording_failed(message: String) -> void:
	education_message = message
	education_notice_label.text = message
	education_notice_panel.visible = true

func move_city_camera(screen_delta: Vector2) -> void:
	if not _can_move_map(): return
	var right := Vector3(camera.basis.x.x, 0, camera.basis.x.z).normalized()
	var forward := Vector3(-camera.basis.z.x, 0, -camera.basis.z.z).normalized()
	var offset := camera.position - Vector3(14, 17, 14)
	offset += right * screen_delta.x + forward * screen_delta.y
	offset.x = clampf(offset.x, -10.0, 10.0)
	offset.z = clampf(offset.z, -6.0, 6.0)
	camera.position = Vector3(14, 17, 14) + offset

func zoom_city_camera(amount: float) -> void:
	if not _can_move_map(): return
	camera.size = clampf(camera.size + amount, 13.0, 30.0 if phase == "challenge" else 34.0)

func _can_move_map() -> bool:
	if is_instance_valid(recic_dialog) and recic_dialog.visible: return false
	if is_instance_valid(demo_window) and demo_window.visible: return false
	return phase == "city" or (phase == "challenge" and is_instance_valid(map_challenge) and map_challenge.mode == "waste")

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_F2 and event.pressed and not event.echo:
		_read_current_panel()
		get_viewport().set_input_as_handled()
		return
	if not _can_move_map():
		map_dragging = false
		return
	if phase == "challenge" and ((event is InputEventKey and event.pressed and event.physical_keycode in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_Q, KEY_E, KEY_R]) or (event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN])):
		map_challenge.stop_camera_transition()
	if event is InputEventKey and event.pressed and not event.ctrl_pressed and not event.alt_pressed:
		match event.physical_keycode:
			KEY_W: move_city_camera(Vector2(0, 1.5))
			KEY_S: move_city_camera(Vector2(0, -1.5))
			KEY_A: move_city_camera(Vector2(-1.5, 0))
			KEY_D: move_city_camera(Vector2(1.5, 0))
			KEY_Q: zoom_city_camera(2.0)
			KEY_E: zoom_city_camera(-2.0)
			KEY_R:
				camera.position = Vector3(14, 17, 14)
				camera.size = 19.0 if phase == "challenge" else 24.0
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			map_dragging = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_city_camera(-2.0)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_city_camera(2.0)
	elif event is InputEventMouseMotion and map_dragging:
		var units := camera.size / maxf(float(get_viewport().get_visible_rect().size.y), 1.0)
		move_city_camera(Vector2(-event.relative.x, event.relative.y) * units)

func _place_city_marker(marker: Button, world_position: Vector3, enabled: bool) -> void:
	if not enabled:
		marker.visible = false
		return
	marker.position = camera.unproject_position(world_position) - marker.size / 2.0
	var marker_rect := Rect2(marker.position, marker.size)
	var hud_rect: Rect2 = panel.get_parent().get_global_rect()
	var viewport_rect := get_viewport().get_visible_rect()
	marker.visible = viewport_rect.encloses(marker_rect) and not marker_rect.intersects(hud_rect)

func _process(delta: float) -> void:
	if is_instance_valid(tutorial_target):
		if preferences.reduce_motion:
			tutorial_target.modulate = Color(1.0, 0.9, 0.6)
		else:
			tutorial_time += delta
			tutorial_target.modulate = Color(1.0, 0.8 + 0.2 * sin(tutorial_time * 4.0), 0.45 + 0.3 * sin(tutorial_time * 4.0))
	if center_marker and camera:
		_place_city_marker(center_marker, Vector3(0, 1.5, 3), phase == "city" and GameState.recycling_center)
	if police_marker and camera:
		_place_city_marker(police_marker, Vector3(4.7, 1.3, 2.5), phase == "city")
	if plaza_marker and camera:
		_place_city_marker(plaza_marker, Vector3(6.0, 0.6, 7.0), phase == "city")
	if home_marker and camera:
		_place_city_marker(home_marker, Vector3(8, 2.5, -8), phase == "city")
	if energy_marker and camera:
		_place_city_marker(energy_marker, Vector3(12, 1.5, -3), phase == "city")
	if phase in ["city", "city_information", "city_controls", "city_points"]:
		if not preferences.reduce_motion:
			for officer in officers:
				if is_instance_valid(officer): officer.position.x = 5.0 + fposmod(officer.position.x - 5.0 + delta * 0.6, 9.0)
			for car in cars:
				if is_instance_valid(car): car.position.x = fposmod(car.position.x + delta * 1.25 + 15.5, 31.0) - 15.5
		city_clock += delta
		if city_clock >= DAY_SECONDS:
			city_clock = fmod(city_clock, DAY_SECONDS)
			_advance_city()

func _advance_city() -> void:
	GameState.advance_city_day()
	var positions: Array = RECYCLING_MAP.positions_for_day(GameState.city_sim.day)
	for child in city_objects.get_children():
		if str(child.name).begins_with("street_waste_"):
			var index := int(str(child.name).trim_prefix("street_waste_"))
			child.position = positions[index]
	_update_simulation_visuals()
	if phase == "city_information" and is_instance_valid(simulation_label):
		simulation_label.text = _simulation_summary()

func _simulation_summary() -> String:
	var sim = GameState.city_sim
	var p: Dictionary = sim.pollution()
	return "Dia %d • Poluição: %d pontos\nVeículos %d | Pessoas %d | Energia %d | Água %d\nFrota elétrica %d%% | Energia renovável %d%%\nDesperdício de água %d • Pontos fictícios\nFloresta %d/100 | Delegacia nível %d/3" % [sim.day, p.total, p.vehicles, p.community, p.energy, p.water, roundi(sim.electric_share), roundi(sim.renewable_share), roundi(sim.water_waste), roundi(sim.forest_cover), sim.police_level]

func _clear() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		DisplayServer.tts_stop()
	for child in panel.get_children():
		panel.remove_child(child)
		child.queue_free()

func _portuguese_voices() -> PackedStringArray:
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return DisplayServer.tts_get_voices_for_language("pt")
	return PackedStringArray()

func _read_current_panel() -> void:
	var voices := _portuguese_voices()
	if voices.is_empty():
		return
	if DisplayServer.tts_is_speaking():
		DisplayServer.tts_stop()
		return
	var lines := PackedStringArray()
	for child in panel.get_children():
		if child is Label and child.is_visible_in_tree() and not child.text.is_empty():
			lines.append(child.text)
	if not lines.is_empty() and preferences.volume > 0:
		DisplayServer.tts_speak(". ".join(lines), voices[0], preferences.volume)

func _text(value: String, size: int = 20) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 360
	label.add_theme_font_size_override("font_size", size)
	if size >= 24:
		ECO_THEME.style_title_label(label, preferences.panel_contrast)
	elif size <= 16:
		ECO_THEME.style_muted_label(label, preferences.panel_contrast)
	panel.add_child(label)
	return label

func _button(label: String, action: Callable, drag_item: int = -1) -> void:
	var first_button := true
	for child in panel.get_children():
		if child is Button:
			first_button = false
			break
	var button := Button.new()
	if drag_item >= 0:
		button.set_script(load("res://scripts/ui/recycling_drag_source.gd"))
		button.set("waste_index", drag_item)
		button.set("mission_id", map_challenge.get_instance_id())
	button.text = label
	button.custom_minimum_size = Vector2(360, 38)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if label in ["Explorar EcoVille", "Ajudar Gota", "Ajudar Volt", "Ver certificado", "Próximo", "Enviar respostas", "Enviar resposta"] or label.begins_with("Operação Cidade Limpa") or label.begins_with("Construir centro de coleta"):
		ECO_THEME.style_primary_button(button, preferences.panel_contrast)
	elif label.begins_with("Voltar") or label in ["Menu", "Ajuda", "Pular história", "Sair sem salvar", "Anterior"]:
		ECO_THEME.style_secondary_button(button, preferences.panel_contrast)
	button.pressed.connect(action)
	panel.add_child(button)
	if first_button and phase != "challenge":
		_focus_if_attached.call_deferred(button)

func _focus_if_attached(button: Variant) -> void:
	if is_instance_valid(button) and button.is_inside_tree():
		button.grab_focus()

func show_menu() -> void:
	_clear_map_challenge()
	_clear_certificate_art()
	phase = "menu"
	_clear()
	_text("MISSÃO PLANETA SUSTENTÁVEL", 25)
	_text("Eco: Olá, Guardião! Vamos cuidar de EcoVille?")
	_button("Explorar EcoVille", show_city)
	_button("Como jogar", show_help)
	_button("Conhecer a história", start_intro)
	_button("Configurações", show_settings)

func start_intro() -> void:
	if not intro_dialogue.start(INTRO_LINES): return
	show_intro()

func show_intro() -> void:
	phase = "intro"
	_clear()
	_text("BEM-VINDO A ECOVILLE", 25)
	_text("%d / %d" % [intro_dialogue.position + 1, intro_dialogue.lines.size()], 16)
	var line: Dictionary = intro_dialogue.current()
	var portrait = preload("res://scripts/ui/character_portrait.gd").new()
	portrait.name = "CharacterPortrait"
	portrait.speaker = line["speaker"]
	panel.add_child(portrait)
	_text(line["speaker"] + ":", 22)
	_text(line["text"], 20)
	if intro_dialogue.position < intro_dialogue.lines.size() - 1:
		_button("Próximo", intro_next)
	else:
		_button("Explorar EcoVille", show_city)
	if intro_dialogue.position > 0:
		_button("Anterior", intro_previous)
	_button("Pular história", show_city)
	_button("Voltar ao menu", show_menu)

func intro_next() -> void:
	if intro_dialogue.next():
		show_intro()

func intro_previous() -> void:
	if intro_dialogue.previous():
		show_intro()

func show_help() -> void:
	_clear()
	_text("COMO JOGAR", 26)
	_text("Use o mouse ou Tab e Enter. Na cidade: WASD move o mapa; roda ou Q/E ajusta o zoom; R centraliza. Também é possível arrastar com o botão direito.")
	_text("Carros azuis são elétricos; os vermelhos usam combustível. Separe resíduos com ajuda de um adulto; nunca toque em vidro quebrado ou material perigoso.")
	_button("Configurações", show_settings)
	_button("Voltar", show_menu if phase == "menu" else show_city)

func show_settings() -> void:
	if phase != "settings": settings_back = "menu" if phase == "menu" else "city"
	phase = "settings"
	_apply_panel_contrast()
	_clear()
	_text("CONFIGURAÇÕES", 26)
	_text("Ajuste o jogo do seu jeito.", 18)
	settings_volume_label = _text("Volume geral: %d%%" % preferences.volume, 18)
	settings_slider = HSlider.new()
	settings_slider.custom_minimum_size = Vector2(360, 36)
	settings_slider.min_value = 0
	settings_slider.max_value = 100
	settings_slider.step = 10
	settings_slider.set_value_no_signal(preferences.volume)
	settings_slider.tooltip_text = "Volume geral: use as setas do teclado ou o mouse"
	settings_slider.value_changed.connect(_settings_volume_changed)
	panel.add_child(settings_slider)
	_text("F2 lê as instruções em voz alta. Pressione de novo para parar." if not _portuguese_voices().is_empty() else "Para ouvir as instruções, instale uma voz em português no sistema.", 16)
	_button("Movimento reduzido: " + ("Sim" if preferences.reduce_motion else "Não"), _toggle_reduced_motion)
	_text("Reduz animações da cidade, dos tutoriais e da câmera.", 16)
	_button("Fundo escuro do painel: " + ("Sim" if preferences.panel_contrast else "Não"), _toggle_panel_contrast)
	_button("Dados educacionais", show_education_data)
	settings_notice_label = _text(preferences.notice, 16)
	_button("Voltar", _leave_settings)

func show_education_data() -> void:
	phase = "education"
	education_notice_panel.visible = false
	_clear()
	_text("DADOS EDUCACIONAIS", 24)
	_text("Coleta nesta sessão: " + ("ATIVA" if education.enabled else "DESLIGADA"), 18)
	var local_data: Dictionary = education.read_data()
	if not local_data.is_empty(): _text("Sessões registradas: %d" % local_data.sessions.size(), 16)
	_text("Só neste computador: tempo, tentativas, resultados, progresso, medalhas, avaliações e satisfação opcionais. Identificador aleatório, sem nome ou contato.", 16)
	_text("Ative apenas se a pessoa responsável tiver obtido as autorizações necessárias. A coleta desliga ao fechar o jogo.", 16)
	_text("A exclusão remove também as exportações nesta pasta.", 16)
	if not education_message.is_empty(): _text(education_message, 16)
	elif not education.last_error.is_empty(): _text(education.last_error, 16)
	if education.enabled:
		_button("Atividades opcionais", show_assessments)
		_button("Parar coleta", _stop_education)
	else:
		_button("Ativar nesta sessão", _confirm_education)
	_button("Exportar JSON", _export_education)
	_button("Excluir dados locais", _confirm_education_deletion)
	_button("Voltar", show_settings)

func _confirm_education() -> void:
	if not is_instance_valid(education_confirm):
		education_confirm = ConfirmationDialog.new()
		education_confirm.theme = ECO_THEME.build_theme(preferences.panel_contrast)
		education_confirm.title = "Autorizar coleta nesta sessão"
		_add_education_dialog_text(education_confirm, "Sou responsável e confirmei as autorizações necessárias. Autorizo registrar tempo, resultados, progresso atual, novas medalhas e, se escolhidas, avaliações e satisfação nesta sessão. Os dados ficam neste computador, sem nome ou contato.")
		education_confirm.ok_button_text = "Autorizar"
		education_confirm.get_cancel_button().text = "Cancelar"
		education_confirm.confirmed.connect(_enable_education)
		add_child(education_confirm)
	education_confirm.popup_centered(Vector2i(540, 230))

func _enable_education() -> void:
	if education.enable_session(GameState):
		education_message = "Coleta ativada para esta sessão."
		if not education.last_error.is_empty(): education_message += " " + education.last_error
	else:
		education_message = education.last_error
	show_education_data()

func _stop_education() -> void:
	education.disable_session()
	education_message = "Coleta desligada. Os registros anteriores continuam neste computador."
	show_education_data()

func _export_education() -> void:
	var exported: String = education.export_json()
	education_message = "JSON exportado em: " + ProjectSettings.globalize_path(exported) if not exported.is_empty() else education.last_error
	show_education_data()

func _confirm_education_deletion() -> void:
	if not is_instance_valid(education_delete_confirm):
		education_delete_confirm = ConfirmationDialog.new()
		education_delete_confirm.theme = ECO_THEME.build_theme(preferences.panel_contrast)
		education_delete_confirm.title = "Excluir dados educacionais?"
		_add_education_dialog_text(education_delete_confirm, "A coleta será desligada. Os registros e exportações nesta pasta serão excluídos. Cópias feitas em outros locais precisam ser excluídas separadamente. O progresso do jogo não será alterado.")
		education_delete_confirm.ok_button_text = "Excluir"
		education_delete_confirm.get_cancel_button().text = "Cancelar"
		education_delete_confirm.confirmed.connect(_delete_education)
		add_child(education_delete_confirm)
	education_delete_confirm.popup_centered(Vector2i(540, 230))

func _add_education_dialog_text(dialog: ConfirmationDialog, message: String) -> void:
	var content := VBoxContainer.new()
	content.custom_minimum_size = Vector2(500, 100)
	dialog.add_child(content)
	var label := Label.new()
	label.text = message
	label.custom_minimum_size.x = 500
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 18)
	content.add_child(label)

func _delete_education() -> void:
	education_message = "Dados educacionais locais excluídos." if education.clear_data() else education.last_error
	show_education_data()

func show_assessments() -> void:
	if not education.enabled:
		show_education_data()
		return
	phase = "assessments"
	_clear()
	_text("ATIVIDADES OPCIONAIS", 24)
	_text("Você pode responder ou sair. Não muda pontos, missões ou recompensas.", 17)
	_text("As perguntas são preliminares e ainda precisam de revisão pedagógica.", 16)
	if not assessment_message.is_empty(): _text(assessment_message, 16)
	var session: Dictionary = education.read_data().sessions.back()
	if session.progress.initial != null and session.progress.initial > 0:
		_text("Já havia missões concluídas: a avaliação inicial é apenas desta sessão.", 16)
	if education.can_assess("pre"):
		_button("Avaliação inicial", start_assessment.bind("pre"))
	elif session.assessment.pre != null:
		_text("✓ Avaliação inicial registrada", 16)
	else:
		_text("Avaliação inicial disponível antes de iniciar uma missão nesta sessão.", 16)
	if education.can_assess("post"):
		_button("Avaliação final", start_assessment.bind("post"))
	elif session.assessment.post != null:
		_text("✓ Avaliação final registrada", 16)
	else:
		_text("Avaliação final: conclua as três missões e pelo menos uma nesta sessão.", 16)
	if education.can_assess("satisfaction"):
		_button("Avaliar experiência", start_assessment.bind("satisfaction"))
	elif session.assessment.satisfaction != null:
		_text("✓ Avaliação de experiência registrada", 16)
	_button("Voltar", show_education_data)

func start_assessment(kind: String) -> void:
	if not education.can_assess(kind): return
	assessment_kind = kind
	assessment_index = 0
	assessment_answers = [null, null, null]
	assessment_rating = ""
	assessment_message = ""
	_show_assessment()

func _show_assessment() -> void:
	phase = "assessment"
	_clear()
	if assessment_kind == "satisfaction":
		_text("COMO FOI JOGAR?", 24)
		if assessment_index == 0:
			_text("Escolha uma opção. Você também pode sair sem responder.", 17)
			for item in ASSESSMENT_BANK.SATISFACTION:
				_button(item.label, _choose_assessment_rating.bind(item.value))
		else:
			_text("Enviar sua resposta sobre a experiência?", 17)
			_button("Enviar resposta", _submit_assessment)
			_button("Escolher novamente", _assessment_previous)
	else:
		_text("AVALIAÇÃO INICIAL" if assessment_kind == "pre" else "AVALIAÇÃO FINAL", 24)
		_text("Atividade opcional. Você pode sair sem salvar.", 16)
		if assessment_index < ASSESSMENT_BANK.QUESTIONS.size():
			var question: Dictionary = ASSESSMENT_BANK.QUESTIONS[assessment_index]
			_text("Pergunta %d de %d" % [assessment_index + 1, ASSESSMENT_BANK.QUESTIONS.size()], 16)
			_text(question.text, 19)
			for index in range(question.choices.size()):
				_button(question.choices[index], _choose_assessment_answer.bind(index))
		else:
			_text("Você respondeu às perguntas. Enviar somente o total de acertos?", 17)
			_button("Enviar respostas", _submit_assessment)
		if assessment_index > 0: _button("Anterior", _assessment_previous)
	_button("Sair sem salvar", _cancel_assessment)

func _choose_assessment_answer(choice: int) -> void:
	if assessment_kind not in ["pre", "post"] or assessment_index < 0 or assessment_index >= ASSESSMENT_BANK.QUESTIONS.size(): return
	if choice < 0 or choice >= ASSESSMENT_BANK.QUESTIONS[assessment_index].choices.size(): return
	assessment_answers[assessment_index] = choice
	assessment_index += 1
	_show_assessment()

func _choose_assessment_rating(value: String) -> void:
	if assessment_kind != "satisfaction" or value not in education.RATINGS: return
	assessment_rating = value
	assessment_index = 1
	_show_assessment()

func _assessment_previous() -> void:
	assessment_index = maxi(assessment_index - 1, 0)
	_show_assessment()

func _cancel_assessment() -> void:
	assessment_answers.clear()
	assessment_rating = ""
	assessment_message = "Nenhuma resposta foi enviada."
	show_assessments()

func _submit_assessment() -> void:
	var result: Variant = assessment_rating if assessment_kind == "satisfaction" else ASSESSMENT_BANK.score(assessment_answers)
	var success: bool = education.record_assessment(assessment_kind, result)
	assessment_answers.clear()
	assessment_rating = ""
	if success:
		assessment_message = "Resposta registrada nesta sessão."
		show_assessments()
	else:
		education_message = education.last_error if not education.last_error.is_empty() else "Não foi possível registrar a resposta."
		show_education_data()

func _settings_volume_changed(value: float) -> void:
	if preferences.set_volume(roundi(value)):
		settings_volume_label.text = "Volume geral: %d%%" % preferences.volume
	else:
		settings_slider.set_value_no_signal(preferences.volume)
	settings_notice_label.text = preferences.notice

func _toggle_reduced_motion() -> void:
	preferences.set_reduce_motion(not preferences.reduce_motion)
	show_settings()

func _toggle_panel_contrast() -> void:
	preferences.set_panel_contrast(not preferences.panel_contrast)
	show_settings()

func _apply_panel_contrast() -> void:
	if not is_instance_valid(panel): return
	var background := panel.get_parent() as PanelContainer
	var current_theme := ECO_THEME.build_theme(preferences.panel_contrast)
	background.remove_theme_stylebox_override("panel")
	background.theme = current_theme
	for dlg in [education_confirm, education_delete_confirm, demo_window, water_demo_window, energy_demo_window, recic_dialog]:
		if is_instance_valid(dlg):
			dlg.theme = current_theme

func _leave_settings() -> void:
	if settings_back == "menu": show_menu()
	else: show_city()

func show_city() -> void:
	_clear_map_challenge()
	_clear_water_scene()
	_clear_energy_scene()
	_clear_certificate_art()
	project_message = ""
	police_message = ""
	center_message = ""
	phase = "city"
	_refresh_city()
	_clear()
	_text("ECOVILLE", 26)

	var reward := GameState.REPEAT_RECYCLING_REWARD if GameState.recycling_complete else GameState.FIRST_RECYCLING_REWARD
	_button("Operação Cidade Limpa • +%d EcoPoints" % reward, start_tutorial)
	_button("Projetos para EcoVille", show_city_projects)
	_button("Diário do Guardião", show_journal)
	_button("Comandos", show_city_controls)
	_button("Informações da EcoVille", show_city_information)
	_button("EcoPoints e Limpeza", show_city_points)
	_button("Passar 1 dia", _advance_city)
	_button("Visitar delegacia ambiental", show_police_station)
	if GameState.recycling_complete and not GameState.recycling_center:
		var center_title := "Construir centro de coleta • 50 EcoPoints" if city_message == "" else city_message
		_button(center_title, build_center)
	elif GameState.recycling_center:
		_button("Visitar centro de coleta", show_recycling_center)
	_button("Ajuda", show_help)
	_button("Menu", show_menu)
	_wire_city_focus()

func show_city_controls() -> void:
	phase = "city_controls"
	_clear()
	_text("Comandos", 26)
	_text("Mover o mapa • WASD ou arraste com o botão direito", 18)
	_text("Aproximar e afastar • roda do mouse ou Q e E", 18)
	_text("Centralizar a câmera • R", 18)
	_text("Escolher um botão • Tab e Enter", 18)
	_button("Voltar à cidade", show_city)

func show_city_information() -> void:
	phase = "city_information"
	_clear()
	_text("Informações da EcoVille", 26)
	simulation_label = _text(_simulation_summary(), 18)
	_button("Voltar à cidade", show_city)

func show_city_points() -> void:
	phase = "city_points"
	_clear()
	_text("EcoPoints e Limpeza", 26)
	_text("EcoPoints: %d" % GameState.coins, 20)
	_text("Limpeza: %d pontos" % GameState.cleanliness(), 20)
	_button("Voltar à cidade", show_city)

func show_journal() -> void:
	_clear_map_challenge()
	_clear_water_scene()
	_clear_energy_scene()
	_clear_certificate_art()
	phase = "journal"
	_clear()
	_text("DIÁRIO DO GUARDIÃO", 25)
	_text("Veja suas aventuras em EcoVille!", 18)
	for mission in PROGRESSION.mission_status(GameState):
		var status: String = "concluída" if mission.done else ("em andamento" if mission.unlocked else "bloqueada")
		_text(("✓ " if mission.done else "○ ") + mission.title + " • " + status, 17)
	if PROGRESSION.completed(GameState):
		_text("Você concluiu as três aventuras!", 18)
		_button("Ver certificado", show_certificate)
	else:
		_text("Continue suas aventuras para conquistar o certificado.", 16)
	_button("Cidade Verde • visitar Flora", show_garden)
	_button("Mobilidade Sustentável", start_mobility)
	_button("Ver medalhas", show_medals)
	_button("Como está EcoVille?", show_city_indicators)
	_button("Voltar à cidade", show_city)

func show_city_indicators() -> void:
	phase = "indicators"
	_clear()
	_text("COMO ESTÁ ECOVILLE?", 25)
	_text("São pontos de faz de conta, de 0 a 100. Eles mudam quando você cuida da cidade.", 18)
	var indicators := PROGRESSION.city_indicators(GameState)
	for title in indicators:
		_text("%s • %d de 100" % [title, indicators[title]], 18)
	_button("Voltar ao diário", show_journal)

var travel_mode := ""
var travel_stop := 0

func start_mobility() -> void:
	travel_mode = ""
	travel_stop = 0
	show_mobility()

func show_mobility(message: String = "") -> void:
	phase = "mobility"
	_clear()
	_text("CAMINHOS DE ECOVILLE", 25)
	var trip: int = GameState.city_sim.trips
	if trip == 2:
		_text("Chegamos ao jardim! A ciclovia fica na cidade. Você ganhou 15 EcoPoints.", 18)
	else:
		var destination := "a praça" if trip == 0 else "o jardim de Flora"
		_text("Viagem %d de 2 • Vamos até %s!" % [trip + 1, destination], 20)
		if travel_mode == "":
			_text("Eco: Escolha como viajar. Vou acompanhar você pelo mapa.", 17)
			_button("Ir a pé", _choose_transport.bind("walk"))
			_button("Ir de bicicleta", _choose_transport.bind("bike"))
		else:
			var path := ["Calçada", "Faixa de pedestres"] if travel_mode == "walk" else ["Ciclovia", "Travessia sinalizada"]
			var preview := preload("res://scripts/ui/travel_map.gd").new()
			preview.progress = travel_stop
			preview.bike = travel_mode == "bike"
			panel.add_child(preview)
			_text("Eco: Siga o caminho protegido até " + destination + ".", 17)
			_button("Seguir pela avenida", _traffic_hint)
			_button("Avançar • " + path[travel_stop], _travel_forward)
			_button("Trocar transporte", start_mobility)
	if message != "": _text(message, 17)
	_button("Voltar ao diário", show_journal)

func _choose_transport(mode: String) -> void:
	travel_mode = mode
	show_mobility()

func _traffic_hint() -> void:
	show_mobility("Há carros aqui! Procure o trecho sinalizado para seguir com Eco.")

func _travel_forward() -> void:
	if travel_stop == 0:
		travel_stop = 1
		show_mobility("Chegamos à travessia. Espere o sinal para continuar.")
		return
	if not GameState.finish_trip(GameState.city_sim.trips):
		show_mobility("Não foi possível salvar a chegada. Tente novamente.")
		return
	travel_stop = 0
	travel_mode = ""
	_refresh_city()
	show_mobility("Uma viagem sem motor! EcoVille ganhou uma ciclovia.")

var garden_tool := 0

func show_garden(message: String = "") -> void:
	phase = "garden"
	_clear()
	_text("CIDADE VERDE • JARDIM DA PRAÇA", 24)
	var preview := preload("res://scripts/ui/garden_preview.gd").new()
	preview.stages = GameState.garden.duplicate()
	preview.reduced_motion = preferences.reduce_motion
	preview.plot_chosen.connect(_tend_garden)
	panel.add_child(preview)
	_text("Flora: Vamos dar abrigo e alimento aos bichinhos! Escolha a muda e toque em um canteiro vazio. Depois use o regador.", 17)
	if GameState.garden.count(2) == 3:
		_text("O jardim floresceu! Você ganhou 15 EcoPoints.", 18)
	else:
		_button(("✓ " if garden_tool == 0 else "") + "Muda", _select_garden_tool.bind(0))
		_button(("✓ " if garden_tool == 1 else "") + "Regador", _select_garden_tool.bind(1))
	for i in range(3):
		var plant: String = ["Ipê", "Pitangueira", "Quaresmeira"][i]
		var stage: String = ["terra livre", "muda plantada", "árvore cuidada"][GameState.garden[i]]
		_button(plant + " • " + stage, _tend_garden.bind(i))
	if message != "": _text(message, 17)
	_button("Voltar ao diário", show_journal)

func _select_garden_tool(tool: int) -> void:
	garden_tool = tool
	show_garden()

func _tend_garden(index: int) -> void:
	var stage: int = GameState.garden[index]
	if stage == 2:
		show_garden("Flora: Esta árvore já recebeu cuidado.")
	elif stage != garden_tool:
		show_garden("Flora: Primeiro plante uma muda." if stage == 0 else "Flora: Agora a muda precisa de água.")
	elif GameState.tend_plot(index, garden_tool):
		_refresh_city()
		show_garden("Flora: Muda plantada!" if stage == 0 else "Flora: A árvore cresceu!")
	else:
		show_garden("Não foi possível salvar. Tente cuidar deste canteiro de novo.")

func show_medals() -> void:
	phase = "medals"
	_clear()
	_text("MINHAS MEDALHAS", 25)
	_text("Cada conquista celebra uma ação em EcoVille.", 16)
	for medal in PROGRESSION.medals(GameState):
		_text(("★ " if medal.done else "○ ") + medal.title + (" • conquistada" if medal.done else " • ainda não conquistada"), 17)
	_button("Voltar ao diário", show_journal)

func show_certificate() -> void:
	if not PROGRESSION.completed(GameState): return
	_clear_map_challenge()
	_clear_water_scene()
	_clear_energy_scene()
	_clear_certificate_art()
	phase = "certificate"
	certificate_layer = CanvasLayer.new()
	certificate_layer.add_child(preload("res://scripts/ui/certificate_chime.gd").new())
	certificate_layer.layer = 1
	add_child(certificate_layer)
	certificate_art = preload("res://scripts/ui/certificate_art.gd").new()
	certificate_layer.add_child(certificate_art)
	_clear()
	_text("CERTIFICADO SIMBÓLICO", 25)
	_text("★ Guardião do Planeta ★", 24)
	_text("Você cuidou dos resíduos, da água e da energia de EcoVille!", 19)
	_text("Suas escolhas ajudaram a transformar a cidade. Esta conquista é uma lembrança da aventura.", 17)
	_button("Continuar explorando", show_city)
	_button("Ver diário", show_journal)

func _clear_certificate_art() -> void:
	if is_instance_valid(certificate_layer): certificate_layer.queue_free()
	certificate_layer = null
	certificate_art = null

func _wire_city_focus() -> void:
	var buttons: Array[Button] = []
	for control in panel.get_children():
		if control is Button: buttons.append(control)
	if buttons.is_empty(): return
	var chain: Array[Button] = [buttons.back(), plaza_marker, home_marker, energy_marker, buttons.front()]
	for index in range(chain.size() - 1):
		chain[index].focus_next = chain[index].get_path_to(chain[index + 1])
		chain[index + 1].focus_previous = chain[index + 1].get_path_to(chain[index])

func show_police_station() -> void:
	phase = "police"
	_clear()
	var level: int = GameState.city_sim.police_level
	var effects := ["-3 por dia", "-2 por dia", "-1 por dia", "+1 por dia"]
	_text("DELEGACIA AMBIENTAL", 24)
	_text("Equipe: %d %s • Nível %d/3" % [level + 1, "policial" if level == 0 else "policiais", level], 18)
	_text("Floresta: %d/100 pontos • Variação: %s" % [roundi(GameState.city_sim.forest_cover), effects[level]], 18)
	_text("Mais patrulhas reduzem o desmatamento. No nível 3, a floresta se recupera aos poucos.", 17)
	_text("Os números são fictícios. Preservar envolve também comunidades, educação e fiscalização.", 16)
	_text("Saldo: %d EcoPoints • Ganhe mais na coleta." % GameState.coins, 16)
	if police_message != "": _text(police_message, 16)
	if level < GameState.POLICE_COSTS.size():
		_button("Evoluir para nível %d • %d EcoPoints" % [level + 1, GameState.POLICE_COSTS[level]], upgrade_police_station)
	else:
		_text("✓ Equipe completa", 17)
	_button("Voltar à cidade", show_city)

func show_home() -> void:
	phase = "home"
	_clear()
	_text("CASA DE ECOVILLE", 24)
	_text("Gota: cuidar da água começa com pequenas escolhas!", 18)
	_text("Feche a torneira enquanto escova os dentes. Se encontrar um vazamento, avise uma pessoa adulta.", 17)
	_text("Desperdício na cidade: %d pontos fictícios." % roundi(GameState.city_sim.water_waste), 17)
	_text("Conheça os projetos de EcoVille para cuidar do rio e aproveitar a água da chuva.", 16)
	if GameState.recycling_complete:
		_button("Ajudar Gota", start_water_mission)
	else:
		_text("Conclua a coleta para ajudar Gota na casa.", 16)
	_button("Ver projetos de EcoVille", show_city_projects)
	_button("Voltar à cidade", show_city)

func _clear_water_scene() -> void:
	if is_instance_valid(water_layer):
		water_layer.queue_free()
	water_layer = null
	water_scene = null

func start_water_mission() -> void:
	if not GameState.recycling_complete: return
	if GameState.water_actions.size() < 4: education.mission_started("water")
	_clear_water_scene()
	phase = "water"
	water_practice_mode = false
	water_practice_actions.clear()
	water_tutorial.reset_progress(GameState.water_actions)
	water_feedback = "Gota: toque nos objetos da casa para ajudar a economizar água!"
	water_layer = CanvasLayer.new()
	water_layer.layer = 1
	add_child(water_layer)
	water_scene = preload("res://scripts/missions/water_scene.gd").new()
	water_layer.add_child(water_scene)
	water_scene.action_requested.connect(_water_action)
	_show_water_mission()

func _show_water_mission() -> void:
	var actions: Array = water_practice_actions if water_practice_mode else GameState.water_actions
	_clear()
	_text("CADA GOTA CONTA", 24)
	_text("Treino: não altera o progresso." if water_practice_mode else "Gota: vamos cuidar da água em casa!", 18)
	_text("Ações: %d de 4" % actions.size(), 18)
	_text(water_feedback, 17)
	_text(water_tutorial.instruction(), 16)
	if actions.size() == 4 and water_practice_mode:
		_text("Treino concluído! Volte à missão quando quiser.", 16)
	elif actions.size() == 4:
		_text("Casa cuidada! Você recebeu 20 EcoPoints e melhorou o indicador fictício de água.", 17)
		_text("Água da chuva sem tratamento adequado não deve ser bebida nem usada para cozinhar. Peça ajuda a uma pessoa adulta.", 16)
		if "rain_capture" in GameState.city_sim.projects:
			_text("✓ Cisterna instalada em EcoVille.", 16)
		else:
			_button("Instalar cisterna • 20 EcoPoints", _install_water_cistern)
	else:
		_text("Use Tab e Enter ou clique nos objetos para agir.", 16)
	if water_practice_mode:
		_button("Voltar à missão", _leave_water_practice)
	else:
		_button("Ver demonstração", show_water_demo)
		_button("Repetir tutorial", repeat_water_tutorial)
		_button("Voltar à cidade", show_city)
	water_scene.set_progress(actions)
	water_scene.set_guidance(0 if water_tutorial.step == "guided" else -1)
	var chain: Array[Button] = []
	for child in panel.get_children():
		if child is Button: chain.append(child)
	for button in water_scene.action_buttons:
		if not button.disabled: chain.append(button)
	for index in range(chain.size()):
		var current := chain[index]
		var next := chain[(index + 1) % chain.size()]
		current.focus_next = current.get_path_to(next)
		next.focus_previous = next.get_path_to(current)

func _water_action(id: int) -> void:
	var messages := ["Torneira fechada! Abra só quando precisar.", "Banho encerrado! Evitar banhos demorados ajuda a economizar.", "A vassoura limpa a calçada sem gastar água da mangueira.", "Boa escolha! Na simulação, uma pessoa adulta consertou o vazamento."]
	var actions: Array = water_practice_actions if water_practice_mode else GameState.water_actions
	if id < 0 or id >= messages.size() or id in actions: return
	var success := false
	var before := _education_snapshot() if not water_practice_mode else {}
	if water_practice_mode:
		water_practice_actions.append(id)
		success = true
	else:
		success = GameState.complete_water_action(id)
	if success:
		if not water_practice_mode:
			education.record_attempt("water", true, id)
			if actions.size() == 4: education.mission_completed("water")
			_education_progress(before)
		water_tutorial.action("action")
		if actions.size() == 4: water_tutorial.action("done")
		water_feedback = "Gota: " + messages[id]
	else:
		water_feedback = "Não foi possível salvar. Tente novamente."
	_show_water_mission()

func repeat_water_tutorial() -> void:
	education.tutorial_opened("water")
	water_practice_mode = true
	water_practice_actions.clear()
	water_tutorial.reset_progress(water_practice_actions)
	water_feedback = "Gota: vamos praticar sem gastar nem ganhar pontos!"
	_show_water_mission()

func show_water_demo() -> void:
	if phase != "water": return
	education.tutorial_opened("water")
	if not is_instance_valid(water_demo_window):
		water_demo_window = AcceptDialog.new()
		water_demo_window.theme = ECO_THEME.build_theme(preferences.panel_contrast)
		water_demo_window.title = "Gota mostra como economizar"
		water_demo_window.ok_button_text = "Entendi"
		water_demo_window.visibility_changed.connect(_water_demo_visibility_changed)
		add_child(water_demo_window)
		var example := VBoxContainer.new()
		example.custom_minimum_size = Vector2(480, 175)
		water_demo_window.add_child(example)
		var instruction := Label.new()
		instruction.text = "Gota: feche a torneira quando não precisar da água."
		instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		instruction.custom_minimum_size.x = 460
		example.add_child(instruction)
		water_demo_tap = Label.new()
		water_demo_tap.add_theme_font_size_override("font_size", 22)
		example.add_child(water_demo_tap)
		water_demo_drop = Label.new()
		water_demo_drop.text = "●  ●  ●"
		water_demo_drop.add_theme_color_override("font_color", Color("3da7df"))
		water_demo_drop.add_theme_font_size_override("font_size", 25)
		example.add_child(water_demo_drop)
	_stop_water_demo()
	water_demo_tap.text = "Torneira aberta"
	water_demo_drop.modulate.a = 1.0
	water_demo_window.popup_centered(Vector2i(520, 250))
	if preferences.reduce_motion:
		water_demo_tap.text = "Torneira fechada ✓"
		water_demo_drop.modulate.a = 0.0
		return
	water_demo_tween = create_tween().set_loops()
	water_demo_tween.tween_interval(0.8)
	water_demo_tween.tween_callback(func(): water_demo_tap.text = "Torneira fechada ✓")
	water_demo_tween.tween_property(water_demo_drop, "modulate:a", 0.0, 0.8)
	water_demo_tween.tween_interval(1.0)
	water_demo_tween.tween_callback(func():
		water_demo_tap.text = "Torneira aberta"
		water_demo_drop.modulate.a = 1.0)

func _stop_water_demo() -> void:
	if water_demo_tween and water_demo_tween.is_running(): water_demo_tween.kill()

func _water_demo_visibility_changed() -> void:
	if not water_demo_window.visible: _stop_water_demo()

func _leave_water_practice() -> void:
	water_practice_mode = false
	water_tutorial.reset_progress(GameState.water_actions)
	water_feedback = "Gota: seu progresso continua guardado."
	_show_water_mission()

func _install_water_cistern() -> void:
	if water_practice_mode or GameState.water_actions.size() < 4: return
	if GameState.activate_city_project("rain_capture"):
		water_feedback = "Gota: cisterna instalada! Veja a mudança na cidade."
		_refresh_city()
	elif GameState.economy_error == "salvamento":
		water_feedback = "Não foi possível salvar. Tente novamente."
	elif GameState.economy_error == "pontos":
		water_feedback = "Faltam EcoPoints. A coleta rende mais pontos."
	else:
		water_feedback = "A cisterna já está instalada."
	_show_water_mission()

func upgrade_police_station() -> void:
	if GameState.upgrade_police():
		police_message = "Equipe ampliada! Observe a floresta ao passar dos dias."
		_refresh_city()
	elif GameState.police_upgrade_error == "salvamento":
		police_message = "Não foi possível salvar. Tente novamente."
	else:
		police_message = "Faltam EcoPoints. Complete a coleta para conseguir mais."
	show_police_station()

func show_city_projects() -> void:
	phase = "projects"
	_clear()
	_text("PROJETOS PARA ECOVILLE", 24)
	_text("Saldo: %d EcoPoints. Os efeitos aparecem ao passar dos dias." % GameState.coins, 17)
	if project_message != "": _text(project_message, 16)
	if GameState.water_actions.size() == 4:
		_button("Ajudar Volt", start_energy_mission)
	_text("Fábrica: veículos elétricos reduzem a poluição no trânsito. A energia usada para carregá-los também importa.", 16)
	_project_button("electric_factory", "Construir empresa de carros elétricos")
	_project_button("tv_campaign", "Campanha de conscientização na TV")
	_project_button("solar_grid", "Ampliar a rede de energia solar")
	_project_button("water_recovery", "Recuperar o rio")
	_project_button("rain_capture", "Instalar captação de água da chuva")
	_text("Água de chuva sem tratamento adequado não é própria para beber.", 16)
	_text("Ganhe EcoPoints na coleta. Cada dia dura 12 segundos na cidade ou pode ser avançado no botão.", 16)
	_button("Voltar à cidade", show_city)

func _clear_energy_scene() -> void:
	if is_instance_valid(energy_layer): energy_layer.queue_free()
	energy_layer = null
	energy_scene = null

func start_energy_mission() -> void:
	if GameState.water_actions.size() != 4: return
	if GameState.energy_actions.size() < 4: education.mission_started("energy")
	_clear_energy_scene()
	phase = "energy"
	energy_practice_mode = false
	energy_practice_actions.clear()
	energy_tutorial.reset_progress(GameState.energy_actions)
	energy_feedback = "Volt: EcoVille usa energia de combustíveis. Vamos economizar e explorar energia solar!" if GameState.energy_actions.size() < 4 else "Volt: você ajudou EcoVille a cuidar da energia!"
	energy_layer = CanvasLayer.new()
	energy_layer.layer = 1
	add_child(energy_layer)
	energy_scene = preload("res://scripts/missions/energy_scene.gd").new()
	energy_layer.add_child(energy_scene)
	energy_scene.action_requested.connect(_energy_action)
	energy_scene.shadow_chosen.connect(_energy_shadow)
	_show_energy_mission()

func _show_energy_mission() -> void:
	var actions: Array = energy_practice_actions if energy_practice_mode else GameState.energy_actions
	_clear()
	_text("ENERGIA DO FUTURO", 24)
	_text("Treino: não altera o progresso." if energy_practice_mode else "Volt: vamos cuidar da energia!", 18)
	_text("Ações: %d de 4" % actions.size(), 18)
	_text(energy_feedback, 17)
	_text(energy_tutorial.instruction(), 16)
	_text("Na vida real, não mexa em fios, tomadas ou instalações. Peça ajuda a uma pessoa adulta.", 16)
	if actions.size() == 4 and energy_practice_mode:
		_text("Treino concluído! Volte à missão quando quiser.", 16)
	elif actions.size() == 4:
		_text("Missão concluída! Você recebeu 20 EcoPoints uma vez.", 17)
		_text("Economizar reduz o consumo; energia solar é uma fonte renovável.", 16)
		if PROGRESSION.completed(GameState):
			_button("Ver certificado", show_certificate)
		if "solar_grid" in GameState.city_sim.projects:
			_text("✓ Energia solar instalada em EcoVille.", 16)
		else:
			_button("Ampliar energia solar • 20 EcoPoints", _install_energy_solar)
	else:
		_text("Use Tab e Enter ou clique nos objetos. Este painel é uma simulação.", 16)
	if energy_practice_mode:
		_button("Voltar à missão", _leave_energy_practice)
	else:
		_button("Ver demonstração", show_energy_demo)
		_button("Repetir tutorial", repeat_energy_tutorial)
		_button("Voltar à cidade", show_city)
	energy_scene.set_progress(actions)
	energy_scene.set_guidance(0 if energy_tutorial.step == "guided" else -1)
	var chain: Array[Button] = []
	for child in panel.get_children():
		if child is Button: chain.append(child)
	for item in energy_scene.action_buttons:
		if not item.disabled: chain.append(item)
	if not energy_scene.shadow_button.disabled: chain.append(energy_scene.shadow_button)
	for index in range(chain.size()):
		var current := chain[index]
		var next := chain[(index + 1) % chain.size()]
		current.focus_next = current.get_path_to(next)
		next.focus_previous = next.get_path_to(current)

func _energy_action(id: int) -> void:
	var messages := ["Luz apagada no quarto vazio!", "TV desligada quando ninguém estava usando.", "Cortina aberta: a luz natural ajuda durante o dia.", "Boa escolha! No jogo, o telhado ensolarado recebe o painel."]
	var actions: Array = energy_practice_actions if energy_practice_mode else GameState.energy_actions
	if id < 0 or id >= messages.size() or id in actions: return
	var success := false
	var before := _education_snapshot() if not energy_practice_mode else {}
	if energy_practice_mode:
		energy_practice_actions.append(id)
		success = true
	else:
		success = GameState.complete_energy_action(id)
	if success:
		if not energy_practice_mode:
			education.record_attempt("energy", true, id)
			if actions.size() == 4: education.mission_completed("energy")
			_education_progress(before)
		energy_tutorial.action("action")
		if actions.size() == 4: energy_tutorial.action("done")
		energy_feedback = "Volt: " + messages[id]
	else:
		energy_feedback = "Não foi possível salvar. Tente novamente."
	_show_energy_mission()

func _energy_shadow() -> void:
	var actions: Array = energy_practice_actions if energy_practice_mode else GameState.energy_actions
	if 3 in actions: return
	if not energy_practice_mode: education.record_attempt("energy", false, 3)
	energy_feedback = "Volt: a sombra reduz a luz que chega ao painel. Experimente o telhado ao sol!"
	_show_energy_mission()

func _install_energy_solar() -> void:
	if energy_practice_mode or GameState.energy_actions.size() < 4: return
	if GameState.activate_city_project("solar_grid"):
		energy_feedback = "Volt: energia solar ampliada! Veja a mudança na cidade."
		_refresh_city()
	elif GameState.economy_error == "salvamento":
		energy_feedback = "Não foi possível salvar. Tente novamente."
	elif GameState.economy_error == "pontos":
		energy_feedback = "Faltam EcoPoints. A coleta rende mais pontos."
	else:
		energy_feedback = "A energia solar já está instalada."
	_show_energy_mission()

func repeat_energy_tutorial() -> void:
	education.tutorial_opened("energy")
	energy_practice_mode = true
	energy_practice_actions.clear()
	energy_tutorial.reset_progress(energy_practice_actions)
	energy_feedback = "Volt: vamos praticar sem gastar nem ganhar pontos!"
	_show_energy_mission()

func _leave_energy_practice() -> void:
	energy_practice_mode = false
	energy_tutorial.reset_progress(GameState.energy_actions)
	energy_feedback = "Volt: seu progresso continua guardado."
	_show_energy_mission()

func show_energy_demo() -> void:
	if phase != "energy": return
	education.tutorial_opened("energy")
	if not is_instance_valid(energy_demo_window):
		energy_demo_window = AcceptDialog.new()
		energy_demo_window.theme = ECO_THEME.build_theme(preferences.panel_contrast)
		energy_demo_window.title = "Volt mostra como economizar"
		energy_demo_window.ok_button_text = "Entendi"
		energy_demo_window.visibility_changed.connect(_energy_demo_visibility_changed)
		add_child(energy_demo_window)
		var example := VBoxContainer.new()
		example.custom_minimum_size = Vector2(480, 175)
		energy_demo_window.add_child(example)
		var instruction := Label.new()
		instruction.text = "Volt: apague a luz quando não houver ninguém no quarto."
		instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		instruction.custom_minimum_size.x = 460
		example.add_child(instruction)
		energy_demo_light = Label.new()
		energy_demo_light.add_theme_font_size_override("font_size", 24)
		example.add_child(energy_demo_light)
	_stop_energy_demo()
	energy_demo_light.text = "☼  Luz acesa"
	energy_demo_light.modulate = Color.WHITE
	energy_demo_window.popup_centered(Vector2i(520, 250))
	if preferences.reduce_motion:
		energy_demo_light.text = "○  Luz apagada ✓"
		energy_demo_light.modulate = Color(0.6, 0.6, 0.6)
		return
	energy_demo_tween = create_tween().set_loops()
	energy_demo_tween.tween_interval(0.8)
	energy_demo_tween.tween_callback(func(): energy_demo_light.text = "○  Luz apagada ✓")
	energy_demo_tween.tween_property(energy_demo_light, "modulate", Color(0.6, 0.6, 0.6), 0.8)
	energy_demo_tween.tween_interval(1.0)
	energy_demo_tween.tween_callback(func():
		energy_demo_light.text = "☼  Luz acesa"
		energy_demo_light.modulate = Color.WHITE)

func _stop_energy_demo() -> void:
	if energy_demo_tween and energy_demo_tween.is_running(): energy_demo_tween.kill()

func _energy_demo_visibility_changed() -> void:
	if not energy_demo_window.visible: _stop_energy_demo()

func _project_button(id: String, title: String) -> void:
	if id in GameState.city_sim.projects:
		_text("✓ " + title, 16)
	else:
		_button(title + " • %d EcoPoints" % GameState.PROJECT_COSTS[id], activate_project.bind(id))

func activate_project(id: String) -> void:
	if GameState.activate_city_project(id):
		project_message = "Projeto ativado! A mudança acontecerá aos poucos."
		_refresh_city()
	elif GameState.economy_error == "salvamento":
		project_message = "Não foi possível salvar. Tente novamente."
	else:
		project_message = "Faltam EcoPoints. Complete a coleta para ganhar mais."
	show_city_projects()

func show_recycling_center() -> void:
	if not GameState.recycling_center:
		return
	phase = "center"
	_clear()
	_text("CENTRO DE COLETA ♻", 25)
	_text("Recic: materiais separados podem virar melhorias após processamento!", 18)
	_text("O orgânico precisa passar por compostagem para virar adubo.", 16)
	var materials := GameState.recovered_materials
	_text("Materiais • Papel: %d  Plástico: %d  Vidro: %d\nMetal: %d  Orgânico: %d" % [materials.get("Papel", 0), materials.get("Plástico", 0), materials.get("Vidro", 0), materials.get("Metal", 0), materials.get("Orgânico", 0)], 17)
	if center_message != "": _text(center_message, 17)
	if "jardineira" not in GameState.city_upgrades:
		_button("Criar jardineira • 1 plástico + 1 orgânico", create_city_upgrade.bind("jardineira"))
	else:
		_text("✓ Jardineira instalada", 17)
	if "lixeira_praca" not in GameState.city_upgrades:
		_button("Criar lixeira • 1 plástico + 1 metal", create_city_upgrade.bind("lixeira_praca"))
	else:
		_text("✓ Lixeira da praça instalada", 17)
	_text("Repita a coleta para ganhar EcoPoints e materiais.", 16)
	_button("Voltar à cidade", show_city)

func create_city_upgrade(id: String) -> void:
	if GameState.build_city_upgrade(id):
		center_message = "Melhoria criada! Veja a mudança na cidade."
	elif GameState.city_upgrade_error == "salvamento":
		center_message = "Não foi possível salvar. Tente novamente."
	elif GameState.city_upgrade_error == "indisponivel":
		center_message = "Esta melhoria não está disponível agora."
	else:
		center_message = "Ainda faltam materiais para esta melhoria."
	show_recycling_center()

func build_center() -> void:
	var before := _education_snapshot()
	if GameState.install_recycling_center():
		_education_progress(before)
		city_message = ""
	elif GameState.coins < 50:
		city_message = "Faltam EcoPoints • Complete a coleta"
	else:
		city_message = "Falha ao salvar • Tente novamente"
	show_city()

func start_tutorial() -> void:
	# O primeiro contato acontece diretamente no mapa, com orientações curtas.
	start_challenge()

func _clear_map_challenge() -> void:
	if is_instance_valid(map_challenge):
		map_challenge.restore_camera()
		map_challenge.queue_free()
		map_challenge = null
		camera.position = return_city_position
		camera.size = return_city_size

func inventory_capacity() -> int:
	return 6 if GameState.bag_unlocked else 3

func _education_snapshot() -> Dictionary:
	return PROGRESSION.snapshot(GameState) if education.enabled else {}

func _education_progress(before: Dictionary) -> void:
	if not before.is_empty(): education.observe_progress(before, PROGRESSION.snapshot(GameState))

func _sync_mission_state() -> void:
	GameState.recycling_inventory = inventory.duplicate()
	GameState.recycling_sorted = sorted_items.duplicate()
	GameState.bag_scraps = bag_scraps.duplicate()

func _save_mission() -> bool:
	_sync_mission_state()
	return GameState.save_progress()

func start_challenge() -> void:
	education.mission_started("recycling")
	city_message = ""
	_clear_map_challenge()
	return_city_position = camera.position
	return_city_size = camera.size
	camera.position = Vector3(14, 17, 14)
	camera.size = 19.0
	phase = "challenge"
	item_index = -1
	inventory = GameState.recycling_inventory.duplicate()
	sorted_items = GameState.recycling_sorted.duplicate()
	bag_scraps = GameState.bag_scraps.duplicate()
	tutorial.reset(not inventory.is_empty())
	selected = false
	feedback = ""
	for child in city_objects.get_children():
		if str(child.name).begins_with("street_waste_"):
			child.visible = false
	map_challenge = load("res://scripts/missions/recycling_map.gd").new()
	add_child(map_challenge)
	map_challenge.setup(camera, ITEMS, GameState.city_sim.day, preferences.reduce_motion)
	map_challenge.waste_clicked.connect(select_waste)
	map_challenge.station_clicked.connect(open_station)
	map_challenge.bin_clicked.connect(choose_bin)
	map_challenge.waste_dropped.connect(drop_inventory_item)
	map_challenge.quest_clicked.connect(start_bag_quest)
	map_challenge.scrap_clicked.connect(collect_bag_scrap)
	map_challenge.guide_clicked.connect(talk_to_recic)
	for index in inventory + sorted_items:
		map_challenge.mark_sorted(index)
	map_challenge.set_quest(bag_scraps, GameState.bag_unlocked)
	show_challenge()
	map_challenge.focus_waste()

func select_waste(index: int) -> void:
	if phase != "challenge" or map_challenge.mode != "waste" or index < 0 or index >= ITEMS.size() or index in sorted_items or index in inventory:
		return
	if inventory.size() >= inventory_capacity():
		feedback = "Inventário cheio! Procure a lixeira no mapa para separar os itens."
		show_challenge()
		return
	inventory.append(index)
	if not _save_mission():
		inventory.erase(index)
		_sync_mission_state()
		feedback = "Não foi possível salvar. Tente novamente."
		show_challenge()
		return
	tutorial.action("collect")
	map_challenge.mark_sorted(index)
	if inventory.size() >= inventory_capacity():
		_focus_if_attached.call_deferred(map_challenge.station_button)
	else:
		for target in map_challenge.waste_buttons:
			if target.visible:
				_focus_if_attached.call_deferred(target)
				break
	feedback = "No inventário: " + ITEMS[index][0] + ". Procure mais lixo ou a lixeira."
	show_challenge()

func open_station() -> void:
	if phase != "challenge" or map_challenge.mode != "waste":
		return
	if inventory.is_empty():
		feedback = "Seu inventário está vazio. Recolha um resíduo primeiro!"
		show_challenge()
		return
	selected = false
	item_index = -1
	feedback = "Arraste um item ao coletor ou escolha com clique."
	tutorial.action("station")
	map_challenge.focus_bins()
	show_challenge()
	_focus_inventory()

func _focus_inventory() -> void:
	for child in panel.get_children():
		if child is Button and child.text.begins_with("Escolher:"):
			_focus_if_attached.call_deferred(child)
			return

func select_inventory(index: int) -> void:
	if map_challenge.mode != "bins" or index not in inventory:
		return
	item_index = index
	selected = true
	tutorial.action("select")
	feedback = "Onde jogamos " + ITEMS[index][0] + "? Clique no coletor."
	show_challenge()
	_focus_selected_inventory()

func _focus_selected_inventory() -> void:
	for child in panel.get_children():
		if child is Button and child.text.begins_with("✓ "):
			_focus_if_attached.call_deferred(child)
			return

func close_station() -> void:
	tutorial.action("close")
	selected = false
	item_index = -1
	feedback = "Procure resíduos ou a missão da sacola."
	map_challenge.focus_waste()
	show_challenge()

func start_bag_quest() -> void:
	if GameState.bag_unlocked or map_challenge.mode != "waste":
		return
	if bag_scraps.size() < 3:
		feedback = "Recic: encontre 3 retalhos limpos no mapa para trocar pela sacola. Você tem %d/3." % bag_scraps.size()
	else:
		var before := _education_snapshot()
		var previous_scraps := bag_scraps.duplicate()
		bag_scraps.clear()
		GameState.bag_unlocked = true
		if not _save_mission():
			bag_scraps = previous_scraps
			GameState.bag_unlocked = false
			_sync_mission_state()
			feedback = "Não foi possível salvar. Tente novamente."
			show_challenge()
			return
		_education_progress(before)
		feedback = "Troca concluída! A sacola reutilizável guarda até 6 resíduos."
		map_challenge.set_quest(bag_scraps, true)
		_focus_if_attached.call_deferred(map_challenge.station_button)
	show_challenge()

func collect_bag_scrap(index: int) -> void:
	if GameState.bag_unlocked or map_challenge.mode != "waste" or index < 0 or index >= 3 or index in bag_scraps:
		return
	bag_scraps.append(index)
	if not _save_mission():
		bag_scraps.erase(index)
		_sync_mission_state()
		feedback = "Não foi possível salvar. Tente novamente."
		show_challenge()
		return
	if bag_scraps.size() == 3:
		feedback = "Você encontrou os 3 retalhos! Volte à MISSÃO ♻ para trocar pela sacola."
	else:
		feedback = "Retalho limpo encontrado: %d de 3!" % bag_scraps.size()
	map_challenge.set_quest(bag_scraps, false)
	if bag_scraps.size() == 3:
		_focus_if_attached.call_deferred(map_challenge.quest_button)
	else:
		for target in map_challenge.scrap_buttons:
			if target.visible:
				_focus_if_attached.call_deferred(target)
				break
	show_challenge()

func show_challenge() -> void:
	if is_instance_valid(tutorial_target): tutorial_target.modulate = Color.WHITE
	tutorial_target = null
	_clear()
	_text("OPERAÇÃO CIDADE LIMPA", 24)
	_text("Separados: %d de 6   •   Inventário: %d/%d" % [sorted_items.size(), inventory.size(), inventory_capacity()], 18)
	if not GameState.bag_unlocked and map_challenge.mode == "waste":
		_text("Retalhos limpos: %d/3 • Troque na missão ♻" % bag_scraps.size(), 16)
	if feedback != "": _text(feedback, 18)
	if inventory.is_empty():
		_text("Inventário vazio", 16)
	else:
		var names: Array[String] = []
		for index in inventory:
			names.append(ITEMS[index][0])
		_text("Guardados: " + ", ".join(names), 16)
	if map_challenge.mode == "bins":
		_text(tutorial.instruction(), 18)
		for index in inventory:
			_button(("✓ " if selected and item_index == index else "Escolher: ") + ITEMS[index][0], select_inventory.bind(index), index)
		_button("Voltar ao mapa", close_station)
	else:
		_text(tutorial.instruction(), 18)
		_text("Mapa: WASD mover • roda zoom • botão direito arrastar • R centralizar", 15)
		_button("Dica", show_hint)
		_button("Ver demonstração", show_recycling_demo)
	_button("Repetir tutorial", repeat_tutorial)
	_button("Voltar à cidade", show_city)
	_update_tutorial_target()
	map_challenge.wire_focus(panel)
	if map_challenge.mode == "bins" and selected:
		for child in panel.get_children():
			if child is Button and child.text.begins_with("✓ "):
				child.focus_next = child.get_path_to(map_challenge.bin_buttons[0])
				map_challenge.bin_buttons[0].focus_previous = map_challenge.bin_buttons[0].get_path_to(child)
				break

func show_recycling_demo() -> void:
	if phase == "challenge": education.tutorial_opened("recycling")
	if not is_instance_valid(demo_window):
		demo_window = AcceptDialog.new()
		demo_window.theme = ECO_THEME.build_theme(preferences.panel_contrast)
		demo_window.name = "RecyclingDemo"
		demo_window.title = "Recic mostra como separar"
		demo_window.ok_button_text = "Entendi"
		demo_window.close_requested.connect(_stop_demo_animation)
		demo_window.confirmed.connect(_stop_demo_animation)
		demo_window.visibility_changed.connect(_on_demo_visibility_changed)
		add_child(demo_window)
		var example := VBoxContainer.new()
		example.name = "Example"
		example.custom_minimum_size = Vector2(490, 190)
		demo_window.add_child(example)
		var instruction := Label.new()
		instruction.text = "Recic: a garrafa PET é de plástico.\nVeja a garrafa ir para o coletor de plástico."
		instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		instruction.custom_minimum_size.x = 460
		example.add_child(instruction)
		var stage := Control.new()
		stage.custom_minimum_size = Vector2(480, 100)
		example.add_child(stage)
		var bin := Label.new()
		bin.text = "▣\nPLÁSTICO"
		bin.position = Vector2(340, 25)
		bin.add_theme_font_size_override("font_size", 21)
		stage.add_child(bin)
		demo_item = Label.new()
		demo_item.text = "Garrafa PET  →"
		demo_item.position = Vector2(15, 40)
		demo_item.add_theme_font_size_override("font_size", 19)
		stage.add_child(demo_item)
	_stop_demo_animation()
	demo_item.position = Vector2(15, 40)
	demo_window.popup_centered(Vector2i(520, 260))
	if preferences.reduce_motion:
		demo_item.position.x = 200.0
		return
	demo_tween = create_tween().set_loops()
	demo_tween.tween_property(demo_item, "position:x", 200.0, 1.5).set_trans(Tween.TRANS_SINE)
	demo_tween.tween_interval(0.8)
	demo_tween.tween_callback(func(): demo_item.position.x = 15.0)
	demo_tween.tween_interval(0.3)

func _stop_demo_animation() -> void:
	if demo_tween and demo_tween.is_running(): demo_tween.kill()

func _on_demo_visibility_changed() -> void:
	if not demo_window.visible: _stop_demo_animation()

func repeat_tutorial() -> void:
	if phase == "challenge": education.tutorial_opened("recycling")
	tutorial.reset(not inventory.is_empty())
	if map_challenge.mode == "bins":
		tutorial.action("station")
		if selected: tutorial.action("select")
	feedback = "Vamos praticar novamente!"
	show_challenge()

func _update_tutorial_target() -> void:
	match tutorial.step:
		"collect":
			for button in map_challenge.waste_buttons:
				if button.visible:
					tutorial_target = button
					break
		"station":
			if map_challenge.mode == "waste": tutorial_target = map_challenge.station_button
		"select":
			for child in panel.get_children():
				if child is Button and child.text.begins_with("Escolher:"):
					tutorial_target = child
					break

func show_hint() -> void:
	if not GameState.bag_unlocked and bag_scraps.size() == 3:
		feedback = "Leve os 3 retalhos ao marcador MISSÃO ♻ para trocar pela sacola."
	elif inventory.size() >= inventory_capacity():
		feedback = "Inventário cheio! Clique em LIXEIRA no mapa para separar."
	else:
		feedback = "Clique nas estrelas para recolher resíduos. Recolha retalhos ♻ e troque por uma sacola maior."
	show_challenge()

func talk_to_recic() -> void:
	if phase != "challenge" or map_challenge.mode != "waste": return
	feedback = "Recic: Antes de descartar, pense se pode reduzir ou reutilizar!"
	show_challenge()
	if not is_instance_valid(recic_dialog):
		recic_dialog = AcceptDialog.new()
		recic_dialog.theme = ECO_THEME.build_theme(preferences.panel_contrast)
		recic_dialog.name = "RecicDialogue"
		recic_dialog.title = "Conversando com Recic"
		recic_dialog.dialog_text = "Olá! Antes de descartar, pense se pode reduzir ou reutilizar.\n\nDepois, recolha os resíduos e leve-os à lixeira para separar os materiais."
		recic_dialog.ok_button_text = "Entendi"
		recic_dialog.visibility_changed.connect(_on_recic_dialog_visibility_changed)
		add_child(recic_dialog)
	recic_dialog.popup_centered(Vector2i(540, 220))

func _on_recic_dialog_visibility_changed() -> void:
	if is_instance_valid(recic_dialog) and not recic_dialog.visible and phase == "challenge" and is_instance_valid(map_challenge) and map_challenge.mode == "waste":
		_focus_if_attached.call_deferred(map_challenge.guide_button)

func drop_inventory_item(index: int, category: String) -> void:
	if phase != "challenge" or map_challenge.mode != "bins" or index not in inventory: return
	select_inventory(index)
	choose_bin(category)

func choose_bin(category: String) -> void:
	if phase != "challenge" or not selected or item_index < 0 or item_index not in inventory or map_challenge.mode != "bins":
		return
	if category != ITEMS[item_index][1]:
		education.record_attempt("recycling", false, item_index)
		tutorial.action("wrong")
		feedback = "Quase! " + ITEMS[item_index][0] + " é " + ITEMS[item_index][1].to_lower() + ". Tente novamente."
		show_challenge()
		return
	var previous_inventory := inventory.duplicate()
	var previous_sorted := sorted_items.duplicate()
	var previous_materials: Dictionary = GameState.recovered_materials.duplicate()
	var previous_index := item_index
	feedback = "Boa escolha! " + RECYCLING_TIPS[category]
	inventory.erase(item_index)
	GameState.record_material(category, false)
	sorted_items.append(item_index)
	item_index = -1
	selected = false
	if sorted_items.size() == ITEMS.size():
		var before := _education_snapshot()
		sorted_items.clear()
		_sync_mission_state()
		var reward: int = GameState.complete_recycling()
		if reward == 0:
			inventory = previous_inventory
			sorted_items = previous_sorted
			GameState.recovered_materials = previous_materials
			_sync_mission_state()
			item_index = previous_index
			selected = true
			feedback = "Não foi possível salvar. Tente novamente."
			show_challenge()
			return
		education.record_attempt("recycling", true, previous_index)
		education.mission_completed("recycling")
		_education_progress(before)
		_clear_map_challenge()
		_clear()
		_text("PRAÇA MAIS LIMPA!", 26)
		_text(feedback, 17)
		_text("Recic: Você separou os seis resíduos! Confira as regras da coleta local.")
		_text("Você ganhou %d EcoPoints! Use-os para melhorar EcoVille." % reward)
		phase = "result"
		_button("Voltar à cidade", show_city)
	else:
		if not _save_mission():
			inventory = previous_inventory
			sorted_items = previous_sorted
			GameState.recovered_materials = previous_materials
			_sync_mission_state()
			item_index = previous_index
			selected = true
			feedback = "Não foi possível salvar. Tente novamente."
			show_challenge()
			_focus_selected_inventory()
			return
		education.record_attempt("recycling", true, previous_index)
		GameState.changed.emit()
		tutorial.action("correct")
		if inventory.is_empty():
			map_challenge.focus_waste()
		show_challenge()
		if not inventory.is_empty():
			_focus_inventory()
