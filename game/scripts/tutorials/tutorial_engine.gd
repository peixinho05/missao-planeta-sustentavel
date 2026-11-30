extends RefCounted

var step := ""
var steps: Dictionary = {}

func configure(definition: Dictionary, initial: String) -> bool:
	if not definition.has(initial) or definition.is_empty(): return false
	for id in definition:
		if not id is String or not definition[id] is Dictionary: return false
		var entry: Dictionary = definition[id]
		if not entry.get("text") is String or not entry.get("on") is Dictionary: return false
		for event in entry["on"]:
			if not event is String or not entry["on"][event] is String or not definition.has(entry["on"][event]): return false
	steps = definition.duplicate(true)
	step = initial
	return true

func reset(initial: Variant) -> bool:
	if not initial is String or not steps.has(initial): return false
	step = initial
	return true

func action(event: String) -> void:
	if not steps.has(step): return
	var transitions: Dictionary = steps[step]["on"]
	if transitions.has(event): step = transitions[event]

func instruction() -> String:
	return steps[step]["text"] if steps.has(step) else ""
