extends SceneTree

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func _initialize() -> void:
	if not ResourceLoader.exists("res://scripts/tutorials/tutorial_engine.gd"):
		fail("controlador reutilizável ausente"); return
	var guide = load("res://scripts/tutorials/tutorial_engine.gd").new()
	var config := {
		"observe": {"text": "Observe a água.", "on": {"observe": "practice"}},
		"practice": {"text": "Feche a torneira.", "on": {"correct": "done", "back": "observe"}},
		"done": {"text": "Muito bem!", "on": {}}
	}
	if not guide.configure(config, "observe") or guide.instruction() != "Observe a água.":
		fail("início de tutorial alternativo"); return
	guide.action("wrong")
	if guide.step != "observe": fail("evento desconhecido avançou"); return
	guide.action("observe")
	if guide.instruction() != "Feche a torneira.": fail("transição para prática"); return
	guide.action("back")
	if guide.step != "observe": fail("retorno"); return
	guide.action("observe")
	guide.action("correct")
	if guide.step != "done": fail("conclusão"); return
	if not guide.reset("practice") or guide.step != "practice": fail("repetição"); return
	if guide.reset("inexistente") or guide.step != "practice": fail("etapa inválida alterou estado"); return
	if guide.configure({"start": {"text": "Teste", "on": {"go": "missing"}}}, "start"):
		fail("transição inválida aceita"); return
	if guide.step != "practice" or guide.instruction() != "Feche a torneira.":
		fail("configuração inválida destruiu tutorial anterior"); return
	print("PASS: tutorial reutilizável, retorno e validação de etapas")
	quit()
