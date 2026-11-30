extends "res://scripts/tutorials/tutorial_engine.gd"

const STEPS := {
	"collect": {"text": "Recic: Encontre um resíduo e clique nele para guardar.", "on": {"collect": "station"}},
	"station": {"text": "Recic: Agora procure e abra a LIXEIRA no mapa.", "on": {"station": "select"}},
	"select": {"text": "Recic: Escolha um item que você guardou.", "on": {"select": "bin", "close": "station"}},
	"bin": {"text": "Recic: Escolha o coletor do material desse item.", "on": {"correct": "practice", "close": "station"}},
	"practice": {"text": "Sua vez! Separe outro resíduo sem ajuda.", "on": {"correct": "done"}},
	"done": {"text": "Muito bem! Continue limpando EcoVille.", "on": {}}
}

func _init() -> void:
	configure(STEPS, "collect")

func reset(has_items: Variant) -> bool:
	if not has_items is bool: return false
	return super.reset("station" if has_items else "collect")
