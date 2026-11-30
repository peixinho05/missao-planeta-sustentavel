extends SceneTree

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func _initialize() -> void:
	if not ResourceLoader.exists("res://scripts/dialogue/dialogue_sequence.gd"):
		fail("sequência de diálogo reutilizável ausente"); return
	var dialogue = load("res://scripts/dialogue/dialogue_sequence.gd").new()
	var lines := [{"speaker": "Gota", "text": "Vamos cuidar da água!"}, {"speaker": "Eco", "text": "Vamos juntos!"}]
	if not dialogue.start(lines) or dialogue.current().get("speaker") != "Gota": fail("início"); return
	if dialogue.previous(): fail("retornou antes da primeira fala"); return
	if not dialogue.next() or dialogue.current().get("speaker") != "Eco": fail("avanço"); return
	if dialogue.next(): fail("avançou além da última fala"); return
	if not dialogue.previous() or dialogue.current().get("speaker") != "Gota": fail("retorno"); return
	if dialogue.start([{"speaker": "Eco"}]) or dialogue.start([]): fail("falas inválidas aceitas"); return
	if dialogue.current().get("text") != "Vamos cuidar da água!": fail("entrada inválida alterou sequência"); return
	lines[0]["text"] = "alterada"
	if dialogue.current().get("text") != "Vamos cuidar da água!": fail("sequência compartilha dados mutáveis"); return
	print("PASS: diálogo reutilizável, limites e validação")
	quit()
