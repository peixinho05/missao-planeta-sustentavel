# A5 — testes, refinamento e entrega

## Execução inicial — 2026-11-27

- `tools/test.ps1` executou 52 scripts de teste em modo headless e terminou com código zero. Os testes usam APPDATA e LOCALAPPDATA em `.tools/testdata`, separados da partida normal. Cobrem partes das missões, interface, simulação, dados educacionais e tratamento de salvamento; não são prova de usabilidade humana.
- Em janela de 1280 × 720, com perfil isolado e eventos simulados, `test_s3_journey.gd` percorreu reciclagem, reinício, repetição e projeto; `test_water_energy_sequence.gd` verificou sequência de água e energia, melhoria e recarga; `test_save_safety.gd` verificou gravação, backup, recuperação, versão e conflito. Os três processos terminaram com código zero. Os cenários usam métodos e eventos de teste; não representam uma jornada completa operada por uma pessoa.
- Godot 4.7.2 abriu o projeto com `--headless --editor --quit` e encerrou com código zero; isso não valida um executável exportado nem o uso offline.
- A configuração portátil consultada não continha modelos de exportação Windows correspondentes, e não havia preset no projeto; o executável não foi exportado nem testado. Para prosseguir, obter os modelos oficiais adequados à versão instalada, configurar exportação e testar o pacote gerado em ambiente isolado e offline.

## Exportação e medição inicial — 2026-11-27

- Foram obtidos os modelos oficiais de exportação do Godot 4.7.2; o primeiro download foi interrompido e concluído por retomada. Os arquivos Windows e `version.txt` foram extraídos para a instalação portátil. O preset `game/export_presets.cfg` gera `EcoVille.exe` e `EcoVille.pck` em `.tools/build-a5` e exclui `tests/*` do pacote. A exportação release terminou com código zero. Os modelos são da [página oficial Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/).
- O executável foi iniciado com perfil isolado, em modo headless e em modo gráfico Compatibility, ambos com encerramento automático e código zero. Esta verificação cobre inicialização e execução por alguns quadros, não navegação, gameplay ou desligamento de rede. O `.exe` e o `.pck` precisam permanecer juntos. Não houve teste fora deste computador.
- Medição exploratória da cidade, a partir do projeto no editor/runtime e não do pacote: 720 quadros em 5,00 segundos, média de 144,0 FPS a 1280 × 720, NVIDIA GeForce RTX 4060. A medição inclui apenas cidade parada após aquecimento, possivelmente limitada pela taxa de atualização; não indica mínimo de FPS, desempenho em missões ou em computadores modestos.

## Pendências

- Testar o jogo fisicamente com mouse e teclado e pessoas de perfis variados, com as autorizações pertinentes quando aplicáveis; revisar conteúdo e privacidade conforme [protocolo A4](validacao-a4.md).
- Testar o fluxo completo em um único percurso real, acessibilidade, contraste, desempenho e cenários de resolução; testar em computadores modestos e sem conexão.
- Testar falhas reais de disco e concorrência do salvamento sem comprometer dados do usuário. Os testes existentes simulam condições e não demonstram garantias contra queda de energia ou gravação simultânea.
- Corrigir e retestar problemas descobertos; exportar e validar o executável Windows e a documentação de instalação.

Não houve medição em computadores modestos nem revisão pedagógica nesta execução. A A5 está em andamento e estas evidências não concluem os critérios de entrega.

- 2026-11-27 — S2/S3 e A1–A5. Implementada leitura sob demanda dos textos visíveis do painel com F2 e voz portuguesa do sistema. A suíte percorreu os 52 scripts e chegou ao último PASS. Pacote Windows reexportado. Cliques simulados na janela do executável abriram a cidade e a praça e recolheram um resíduo. O JSON do perfil isolado registrou recycling_inventory=[0]. ZIP de teste contém EXE, PCK e guia em português. Faltam escuta por pessoa, jornada integral no pacote, teste desconectado, outros equipamentos e revisões pedagógicas.

- 2026-11-27 — Teste do pacote Windows em perfil fictício novo, janela de 1280 × 720. A automação enviou cliques à janela, recolheu retalhos e seis resíduos, errou e corrigiu um descarte, passou por água e energia, abriu o certificado, voltou à cidade e construiu o centro. O JSON indicou sacola liberada, três missões concluídas, centro construído e saldo 40. Após reexportar com os indicadores, outro processo abriu o mesmo perfil, percorreu diário → indicadores → certificado → cidade e comprou a melhoria solar. O JSON confirmou solar_grid, centro e saldo 20. O teste de interface e as gravações são automatizados. Permanecem validações físicas, pedagógicas, offline e em outros computadores.

- 2026-11-27 — A3: o certificado ganhou uma frase musical original de quatro notas sintetizadas no barramento Master. A suíte de 53 scripts chegou ao último PASS antes da adição sonora. Depois dela, o teste do diário e certificado passou e a release foi reexportada. Escuta e usabilidade continuam pendentes.
