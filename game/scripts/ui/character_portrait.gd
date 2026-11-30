extends Control

# Retratos estilizados em 2D; o nome também aparece em texto.
var speaker := ""

func _ready() -> void:
	custom_minimum_size = Vector2(360, 92)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	var card := Rect2(0, 4, size.x, 84)
	var is_eco := speaker == "Eco"
	var bg := Color("e6f5ea") if is_eco else Color("e4f4f6")
	var accent := Color("3b9b68") if is_eco else Color("348c99")
	draw_rect(card, bg)
	draw_rect(card, accent, false, 2.0)

	var center := Vector2(48, 46)
	var outline := Color("1f4235")
	var face := Color("8be0a2") if is_eco else Color("7ed0d9")
	# Sombra suave
	draw_circle(center + Vector2(2, 3), 34, Color(0.1, 0.22, 0.18, 0.16))
	draw_circle(center, 34, outline)
	draw_circle(center, 31, face)
	# Brilho suave no rosto
	draw_circle(center + Vector2(-10, -11), 11, Color(1, 1, 1, 0.24))

	if is_eco:
		# Folhinhas no topo de Eco
		draw_circle(center + Vector2(-12, -23), 9, Color("2e8755"))
		draw_circle(center + Vector2(6, -27), 8, Color("4ab374"))
		draw_line(center + Vector2(-2, -31), center + Vector2(-4, -18), Color("1f5d3a"), 2.5)
	else:
		# Boné/visor de Recic
		draw_rect(Rect2(center.x - 23, center.y - 31, 46, 11), Color("2b7782"), true)
		draw_rect(Rect2(center.x - 16, center.y - 36, 32, 9), Color("44a3b0"), true)
		draw_circle(center + Vector2(0, -31), 3, Color("fff3c4"))

	# Olhos com brilho e bochechas
	draw_circle(center + Vector2(-11, -3), 4.2, outline)
	draw_circle(center + Vector2(11, -3), 4.2, outline)
	draw_circle(center + Vector2(-12.2, -4.5), 1.4, Color.WHITE)
	draw_circle(center + Vector2(9.8, -4.5), 1.4, Color.WHITE)
	draw_circle(center + Vector2(-17, 5), 4.5, Color(0.95, 0.56, 0.56, 0.42))
	draw_circle(center + Vector2(17, 5), 4.5, Color(0.95, 0.56, 0.56, 0.42))
	draw_arc(center + Vector2(0, 3), 12, 0.22, PI - 0.22, 18, outline, 3.0, true)

	# Rótulo estilizado ao lado do retrato
	var font := ThemeDB.fallback_font
	var role := "Guardião da Natureza" if is_eco else "Especialista em Reciclagem"
	draw_string(font, Vector2(96, 42), speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("174837"))
	draw_string(font, Vector2(96, 65), role, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("486d60"))
