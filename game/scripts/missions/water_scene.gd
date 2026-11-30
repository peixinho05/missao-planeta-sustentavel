extends Control

signal action_requested(id: int)

const ECO_THEME := preload("res://scripts/ui/eco_theme.gd")
const ACTIONS := ["Fechar torneira", "Encerrar banho", "Usar vassoura", "Avisar uma pessoa adulta"]
const ROOM_TITLES := ["PIAS E TORNEIRAS", "BANHEIRO", "CALÇADA", "VAZAMENTO"]
var action_buttons: Array[Button] = []
var object_buttons: Array[Button] = []
var completed_actions: Array = []
var guided_index := -1

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = ECO_THEME.build_theme(false)
	for index in range(ACTIONS.size()):
		var object_button := Button.new()
		object_button.position = Vector2(540 + (index % 2) * 350, 105 if index < 2 else 385)
		object_button.size = Vector2(290, 165)
		object_button.tooltip_text = ACTIONS[index]
		object_button.focus_mode = Control.FOCUS_NONE
		object_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			object_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		object_button.pressed.connect(func(): action_requested.emit(index))
		add_child(object_button)
		object_buttons.append(object_button)
		var button := Button.new()
		button.text = ACTIONS[index]
		button.tooltip_text = ACTIONS[index]
		button.position = Vector2(540 + (index % 2) * 350, 285 if index < 2 else 590)
		button.size = Vector2(290, 52)
		button.add_theme_font_size_override("font_size", 17)
		ECO_THEME.style_accent_button(button, Color("2b8cc2"))
		button.pressed.connect(func(): action_requested.emit(index))
		add_child(button)
		action_buttons.append(button)

func set_progress(completed: Array) -> void:
	completed_actions = completed.duplicate()
	for index in range(action_buttons.size()):
		var done: bool = index in completed
		action_buttons[index].disabled = done
		object_buttons[index].disabled = done
		action_buttons[index].text = ("✓ " if done else "") + ACTIONS[index]
		if done:
			ECO_THEME.style_primary_button(action_buttons[index], false)
		else:
			ECO_THEME.style_accent_button(action_buttons[index], Color("2b8cc2"))
	queue_redraw()

func set_guidance(index: int) -> void:
	guided_index = index
	queue_redraw()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	# Moldura principal da casa com sombra suave
	draw_rect(Rect2(516, 41, 744, 646), Color(0.08, 0.22, 0.24, 0.18))
	draw_rect(Rect2(510, 35, 744, 646), Color("d5eef5"))
	draw_rect(Rect2(510, 35, 744, 646), Color("68aec4"), false, 3.0)
	# Barra de título da casa
	draw_rect(Rect2(510, 35, 744, 46), Color("2986b8"))
	draw_string(font, Vector2(534, 65), "CASA DE ECOVILLE • CADA GOTA CONTA", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	# Interior em 4 cômodos
	draw_rect(Rect2(525, 90, 714, 575), Color("fff8e6"))
	for room_idx in range(4):
		var rx := 534 + (room_idx % 2) * 352
		var ry := 98 if room_idx < 2 else 380
		var done := room_idx in completed_actions
		draw_rect(Rect2(rx, ry, 340, 272), Color("eef9f2") if done else Color("fffcf2"))
		draw_rect(Rect2(rx, ry, 340, 272), Color("53b078") if done else Color("e0cda8"), false, 2.5)
		draw_string(font, Vector2(rx + 12, ry + 22), ROOM_TITLES[room_idx], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("2e6e54") if done else Color("6f5e42"))
	if guided_index >= 0 and guided_index < 4:
		var left := 535 + (guided_index % 2) * 350
		var top := 98 if guided_index < 2 else 380
		draw_rect(Rect2(left, top, 338, 178), Color("f1b42c"), false, 5)

	# 1) Pia e torneira estilizadas
	draw_rect(Rect2(582, 206, 190, 50), Color("e3edf0"))
	draw_rect(Rect2(592, 206, 170, 24), Color("a7d2de"))
	draw_rect(Rect2(582, 206, 190, 50), Color("7999a3"), false, 2.0)
	draw_line(Vector2(680, 208), Vector2(680, 146), Color("55737a"), 12)
	draw_line(Vector2(674, 146), Vector2(730, 146), Color("55737a"), 12)
	draw_circle(Vector2(680, 146), 7, Color("7b9aa3"))
	if 0 not in completed_actions:
		draw_circle(Vector2(726, 174), 8, Color("39a9e0"))
		draw_circle(Vector2(726, 196), 6, Color("66c7f5"))

	# 2) Chuveiro com azulejos e gotas
	draw_rect(Rect2(965, 130, 190, 126), Color("e6f3f7"))
	draw_line(Vector2(1040, 135), Vector2(1132, 135), Color("55737a"), 10)
	draw_line(Vector2(1040, 135), Vector2(1040, 168), Color("55737a"), 10)
	draw_colored_polygon(PackedVector2Array([Vector2(1015, 184), Vector2(1065, 184), Vector2(1050, 166), Vector2(1030, 166)]), Color("72939c"))
	if 1 not in completed_actions:
		for x in [1018, 1040, 1062]:
			draw_circle(Vector2(x, 206), 6, Color("39a9e0"))
			draw_circle(Vector2(x, 228), 5, Color("6bc9f5"))

	# 3) Calçada e vassoura/mangueira
	draw_rect(Rect2(560, 514, 232, 58), Color("cfd6d2"))
	draw_rect(Rect2(560, 514, 232, 58), Color("9fa8a3"), false, 2.0)
	if 2 in completed_actions:
		draw_line(Vector2(648, 452), Vector2(710, 540), Color("b06d38"), 10)
		draw_rect(Rect2(684, 532, 82, 22), Color("d6a64f"))
		draw_rect(Rect2(684, 532, 82, 22), Color("9c732e"), false, 2.0)
	else:
		draw_line(Vector2(606, 476), Vector2(728, 516), Color("4f8a5b"), 12)
		for x in [724, 746, 768]:
			draw_circle(Vector2(x, 532), 6, Color("39a9e0"))

	# 4) Cano com vazamento (aviso a adulto)
	draw_line(Vector2(980, 488), Vector2(1148, 488), Color("6e8b91"), 16)
	draw_rect(Rect2(1058, 476, 24, 24), Color("557075"))
	if 3 not in completed_actions:
		draw_circle(Vector2(1070, 522), 9, Color("39a9e0"))
		draw_circle(Vector2(1070, 550), 7, Color("6bc9f5"))

	# Gota, guia mascote com brilho e sorriso
	var g := Vector2(1214, 58)
	draw_circle(g, 20, Color("48bdf2"))
	draw_circle(g + Vector2(-6, -6), 6, Color(1, 1, 1, 0.35))
	draw_circle(g + Vector2(-6, -2), 2.8, Color("143947"))
	draw_circle(g + Vector2(6, -2), 2.8, Color("143947"))
	draw_arc(g + Vector2(0, 3), 7, 0.2, PI - 0.2, 12, Color("143947"), 2.2, true)
