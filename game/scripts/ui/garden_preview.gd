extends Control

signal plot_chosen(index: int)

var stages: Array = []
var reduced_motion := false
var elapsed := 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(450, 82)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	set_process(not reduced_motion and stages.has(1))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		for index in range(stages.size()):
			if absf(event.position.x - (75.0 + index * 145.0)) <= 55.0:
				accept_event()
				plot_chosen.emit(index)
				return

func _process(delta: float) -> void:
	elapsed = fmod(elapsed + delta, 1.2)
	queue_redraw()

func _draw() -> void:
	# Céu e gramado do jardim
	draw_rect(Rect2(0, 0, 450, 82), Color("e5f5ec"))
	draw_rect(Rect2(0, 56, 450, 26), Color("98cf84"))
	draw_rect(Rect2(0, 0, 450, 82), Color("88b798"), false, 2.0)
	for index in range(stages.size()):
		var x := 75.0 + index * 145.0
		# Borda de madeira e terra fofa do canteiro
		draw_rect(Rect2(x - 56, 56, 112, 16), Color("b87b4b"))
		draw_rect(Rect2(x - 51, 59, 102, 10), Color("7a492a"))
		if stages[index] == 0:
			draw_circle(Vector2(x - 10, 64), 3, Color("4d2e1b"))
			draw_circle(Vector2(x + 8, 63), 3.5, Color("4d2e1b"))
			continue
		var height := 22 if stages[index] == 1 else 40
		var crown := Vector2(x, 58 - height)
		draw_line(Vector2(x, 59), crown, Color("734422"), 6)
		if stages[index] == 1:
			draw_circle(crown + Vector2(-7, 2), 8, Color("4ca860"))
			draw_circle(crown + Vector2(7, 0), 8, Color("63be72"))
			var fall := 10.0 if reduced_motion else elapsed * 20.0
			draw_circle(Vector2(x + 18, 12 + fall), 4, Color("4bb8f0"))
			draw_circle(Vector2(x + 26, 6 + fall), 3, Color("6fd0ff"))
		else:
			draw_circle(crown + Vector2(-10, 4), 13, Color("388c52"))
			draw_circle(crown + Vector2(10, 4), 13, Color("388c52"))
			draw_circle(crown + Vector2(0, -4), 15, Color("53b068"))
			var blossom: Color = [Color("f5c542"), Color("eb6a5b"), Color("b975d6")][index]
			for offset in [Vector2(-9, -3), Vector2(6, -8), Vector2(9, 4), Vector2(-3, 5)]:
				draw_circle(crown + offset, 4, blossom)
