extends Control

var category := ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(24, 24)
	queue_redraw()

func _draw() -> void:
	var ink := Color.WHITE
	draw_circle(Vector2(12, 12), 11, Color(0.08, 0.16, 0.13, 0.9))
	match category:
		"Papel":
			draw_rect(Rect2(7, 5, 10, 14), ink, false, 2.0)
			draw_line(Vector2(9, 10), Vector2(15, 10), ink, 1.5)
			draw_line(Vector2(9, 14), Vector2(15, 14), ink, 1.5)
		"Plástico":
			draw_polyline(PackedVector2Array([Vector2(10, 5), Vector2(14, 5), Vector2(14, 8), Vector2(16, 10), Vector2(16, 18), Vector2(8, 18), Vector2(8, 10), Vector2(10, 8), Vector2(10, 5)]), ink, 1.8, true)
		"Vidro":
			draw_polyline(PackedVector2Array([Vector2(7, 6), Vector2(17, 6), Vector2(16, 12), Vector2(12, 15), Vector2(8, 12), Vector2(7, 6)]), ink, 1.8, true)
			draw_line(Vector2(12, 15), Vector2(12, 19), ink, 1.8)
		"Metal":
			draw_rect(Rect2(7, 7, 10, 11), ink, false, 2.0)
			draw_line(Vector2(7, 5), Vector2(17, 5), ink, 2.0)
		"Orgânico":
			draw_arc(Vector2(12, 12), 6, -PI * 0.8, PI * 0.2, 12, ink, 2.0, true)
			draw_line(Vector2(8, 17), Vector2(17, 7), ink, 2.0)
