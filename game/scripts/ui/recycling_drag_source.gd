extends Button

var waste_index := -1
var mission_id := 0

func _get_drag_data(_at_position: Vector2) -> Variant:
	if waste_index < 0 or mission_id == 0: return null
	var preview := Label.new()
	preview.text = text.trim_prefix("Escolher: ").trim_prefix("✓ ")
	set_drag_preview(preview)
	return {"kind": "recycling_waste", "index": waste_index, "mission": mission_id}
