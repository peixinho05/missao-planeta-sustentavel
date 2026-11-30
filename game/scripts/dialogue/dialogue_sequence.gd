extends RefCounted

var lines: Array = []
var position := 0

func start(new_lines: Array) -> bool:
	if new_lines.is_empty(): return false
	for line in new_lines:
		if not line is Dictionary or not line.get("speaker") is String or not line.get("text") is String:
			return false
		if line["speaker"].strip_edges().is_empty() or line["text"].strip_edges().is_empty(): return false
	lines = new_lines.duplicate(true)
	position = 0
	return true

func current() -> Dictionary:
	return lines[position].duplicate(true) if not lines.is_empty() else {}

func next() -> bool:
	if lines.is_empty() or position >= lines.size() - 1: return false
	position += 1
	return true

func previous() -> bool:
	if lines.is_empty() or position <= 0: return false
	position -= 1
	return true
