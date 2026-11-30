extends Control

var progress := 0
var bike := false

func _ready() -> void:
	custom_minimum_size = Vector2(360, 96)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var w := maxf(size.x, 360.0)
	draw_rect(Rect2(0, 0, w, 96), Color("e2f2d8"))
	draw_rect(Rect2(0, 0, w, 96), Color("88b798"), false, 2.0)
	# Árvores decorativas no fundo
	for pos in [Vector2(w * 0.25, 22), Vector2(w * 0.72, 74), Vector2(w * 0.85, 22)]:
		draw_circle(pos, 10, Color("99cc8a"))
		draw_circle(pos + Vector2(-3, -3), 5, Color("b4de9e"))
	var points := PackedVector2Array([Vector2(34, 68), Vector2(w * 0.48, 28 if bike else 70), Vector2(w - 38, 38)])
	draw_polyline(points, Color("ffffff"), 16, true)
	draw_polyline(points, Color("2e9478") if bike else Color("5c8d7a"), 11, true)
	for point in points:
		draw_circle(point, 9, Color("fff7db"))
		draw_circle(point, 9, Color("2e6b58"), false, 2.0)
	var current: Vector2 = points[clampi(progress, 0, 2)]
	draw_circle(current, 12, Color("d96743"))
	draw_circle(current, 6, Color("fff3d4"))
	var end := points[2]
	draw_line(end, end - Vector2(0, 26), Color("1f424d"), 3.5)
	draw_colored_polygon(PackedVector2Array([end - Vector2(0, 26), end + Vector2(20, -19), end - Vector2(0, 12)]), Color("e05d49"))
