extends SceneTree

func fail(message: String) -> void:
	printerr("FAIL: ", message)
	quit(1)

func _initialize() -> void:
	var tutorial = load("res://scripts/tutorials/recycling_tutorial.gd").new()
	tutorial.reset(false)
	if tutorial.step != "collect": fail("início da orientação"); return
	tutorial.action("station")
	if tutorial.step != "collect": fail("avançou sem recolher"); return
	tutorial.action("collect")
	if tutorial.step != "station": fail("orientação da lixeira"); return
	tutorial.action("station")
	tutorial.action("select")
	if tutorial.step != "bin": fail("orientação dos coletores"); return
	tutorial.action("wrong")
	if tutorial.step != "bin": fail("erro avançou o tutorial"); return
	tutorial.action("correct")
	if tutorial.step != "practice": fail("prática independente ausente"); return
	tutorial.action("correct")
	if tutorial.step != "done": fail("prática independente não terminou"); return
	tutorial.reset(true)
	if tutorial.step != "station": fail("repetição com inventário"); return
	print("PASS: tutorial progride por ações e respeita erros e repetição")
	quit()
