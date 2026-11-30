extends "res://scripts/tutorials/tutorial_engine.gd"

const STEPS := {
	"guided": {"text": "Volt: encontre a luz destacada e apague-a. Você também pode começar por outra ação.", "on": {"action": "practice"}},
	"practice": {"text": "Sua vez! Explore os espaços e experimente suas escolhas.", "on": {"done": "done"}},
	"done": {"text": "Muito bem! Economizar e gerar energia renovável ajudam de formas diferentes.", "on": {}}
}

func _init() -> void:
	configure(STEPS, "guided")

func reset_progress(completed: Array) -> void:
	if completed.size() >= 4: reset("done")
	elif completed.is_empty(): reset("guided")
	else: reset("practice")
