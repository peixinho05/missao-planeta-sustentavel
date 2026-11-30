extends Node3D

signal waste_clicked(index: int)
signal bin_clicked(category: String)
signal station_clicked
signal quest_clicked
signal scrap_clicked(index: int)
signal waste_dropped(index: int, category: String)
signal guide_clicked

const ECO_THEME := preload("res://scripts/ui/eco_theme.gd")
const WASTE_POSITIONS := [Vector3(-5, 0, -0.7), Vector3(-3, 0, 1.0), Vector3(-1, 0, -0.9), Vector3(1, 0, 0.8), Vector3(3, 0, -0.8), Vector3(5, 0, 0.8)]
const SCRAP_POSITIONS := [Vector3(-4.4, 0, -2.2), Vector3(0.5, 0, -2.8), Vector3(10, 0, 5), Vector3(-8, 0, -2.5), Vector3(-7, 0, 1.6), Vector3(-10, 0, 1.6)]
const BIN_INFO := [["Papel", "3886d0"], ["Plástico", "d94b4b"], ["Vidro", "38a863"], ["Metal", "e0b832"], ["Orgânico", "936145"]]
const WASTE_VISUALS := preload("res://scripts/missions/waste_visuals.gd")
var camera: Camera3D
var items: Array
var daily_positions: Array = []
var waste_nodes: Array[Node3D] = []
var waste_buttons: Array[Button] = []
var bin_nodes: Array[Node3D] = []
var bin_buttons: Array[Button] = []
var overlay: CanvasLayer
var mode := "waste"
var tween: Tween
var home_position: Vector3
var home_size: float
var exploration_position: Vector3
var exploration_size: float
var station_button: Button
var quest_button: Button
var quest_node: Node3D
var guide_node: Node3D
var guide_button: Button
var scrap_nodes: Array[Node3D] = []
var scrap_buttons: Array[Button] = []
var quest_complete := false
var scrap_collected: Array = []
var reduce_motion := false

static func positions_for_day(day: int) -> Array:
	return _daily_shuffle(WASTE_POSITIONS, day)

static func _daily_shuffle(source: Array, day: int) -> Array:
	var slots: Array = source.duplicate()
	if day > 0:
		var rng := RandomNumberGenerator.new()
		rng.seed = day
		for index in range(slots.size() - 1, 0, -1):
			var other := rng.randi_range(0, index)
			var temp = slots[index]
			slots[index] = slots[other]
			slots[other] = temp
	return slots

func setup(camera_node: Camera3D, item_data: Array, day: int = 0, reduced: bool = false) -> void:
	camera = camera_node
	items = item_data
	reduce_motion = reduced
	daily_positions = positions_for_day(day)
	home_position = camera.position
	home_size = camera.size
	exploration_position = home_position
	exploration_size = home_size
	overlay = CanvasLayer.new()
	overlay.layer = 2
	add_child(overlay)
	for index in range(items.size()):
		var node := _waste_object(index)
		waste_nodes.append(node)
		var button := _hit_target("✦", "Recolher " + str(items[index][0]), Vector2(44, 44), Color("e5a324"))
		button.add_theme_font_size_override("font_size", 18)
		button.pressed.connect(func(): waste_clicked.emit(index))
		waste_buttons.append(button)
	for index in range(BIN_INFO.size()):
		var info: Array = BIN_INFO[index]
		var bin_color := Color(info[1])
		var node := _bin_object(Vector3((index - 2) * 1.6, 0, 1), bin_color)
		node.visible = false
		bin_nodes.append(node)
		var button := _hit_target(str(info[0]), "Coletor de " + str(info[0]), Vector2(96, 62), bin_color.darkened(0.08))
		button.set_script(load("res://scripts/ui/recycling_drop_target.gd"))
		button.set("category", str(info[0]))
		button.set("mission_id", get_instance_id())
		button.connect("waste_dropped", func(item_index: int, category: String): waste_dropped.emit(item_index, category))
		var symbol = preload("res://scripts/ui/bin_symbol.gd").new()
		symbol.name = "BinSymbol"
		symbol.category = str(info[0])
		symbol.position = Vector2(4, 4)
		button.add_child(symbol)
		button.visible = false
		button.pressed.connect(func(): bin_clicked.emit(str(info[0])))
		bin_buttons.append(button)
	station_button = _hit_target("LIXEIRA", "Abrir lixeira de coleta", Vector2(96, 40), Color("d65a47"))
	station_button.pressed.connect(func(): station_clicked.emit())
	quest_node = _quest_object(Vector3(5, 0, -3.5))
	quest_button = _hit_target("MISSÃO ♻", "Ajudar Recic a consertar a sacola", Vector2(104, 40), Color("289681"))
	quest_button.pressed.connect(func(): quest_clicked.emit())
	guide_node = _recic_object(Vector3(9.5, 0, -1.8))
	guide_button = _hit_target("RECIC", "Conversar com Recic", Vector2(88, 66), Color("2e8e99"))
	guide_button.pressed.connect(func(): guide_clicked.emit())
	var scrap_positions := _daily_shuffle(SCRAP_POSITIONS, day)
	for index in range(3):
		var node := _object(scrap_positions[index], Vector3(0.55, 0.14, 0.5), Color("eb88c8"))
		node.visible = false
		scrap_nodes.append(node)
		var button := _hit_target("♻", "Recolher retalho limpo", Vector2(44, 44), Color("c95aa4"))
		button.add_theme_font_size_override("font_size", 17)
		button.visible = false
		button.pressed.connect(func(): scrap_clicked.emit(index))
		scrap_buttons.append(button)
	set_process(true)

func _bin_object(pos: Vector3, color: Color) -> Node3D:
	var node := _object(pos, Vector3(0.95, 1.05, 0.80), color)
	var lid := MeshInstance3D.new()
	var lid_shape := BoxMesh.new()
	lid_shape.size = Vector3(1.06, 0.16, 0.90)
	lid.mesh = lid_shape
	lid.position.y = 1.12
	var lid_mat := StandardMaterial3D.new()
	lid_mat.albedo_color = color.darkened(0.24)
	lid.material_override = lid_mat
	node.add_child(lid)
	var slot := MeshInstance3D.new()
	var slot_shape := BoxMesh.new()
	slot_shape.size = Vector3(0.56, 0.05, 0.24)
	slot.mesh = slot_shape
	slot.position.y = 1.21
	var slot_mat := StandardMaterial3D.new()
	slot_mat.albedo_color = Color("1f2c2e")
	slot.material_override = slot_mat
	node.add_child(slot)
	return node

func _quest_object(pos: Vector3) -> Node3D:
	var node := _object(pos, Vector3(0.74, 0.62, 0.62), Color("34b39c"))
	var top := MeshInstance3D.new()
	var top_mesh := BoxMesh.new()
	top_mesh.size = Vector3(0.84, 0.12, 0.72)
	top.mesh = top_mesh
	top.position.y = 0.68
	var top_mat := StandardMaterial3D.new()
	top_mat.albedo_color = Color("f4d378")
	top.material_override = top_mat
	node.add_child(top)
	return node

func _recic_object(pos: Vector3) -> Node3D:
	var node := _object(pos, Vector3(0.55, 0.66, 0.45), Color("44a3ad"))
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.32
	head_mesh.height = 0.64
	head_mesh.radial_segments = 14
	head_mesh.rings = 8
	head.mesh = head_mesh
	head.position.y = 0.95
	var head_material := StandardMaterial3D.new()
	head_material.albedo_color = Color("9de6db")
	head.material_override = head_material
	node.add_child(head)
	var cap := MeshInstance3D.new()
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 0.28
	cap_mesh.bottom_radius = 0.34
	cap_mesh.height = 0.12
	cap.mesh = cap_mesh
	cap.position.y = 1.23
	var cap_mat := StandardMaterial3D.new()
	cap_mat.albedo_color = Color("2b7782")
	cap.material_override = cap_mat
	node.add_child(cap)
	return node

func wire_focus(panel: VBoxContainer) -> void:
	var chain: Array[Button] = []
	if mode == "waste":
		for button in waste_buttons:
			if button.visible: chain.append(button)
		for button in [station_button, quest_button, guide_button]:
			if button.visible: chain.append(button)
		for button in scrap_buttons:
			if button.visible: chain.append(button)
	else:
		for button in bin_buttons:
			if button.visible: chain.append(button)
	for control in panel.get_children():
		if control is Button and control.visible: chain.append(control)
	if chain.is_empty(): return
	for index in range(chain.size()):
		var current := chain[index]
		var next := chain[(index + 1) % chain.size()]
		current.focus_next = current.get_path_to(next)
		next.focus_previous = next.get_path_to(current)

func _waste_object(index: int) -> Node3D:
	var node: Node3D = WASTE_VISUALS.create_waste(index)
	node.position = daily_positions[index]
	add_child(node)
	return node

func _object(pos: Vector3, size: Vector3, color: Color) -> Node3D:
	var node := Node3D.new()
	node.position = pos
	add_child(node)
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position.y = size.y / 2.0
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material_override = material
	node.add_child(mesh)
	return node

func _hit_target(label: String, hint: String, size: Vector2, badge_color: Color = Color("2e8b68")) -> Button:
	var button := Button.new()
	button.text = label
	button.tooltip_text = hint
	button.custom_minimum_size = size
	button.size = size
	ECO_THEME.style_map_badge(button, badge_color)
	overlay.add_child(button)
	return button

func _process(_delta: float) -> void:
	if camera == null: return
	for index in range(waste_nodes.size()):
		if is_instance_valid(waste_nodes[index]):
			var point: Vector3 = waste_nodes[index].global_position + Vector3(0, 0.45, 0)
			waste_buttons[index].position = camera.unproject_position(point) - waste_buttons[index].size / 2.0
	station_button.position = camera.unproject_position(Vector3(3, 0.7, 2)) - station_button.size / 2.0
	quest_button.position = camera.unproject_position(quest_node.global_position + Vector3(0, 0.7, 0)) - quest_button.size / 2.0
	guide_button.position = camera.unproject_position(guide_node.global_position + Vector3(0, 0.7, 0)) - guide_button.size / 2.0
	for index in range(scrap_nodes.size()):
		var scrap_point: Vector3 = scrap_nodes[index].global_position + Vector3(0, 0.35, 0)
		scrap_buttons[index].position = camera.unproject_position(scrap_point) - scrap_buttons[index].size / 2.0
	for index in range(bin_nodes.size()):
		var point: Vector3 = bin_nodes[index].global_position + Vector3(0, 0.75, 0)
		bin_buttons[index].position = camera.unproject_position(point) - bin_buttons[index].size / 2.0

func focus_bins() -> void:
	if mode == "waste":
		exploration_position = camera.position
		exploration_size = camera.size
	mode = "bins"
	for button in waste_buttons: button.visible = false
	station_button.visible = false
	quest_button.visible = false
	quest_node.visible = false
	guide_button.visible = false
	guide_node.visible = false
	for button in scrap_buttons: button.visible = false
	for node in scrap_nodes: node.visible = false
	for node in bin_nodes: node.visible = true
	for button in bin_buttons: button.visible = true
	_move_camera(Vector3(-2.5, 0, 1), 10.5)

func focus_waste() -> void:
	var returning_from_bins := mode == "bins"
	mode = "waste"
	for node in bin_nodes: node.visible = false
	for button in bin_buttons: button.visible = false
	for index in range(waste_nodes.size()):
		waste_buttons[index].visible = waste_nodes[index].visible
	station_button.visible = true
	guide_button.visible = true
	guide_node.visible = true
	_update_quest()
	if returning_from_bins:
		_move_camera(exploration_position - home_position, exploration_size)
	else:
		_move_camera(Vector3.ZERO, home_size)
	for button in waste_buttons:
		if button.visible:
			button.grab_focus()
			break

func set_quest(collected: Array, complete: bool) -> void:
	scrap_collected = collected.duplicate()
	quest_complete = complete
	_update_quest()

func _update_quest() -> void:
	quest_node.visible = mode == "waste" and not quest_complete
	quest_button.visible = mode == "waste" and not quest_complete
	for index in range(scrap_nodes.size()):
		var show_scrap: bool = mode == "waste" and not quest_complete and index not in scrap_collected
		scrap_nodes[index].visible = show_scrap
		scrap_buttons[index].visible = show_scrap

func mark_sorted(index: int) -> void:
	waste_nodes[index].visible = false
	waste_buttons[index].visible = false

func _move_camera(target: Vector3, zoom: float) -> void:
	if tween and tween.is_running(): tween.kill()
	tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera, "position", target + home_position, 0.0 if reduce_motion else 0.65)
	tween.tween_property(camera, "size", zoom, 0.0 if reduce_motion else 0.65)

func stop_camera_transition() -> void:
	if tween and tween.is_running(): tween.kill()

func restore_camera() -> void:
	if tween and tween.is_running(): tween.kill()
	camera.position = home_position
	camera.size = home_size
