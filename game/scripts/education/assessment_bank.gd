extends RefCounted

# Instrumento preliminar: requer revisão pedagógica antes de uso avaliativo.
const VERSION := 1
const QUESTIONS := [
	{"text": "Onde separar uma folha de papel limpa e seca?", "choices": ["Papel", "Vidro", "Orgânico"], "correct": 0},
	{"text": "Ao escovar os dentes, o que ajuda a economizar água?", "choices": ["Deixar a água aberta", "Fechar a torneira", "Abrir mais a torneira"], "correct": 1},
	{"text": "O que ajuda a economizar energia em um quarto vazio?", "choices": ["Apagar a luz", "Ligar a TV", "Acender mais luzes"], "correct": 0}
]
const SATISFACTION := [
	{"label": "Gostei", "value": "gostei"},
	{"label": "Mais ou menos", "value": "mais_ou_menos"},
	{"label": "Não gostei", "value": "nao_gostei"}
]

static func score(answers: Array) -> int:
	if answers.size() != QUESTIONS.size(): return -1
	var result := 0
	for index in range(QUESTIONS.size()):
		if not answers[index] is int or answers[index] < 0 or answers[index] >= QUESTIONS[index].choices.size(): return -1
		if answers[index] == QUESTIONS[index].correct: result += 1
	return result
