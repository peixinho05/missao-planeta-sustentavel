extends "res://scripts/missions/water_scene.gd"

signal shadow_chosen
const ENERGY_ACTIONS := ["Apagar luz", "Desligar TV", "Abrir cortina", "Escolher telhado ao sol"]
const ENERGY_TITLES := ["QUARTO VAZIO", "SALA DE TV", "LUZ NATURAL", "PAINEL SOLAR"]
var shadow_button: Button

func _ready() -> void:
	super._ready()
	for index in range(4):
		action_buttons[index].text = ENERGY_ACTIONS[index]
		action_buttons[index].tooltip_text = ENERGY_ACTIONS[index]
		object_buttons[index].tooltip_text = ENERGY_ACTIONS[index]
		ECO_THEME.style_accent_button(action_buttons[index], Color("d68a24"))
	object_buttons[3].size.x = 145
	shadow_button = Button.new()
	shadow_button.text = "Sombra"
	shadow_button.tooltip_text = "Experimentar colocar na sombra"
	shadow_button.position = Vector2(1070, 525)
	shadow_button.size = Vector2(100, 42)
	ECO_THEME.style_secondary_button(shadow_button, false)
	shadow_button.pressed.connect(func(): shadow_chosen.emit())
	add_child(shadow_button)

func set_progress(completed: Array) -> void:
	super.set_progress(completed)
	for index in range(4):
		var done: bool = index in completed
		action_buttons[index].text = ("✓ " if done else "") + ENERGY_ACTIONS[index]
		if done:
			ECO_THEME.style_primary_button(action_buttons[index], false)
		else:
			ECO_THEME.style_accent_button(action_buttons[index], Color("d68a24"))
	shadow_button.disabled = 3 in completed

func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(516, 41, 744, 646), Color(0.18, 0.14, 0.06, 0.18))
	draw_rect(Rect2(510, 35, 744, 646), Color("faf0d7"))
	draw_rect(Rect2(510, 35, 744, 646), Color("d9aa52"), false, 3.0)
	draw_rect(Rect2(510, 35, 744, 46), Color("d48520"))
	draw_string(font, Vector2(534, 65), "CASA DE ECOVILLE • ENERGIA DO FUTURO", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	draw_rect(Rect2(525, 90, 714, 575), Color("fffaf0"))
	for room_idx in range(4):
		var rx := 534 + (room_idx % 2) * 352
		var ry := 98 if room_idx < 2 else 380
		var done := room_idx in completed_actions
		draw_rect(Rect2(rx, ry, 340, 272), Color("eef9f2") if done else Color("fffcf2"))
		draw_rect(Rect2(rx, ry, 340, 272), Color("53b078") if done else Color("e3cfa6"), false, 2.5)
		draw_string(font, Vector2(rx + 12, ry + 22), ENERGY_TITLES[room_idx], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("2e6e54") if done else Color("7c5b2b"))
	if guided_index >= 0 and guided_index < 4:
		draw_rect(Rect2(535 + (guided_index % 2) * 350, 98 if guided_index < 2 else 380, 338, 178), Color("f1b42c"), false, 5)

	# 1) Lâmpada e interruptor
	draw_line(Vector2(680, 128), Vector2(680, 152), Color("54676b"), 4)
	if 0 not in completed_actions:
		draw_circle(Vector2(680, 174), 48, Color(1.0, 0.91, 0.52, 0.55))
	draw_circle(Vector2(680, 174), 22, Color("f0bd42") if 0 not in completed_actions else Color("b4bcbc"))
	draw_rect(Rect2(752, 165, 28, 48), Color("e1e6e5"))
	draw_rect(Rect2(752, 165, 28, 48), Color("94a3a1"), false, 2.0)

	# 2) TV em rack
	draw_rect(Rect2(990, 134, 170, 102), Color("2c424a"))
	draw_rect(Rect2(1000, 144, 150, 82), Color("67cce0") if 1 not in completed_actions else Color("182429"))
	draw_rect(Rect2(1055, 236, 40, 10), Color("3c5660"))
	draw_rect(Rect2(1020, 246, 110, 8), Color("9e754c"))

	# 3) Janela e cortina
	draw_rect(Rect2(604, 412, 172, 124), Color("96d8f0") if 2 in completed_actions else Color("9e728e"))
	draw_rect(Rect2(604, 412, 172, 124), Color("6b5642"), false, 3.0)
	if 2 in completed_actions:
		draw_circle(Vector2(690, 464), 26, Color("ffd14d"))
		draw_rect(Rect2(604, 412, 24, 124), Color("b5829f"))
		draw_rect(Rect2(752, 412, 24, 124), Color("b5829f"))

	# 4) Telhado ensolarado vs sombra
	draw_colored_polygon(PackedVector2Array([Vector2(900, 514), Vector2(975, 446), Vector2(1050, 514)]), Color("cc795e"))
	draw_rect(Rect2(920, 514, 110, 44), Color("f5e4c4"))
	draw_circle(Vector2(936, 434), 17, Color("ffd14d"))
	if 3 in completed_actions:
		draw_rect(Rect2(944, 470, 62, 28), Color("245782"))
		draw_rect(Rect2(944, 470, 62, 28), Color("b4d8e6"), false, 2.0)
	draw_rect(Rect2(1088, 416, 56, 94), Color("7a8d96"))
	draw_rect(Rect2(1096, 428, 16, 18), Color("a7bac4"))
	draw_rect(Rect2(1120, 428, 16, 18), Color("a7bac4"))

	# Volt, guia mascote
	var v := Vector2(1214, 58)
	draw_circle(v, 20, Color("ffd14d"))
	draw_circle(v + Vector2(-6, -6), 6, Color(1, 1, 1, 0.35))
	draw_circle(v + Vector2(-6, -2), 2.8, Color("382a10"))
	draw_circle(v + Vector2(6, -2), 2.8, Color("382a10"))
	draw_arc(v + Vector2(0, 3), 7, 0.2, PI - 0.2, 12, Color("382a10"), 2.2, true)
