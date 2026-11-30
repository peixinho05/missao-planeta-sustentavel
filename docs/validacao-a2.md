# Validação da A2 — Energia do Futuro

## Escopo verificado em 2026-11-27

- Acesso após as quatro ações de água; escolha das quatro ações de energia por eventos simulados e orientação sem punição para o local sombreado.
- Demonstração animada, treino repetível sem alterar progresso ou pontos, navegação por Tab/Enter e opção de clicar nas ilustrações e nos botões.
- Recompensa única, projeto solar já instalado, saldo insuficiente, falha simulada de gravação, compatibilidade com salvamento anterior e recuperação do progresso.
- Integração água → energia → projeto solar e recarga. A instalação cria um painel identificável na cidade; após um dia, o indicador fictício de energia renovável aumenta e a poluição fictícia por energia diminui. O estado permanece após recarga.
- `test_energy_mission.gd` foi executado com renderização gráfica e eventos simulados em janelas solicitadas de 800 × 600, 1280 × 720 e 1600 × 900, nesta estação. A aparência da cena e do painel na cidade foi inspecionada por capturas.

Os testes usam arquivos em `.tools/testdata` e não usam o progresso normal do jogador. A verificação da instalação não garante que todas as combinações de câmera, resoluções e construções estejam visualmente livres de sobreposições.

## Limitações e pendências

- Eventos simulados e capturas não substituem uso físico de mouse e teclado nem teste com pessoas, incluindo perfis com diferentes necessidades de acessibilidade.
- Na captura em janela solicitada de 800 × 600, a interface aparece reduzida e o texto é pequeno; legibilidade deve ser avaliada com pessoas e em equipamentos reais.
- Não houve revisão pedagógica independente, teste de desempenho em computadores modestos ou validação de funcionamento offline fora deste ambiente.
- Cenário e Volt permanecem ilustrações provisórias; não há narração. Uma consulta local ao sintetizador do Windows retornou somente voz `en-US`; a tentativa alternativa por SAPI retornou erro `0x80045039`. Isso não comprova indisponibilidade de vozes em outros computadores.
- Falhas de gravação foram simuladas, não reproduzidas com falha física de disco. Conclusão final da A2 depende das validações e refinamentos acima.
