extends Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var card := Rect2(545, 75, 680, 540)
	# Sombra projetada
	draw_rect(Rect2(card.position + Vector2(10, 12), card.size), Color(0.08, 0.20, 0.16, 0.24))
	# Pergaminho creme claro
	draw_rect(card, Color("fffaf0"))
	# Faixa superior decorativa
	draw_rect(Rect2(card.position.x + 12, card.position.y + 12, card.size.x - 24, 52), Color("288762"))
	# Molduras dourada e verde
	draw_rect(card.grow(-12), Color("d9a944"), false, 4)
	draw_rect(card.grow(-22), Color("67ab82"), false, 2)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(card.position.x, 121), "MISSÃO PLANETA SUSTENTÁVEL", HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 18, Color("fff8e5"))
	draw_string(font, Vector2(card.position.x, 206), "CERTIFICADO", HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 46, Color("1b4a3a"))
	draw_line(Vector2(655, 222), Vector2(1115, 222), Color("e0b653"), 3)
	draw_string(font, Vector2(card.position.x, 274), "Guardião do Planeta", HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 36, Color("288762"))
	draw_string(font, Vector2(card.position.x, 322), "Por cuidar dos resíduos, da água", HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 22, Color("3c5e52"))
	draw_string(font, Vector2(card.position.x, 354), "e da energia renovável em EcoVille!", HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 22, Color("3c5e52"))
	# Fitas do selo
	draw_colored_polygon(PackedVector2Array([Vector2(855, 490), Vector2(820, 582), Vector2(856, 562), Vector2(882, 582)]), Color("2b8c67"))
	draw_colored_polygon(PackedVector2Array([Vector2(915, 490), Vector2(950, 582), Vector2(914, 562), Vector2(888, 582)]), Color("37a379"))
	# Selo dourado com estrela
	draw_circle(Vector2(885, 465), 62, Color("d9a63a"))
	draw_circle(Vector2(885, 465), 54, Color("f5cc64"))
	draw_circle(Vector2(885, 465), 44, Color("fff4c9"))
	var star := PackedVector2Array()
	for index in range(10):
		var angle := -PI / 2.0 + index * PI / 5.0
		var radius := 32.0 if index % 2 == 0 else 14.0
		star.append(Vector2(885, 465) + Vector2(cos(angle), sin(angle)) * radius)
	draw_colored_polygon(star, Color("2e9369"))
	# Folhinhas nos cantos
	for point in [Vector2(598, 558), Vector2(1172, 558)]:
		draw_circle(point, 14, Color("7cc08d"))
		draw_circle(point + Vector2(10, -8), 9, Color("4ea06d"))
		draw_line(point + Vector2(-14, 14), point + Vector2(10, -10), Color("286b49"), 3.5)
