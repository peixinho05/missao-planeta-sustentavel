extends "res://scripts/tutorials/tutorial_engine.gd"

const STEPS := {
	"guided": {"text": "Gota: encontre a torneira destacada e feche-a. Você também pode escolher outra ação.", "on": {"action": "practice"}},
	"practice": {"text": "Sua vez! Explore os outros espaços e cuide da água.", "on": {"done": "done"}},
	"done": {"text": "Muito bem! Pequenas escolhas ajudam a cuidar da água.", "on": {}}
}

func _init() -> void:
	configure(STEPS, "guided")

func reset_progress(completed: Array) -> void:
	if completed.size() >= 4: reset("done")
	elif completed.is_empty(): reset("guided")
	else: reset("practice")
