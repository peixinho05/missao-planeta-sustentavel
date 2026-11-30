extends Button

signal waste_dropped(index: int, category: String)
var category := ""
var mission_id := 0

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("kind") == "recycling_waste" and data.get("mission") == mission_id and data.get("index") is int and data.get("index") >= 0 and not category.is_empty()

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if _can_drop_data(_at_position, data):
		waste_dropped.emit(data["index"], category)
