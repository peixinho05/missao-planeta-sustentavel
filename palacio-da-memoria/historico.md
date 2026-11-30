# Histórico

## 2026-11-27 — Exportação e medição inicial A5

- Consultada a página oficial Godot 4.7.2; acesso inicial de terminal ao download falhou por resolução DNS na sandbox. A execução autorizada fora da sandbox iniciou o download dos modelos oficiais; a conexão foi interrompida e retomada com sucesso. Extraídos apenas os modelos Windows e versão para `.tools/godot/editor_data/export_templates/4.7.2.stable`.
- Criado `game/export_presets.cfg`; exportação release gerou `.tools/build-a5/EcoVille.exe` e `EcoVille.pck` com código zero. Executável iniciou em perfis isolados headless e gráfico Compatibility, com encerramento automático e código zero. Não houve teste do fluxo do pacote nem offline; não são testes físicos com pessoas.
- Medida exploratória do projeto na cidade: 720 quadros em 5 s, média 144 FPS, 1280 × 720, RTX 4060. Possível limite da taxa da tela; não representa mínimo, missões ou computadores modestos. Atualizados `docs/instalacao.md` e `docs/validacao-a5.md`.

## 2026-11-27 — Início da A5

- Executada a suíte `tools/test.ps1`: 52 scripts headless, código zero, em perfil de dados isolado. Executados em janela 1280 × 720, também em perfil isolado, os testes simulados `test_s3_journey.gd`, `test_water_energy_sequence.gd` e `test_save_safety.gd`; os três retornaram código zero. O editor Godot 4.7.2 abriu o projeto em modo headless e retornou zero.
- Verificação micro cobriu partes de missões, interface e salvamento; macro incluiu sequência de água/energia, reciclagem com repetição, integração e regressão. Métodos de teste e eventos simulados não equivalem a teste físico, jornada única completa ou validação com pessoas. Não foram observadas falhas nesses comandos; nenhuma correção de código foi feita.
- Verificadas as pastas acessíveis de modelos de exportação e os arquivos do projeto: não foram encontrados modelos Windows ou preset. Não houve exportação, instalação de dependências, medição de desempenho, teste desconectado ou revisão pedagógica. Criado `docs/validacao-a5.md` e atualizada a lista mestra.

## 2026-11-27 — Preparação para encerramento da A4

- A pedido de conclusão, revisados critérios da lista mestra e documentação da coleta. Criado `docs/validacao-a4.md`, com resultados existentes, tarefas para revisão pedagógica e privacidade, teste físico com perfil fictício e critérios verificáveis de encerramento. Atualizados lista mestra e estado atual.
- Nenhuma revisão externa, participação de usuários ou decisão sobre contexto de coleta foi comprovada nesta sessão. A etapa permanece aberta; protocolo não equivale a aprovação. Alteração documental não muda código, interface ou dados. Os quatro links do protocolo e as três evidências pendentes foram verificados com PowerShell. Uma tentativa inicial de checagem com `python` falhou porque o executável do alias WindowsApps não pôde ser iniciado; a checagem equivalente com PowerShell passou.

## 2026-11-27 — A4: atividades educacionais opcionais

- Implementadas avaliações inicial/final de três perguntas e satisfação, acessíveis somente com coleta ativada, opcionais, com saída sem salvar e confirmação de envio. Dados persistidos são apenas pontuações agregadas e categoria de satisfação, sem respostas individuais ou texto livre; sem efeitos em pontos e missões. Inicial, final e satisfação têm condições de disponibilidade documentadas.
- O formato educacional passou à versão 3; testes cobrem leitura de formatos 1 e 2, preservação de sessões e bloqueio por leitores antigos. Implementado banco de perguntas preliminar e roteiro `docs/revisao-pedagogica-a4.md`; revisão humana ainda pendente.
- A suíte de 52 scripts headless terminou com código zero; os testes de avaliação também passaram com renderização gráfica e eventos simulados em 800 × 600, 1280 × 720 e 1600 × 900. Capturas de atividades e primeira pergunta em 1280 × 720 foram inspecionadas. Isso não substitui teste físico ou avaliação de usabilidade.
- Um teste de falha verificava o erro depois de uma leitura que o limpava; corrigida a ordem de captura da mensagem, e testes específicos repetidos com sucesso. A primeira tentativa de capturar telas usou caminho relativo incorreto e não gerou PNG; corrigido o caminho, nova execução gerou imagens inspecionadas. Aplicações de patch foram recusadas por contexto incorreto e reaplicadas após inspeção.
- Impactos micro: validação de respostas, saída sem envio, duplicação e falha de gravação testados. Macro: autorização, fluxo das três missões, exportação, compatibilidade e regressão cobertos por testes simulados; revisão pedagógica, privacidade independente e uso real permanecem pendentes.

## 2026-11-27 — Progresso e medalhas na coleta educacional

- A pedido do usuário, A4 foi ampliada para registrar, somente após confirmação, a quantidade de missões concluídas no início e no último estado observado e códigos das medalhas conquistadas durante a sessão. Conquistas anteriores não são atribuídas à sessão; treinos e alterações não salvas não geram conquistas.
- O aviso e a confirmação de coleta foram atualizados para incluir progresso atual e novas medalhas. A validação aceita apenas os seis códigos conhecidos e valores de zero a três; testes rejeitam texto arbitrário e duplicidades. Uma falha no registro educacional não impede a construção ou a partida.
- O formato educacional passou à versão 2 no início de uma nova sessão. Registros versão 1 continuam legíveis e são preservados; um leitor anterior bloqueia a versão 2 sem sobrescrevê-la. `save_store.gd` mantém versão 1 por padrão para progresso e preferências; apenas a coleta aceita versões 1 e 2. Testes cobrem leitura anterior sem gravação, atualização, versão futura e bloqueio por leitor antigo.
- Durante a implementação, uma inferência de tipo de variável causou erro de compilação e foi corrigida com declaração explícita. Depois, a leitura da versão anterior falhou porque números JSON foram lidos como ponto flutuante e a comparação de pertencimento era estrita; a checagem passou a comparar valores numericamente e os testes de salvamento anteriores foram repetidos.
- A suíte de 51 scripts terminou com código zero. A interface de autorização passou em três tamanhos de janela com eventos simulados; capturas em 1280 × 720 foram inspecionadas. Permanecem pendentes avaliações inicial/final, satisfação, revisão independente de privacidade, retenção e validação com pessoas.

## 2026-11-27 — Início da A4: dados educacionais locais

- A pedido do usuário, A4 começou com coleta por sessão desligada por padrão, confirmação explícita da pessoa responsável, identificador aleatório e registros agregados separados do progresso. São coletados inícios, conclusões, tentativas, acertos, erros, primeira tentativa observada, consultas aos tutoriais e tempo limitado nas três missões; treinos não contam como tentativas. Não há envio de dados pela rede.
- Criadas tela de controle, parada, exportação JSON e exclusão confirmada dos arquivos próprios na pasta educacional. A tela informa os tipos de dados e avisa que exportações nessa pasta também são excluídas; cópias externas permanecem sob responsabilidade de quem as criou. Falha na gravação desliga a coleta, exibe aviso e não bloqueia o progresso do jogo.
- Testes cobrem ausência de coleta antes da confirmação, cancelamento, sessão, erros e acertos, reentrada, repetição da coleta, duração observada, treino, falha de salvamento da partida e da coleta, recuperação, exportação, exclusão e limite de sessões. A suíte de 49 scripts terminou com código zero; a interface foi testada por eventos simulados em três tamanhos de janela e capturas em 1280 × 720 foram inspecionadas.
- Durante a implementação, a confirmação ficou mais larga que a janela e foi corrigida com texto quebrado em linhas. O teste detectou que reentrar na missão apagava o histórico de erros observados para cálculo da primeira tentativa; a contagem passou a reiniciar apenas após a conclusão. O filtro de exclusão inicialmente incluía nomes semelhantes aos arquivos do jogo; foi restringido aos formatos gerados, com teste para preservar arquivos não relacionados. Corrigidos também aviso omitido após recuperação, mensagem incompleta no limite e ausência de aviso durante falha de coleta. Comparação inicial de JSON precisou normalizar números lidos como ponto flutuante pelo Godot.
- A4 permanece em andamento. A confirmação é autodeclaração, não verifica idade nem autorizações; não há criptografia ou controle de acesso próprio. Avaliações inicial/final, satisfação, conquistas, progresso geral e revisão independente de privacidade ainda estão pendentes. O limite de duração e cuidados de retenção estão em `docs/dados-educacionais.md`.

## 2026-11-27 — Configurações iniciais da A3

- A pedido do usuário, A3 recebeu tela de configurações no menu principal e em Ajuda → Configurações na cidade. Há controle do volume geral, movimento reduzido e fundo escuro do painel. O controle de volume altera o barramento Master; não há música nem narração no jogo para demonstrar reprodução sonora.
- Preferências ficam em `user://settings.json`, separadas do progresso, usando validação, gravação segura e cópia anterior. Testes cobrem recarga, arquivo danificado, recuperação da cópia anterior, falha simulada, reversão e compatibilidade de configurações sem o campo de fundo escuro.
- Movimento reduzido elimina piscar, simplifica câmera e demonstrações e deixa veículos e policiais estáticos; um teste confirma que o relógio da cidade continua e que o movimento retorna ao desligar a opção. Os testes também verificam demos de reciclagem, água e energia e a navegação por Tab e setas.
- A primeira execução do teste falhou antes da implementação das preferências; durante a implementação intermediária, o teste não encontrou a propriedade da interface ainda não criada, corrigida em seguida. A suíte de 45 scripts terminou com código zero; o teste de configurações foi repetido com renderização e eventos simulados em janelas solicitadas de 800 × 600, 1280 × 720 e 1600 × 900. Captura em 1280 × 720 foi inspecionada.
- A3 não está concluída. Textos maiores, narração, sons, avaliação de contraste de toda a interface, outros indicadores e testes físicos e de usabilidade seguem pendentes; eventos simulados não demonstram conforto ou legibilidade para pessoas.

## 2026-11-27 — Início da A3: diário e conclusão simbólica

- A pedido do usuário, A3 começou em paralelo às validações pendentes de A1 e A2. A cidade recebeu um diário que apresenta as três missões como bloqueadas, em andamento ou concluídas, uma tela com seis medalhas e um certificado simbólico após completar as três missões. É possível continuar explorando.
- As medalhas e o certificado são calculados a partir do progresso existente, sem novos dados pessoais ou alteração do salvamento ao consultar. Uma ilustração local foi criada para o certificado; não há exportação ou impressão.
- Os testes cobrem certificado bloqueado e liberado, medalhas parciais, consulta sem alterações, retorno à cidade, recarga e acesso após energia. O fluxo gráfico com eventos simulados passou em janelas solicitadas de 800 × 600, 1280 × 720 e 1600 × 900. Capturas de cidade, medalhas e certificado foram inspecionadas. A suíte de 44 scripts terminou com código zero.
- Uma tentativa de aplicar um patch com duas operações no mesmo arquivo foi rejeitada; o patch foi reorganizado e aplicado em seguida. Antes da implementação, os testes também detectaram ausência de diário, estados de bloqueio e ilustração do certificado, e passaram após as mudanças.
- A3 permanece em andamento: faltam configurações, áudio e narração, indicadores adicionais, refinamento visual e validação com pessoas. As capturas e eventos simulados não comprovam usabilidade ou legibilidade em todos os equipamentos.

## 2026-11-27 — Revisão e avanço da A2

- O usuário pediu concluir A2. Volt recebeu contexto sobre o uso de combustíveis e energia solar; o painel solar já existente na cidade ganhou identificador para verificação direta.
- Adicionado teste integrado que compra o projeto na missão, verifica a presença da peça na cidade, avança um dia, verifica mudança dos indicadores fictícios e recupera o resultado. Testes adicionais cobrem escolha da sombra por teclado e saldo insuficiente.
- Os 43 scripts da suíte passaram. `test_energy_mission.gd` passou com renderização gráfica e eventos simulados em janelas solicitadas de 800 × 600, 1280 × 720 e 1600 × 900. Capturas da missão e do painel na cidade foram inspecionadas; em 800 × 600 o texto aparece pequeno.
- Tentativa de identificar voz local para narração: SAPI retornou `0x80045039`; `System.Speech` listou apenas voz `en-US`. Não foi criada narração em português. A2 permanece em andamento devido a arte provisória, revisão pedagógica, testes físicos, usabilidade e desempenho pendentes. Detalhes em `docs/validacao-a2.md`.

## 2026-11-27 — Início da A2: Energia do Futuro

- O usuário pediu avançar à A2. Foi iniciada uma versão jogável com Volt e quatro ações: apagar luz, desligar TV, usar luz natural e escolher um telhado ensolarado para um painel simulado. A opção de sombra orienta sem punir. Há demonstração animada, ação destacada e treino repetível sem alteração do progresso.
- Após quatro ações de água, a missão de energia aparece no menu de projetos. Suas ações e recompensa única de 20 EcoPoints são salvas; a oferta da ampliação solar usa o projeto existente por 20 pontos, respeita instalações anteriores e reverte em falha de gravação. O projeto anterior continua acessível sem depender da missão.
- O campo opcional de progresso mantém leitura de salvamentos anteriores. A cena informa para não mexer em fios, tomadas ou instalações reais. A lógica diferencia economia de consumo e geração renovável; indicadores de geração do projeto avançam com os dias.
- A suíte de 42 scripts terminou com código zero. Testes simularam clique, Tab/Enter, erro de posição, treino, animação, falhas, recompensa, projeto anterior, sequência água → energia e recarga. Capturas da missão e menu em 1280 × 720 foram inspecionadas. A2 continua aberta: arte provisória, narração, revisão pedagógica e testes físicos e com pessoas estão pendentes.

## 2026-11-27 — Continuação da missão de água

- A pedido do usuário, A1 recebeu demonstração animada do fechamento de torneira, orientação visual para uma primeira ação e prática independente. O tutorial pode ser repetido em treino isolado que não salva ações nem gera recompensas; o progresso original é retomado ao sair.
- A conclusão oferece instalação da cisterna por 20 EcoPoints, utilizando o projeto de captação existente. Instalações anteriores são reconhecidas, e falhas de salvamento e falta de saldo não instalam nem cobram. A construção recebeu nome e tampa provisória para identificação e visualização.
- O aviso de vazamento informa que uma pessoa adulta realiza o conserto na simulação; a água deixa de aparecer na ilustração após a ação. A orientação informa que água da chuva sem tratamento adequado não deve ser usada para beber ou cozinhar.
- Os novos testes verificam animação, prática, persistência, aquisição da cisterna, instalação anterior, duplicidade, saldo insuficiente e falha simulada. A suíte de 40 scripts terminou com código zero após a correção do vazamento. Foram inspecionadas capturas da casa, orientação, demonstração e oferta da cisterna em 1280 × 720. Narração, refinamento, revisão pedagógica e testes com pessoas e outras resoluções seguem pendentes.

## 2026-11-27 — Início de Cada Gota Conta

- O usuário pediu avançar às próximas etapas; A1 foi iniciada em paralelo, sem marcar S1, S2 ou S3 como concluídas. A missão é acessível pela casa após a primeira coleta.
- Criadas quatro ações em uma casa ilustrada com Gota provisória: fechar torneira, encerrar banho, usar vassoura e avisar uma pessoa adulta sobre vazamento. Clicar nas ilustrações ou botões realiza ações; o teclado dispõe de Tab/Enter. Feedback, estado e recompensa única de 20 EcoPoints foram adicionados, assim como redução fictícia de até cinco pontos de desperdício na cidade.
- O campo opcional de progresso da água mantém compatibilidade de leitura de salvamentos sem o campo. A última ação, recompensa e mudança do indicador são gravadas juntas e revertidas se a gravação falhar. Testes cobrem sucesso, repetição de ação, falha simulada, limite inferior do indicador e recarga.
- Durante o desenvolvimento, um teste de interface foi corrigido para aguardar a disposição dos controles. A navegação Tab entre camadas precisou de ligações explícitas; o indicador abaixo de 25 inicialmente subia em vez de permanecer igual, e foi corrigido. A inspeção de alvos identificou sobreposição com a lixeira no zoom 34 da coleta; o afastamento máximo nela foi limitado a 30.
- A suíte sequencial de 39 scripts terminou com código zero em perfil isolado, e uma captura gráfica da casa foi inspecionada. Persistem ausência de tutorial completo e cisterna vinculada, arte provisória e falta de teste humano e em outras resoluções.

## 2026-11-27 — Exploração da coleta e itens por dia

- Identificados na imagem do usuário os tocos provisórios usados pela simulação de cobertura florestal. O usuário pediu movimento do mapa durante a coleta e distribuição variável dos itens conforme o dia.
- Foram adicionados os mesmos controles da cidade à exploração da coleta e preservado o enquadramento ao entrar e sair da lixeira. A navegação é desativada na seleção de coletores e nos diálogos.
- Resíduos e retalhos receberam distribuição pseudoaleatória reproduzível por dia, usando posições predefinidas, sem mudar categorias ou identificadores de progresso. O mapa da cidade acompanha o dia. Retalhos usam três de seis pontos; distribuições podem se repetir.
- Testes primeiro detectaram ausência de movimento, ausência de variação e sobreposição entre retalho e outro alvo; após correções, o teste integrado passou com eventos simulados, recarga e verificação de posições. A primeira tentativa desse teste usou configuração de salvamento inconsistente; foi isolada e corrigida antes de confirmar os resultados.
- Uma captura gráfica foi inspecionada para conferir a interface da coleta. Não equivale a teste físico nem comprova todas as combinações de posições e resoluções.
- Após as alterações, os 38 scripts da suíte `tools/test.ps1` passaram em execução sequencial com perfil isolado.

## 2026-11-27 — Recic, escolha de coletor e árvores

- O usuário relatou que Recic não funcionava, que a primeira lixeira aparecia marcada e que uma árvore atravessava o centro de coleta.
- Verificou-se que Recic apenas alterava uma mensagem do painel e que sua área de clique não cobria bem o corpo; foi criada uma conversa visível e ampliada a área de interação. A causa exata da experiência relatada pelo usuário não foi confirmada.
- O primeiro coletor recebia foco automaticamente e o tutorial destacava a resposta. Ambos os comportamentos foram removidos; a escolha por Tab/Enter continua disponível. Testes novos falharam antes das correções e passaram depois.
- As árvores foram reposicionadas. Um teste verifica interseção com centro, delegacia e melhorias selecionadas; uma captura gráfica do centro construído foi inspecionada.
- Os 37 scripts de `tools/test.ps1` passaram em execução sequencial, incluindo jornada, arraste, persistência e acessibilidade por eventos simulados. Uma tentativa de executar testes simultaneamente compartilhou dados e produziu falha espúria; testes foram repetidos sequencialmente. Uma execução via wrapper registrou todos os resultados positivos, mas atingiu o tempo limite de encerramento; a execução direta posterior terminou com código zero.
- Pendente: validação das alterações com uma pessoa e inspeção visual mais ampla de outras posições e combinações da cidade. A janela já aberta precisa ser reiniciada para carregar o novo código.

## 2026-11-25 — Criação da memória

- O usuário solicitou um palácio de memória para registrar o que for feito, decidido, errado, corrigido e implementado no projeto.
- A inspeção inicial encontrou apenas o diretório Git e nenhum commit.
- Foram criados o mapa da memória, o estado atual, o histórico, o registro de decisões, o registro de problemas e as instruções em `AGENTS.md`.

## 2026-11-25 — Fundação de Missão Planeta Sustentável

- Lido o texto integral do GDD v1.0, incluindo tabelas e cabeçalho/rodapé; não há imagens incorporadas no documento. O PDF de ideias foi extraído em texto; páginas sem texto podem conter elementos visuais não inspecionados.
- Criados projeto Godot, cena e scripts iniciais de mapa provisório, tutorial, reciclagem, recompensa, construção e progresso JSON; comportamento ainda não executado no Godot.
- Criadas documentação de requisitos, arquitetura, mecânicas, backlog, instalação, assets, decisões e contribuição.
- Blender 5.2.1 executou o script de geração de cinco modelos e salvou `.blend` e cinco GLBs. Uma verificação Python conferiu cabeçalho GLB v2, tamanho, presença de cenas e malhas e existência do `.blend`; a importação no Godot não foi testada.
- Teste de estado foi escrito antes da implementação, mas sua execução inicial e final ficou bloqueada pela ausência de Godot. Não houve ciclo TDD vermelho/verde comprovado.
- Falha inicial de extração do GDD por codificação do terminal foi resolvida com saída UTF-8; extração completa subsequentemente realizada.

## 2026-11-25 — Validação inicial no Godot e integração dos modelos

- Obtido Godot oficial portátil 4.7.2 em `.tools/godot/`, pasta ignorada pelo Git. A tentativa inicial de download na sandbox falhou por resolução de nome; o download autorizado fora da sandbox foi concluído.
- Godot importou os cinco GLB. A cidade passou a instanciar os cinco modelos em nós envoltórios; o teste automatizado confirma presença, não aparência, escala ou interação gráfica.
- Criados testes headless de estado/recuperação, fluxo de reciclagem (erro, seis categorias, recompensa, construção e repetição) e presença de assets, além de `tools/test.ps1` para execução com dados isolados. Os três passaram; uma inicialização headless de cinco quadros também terminou sem erros.
- Os testes exercitam métodos diretamente e não substituem teste de mouse/teclado, renderização ou usabilidade. A fase 2 e o vertical slice permanecem incompletos.

## 2026-11-25 — Regra de validação e impacto

- Por solicitação do usuário, `AGENTS.md` passou a exigir testes e validação das mudanças, avaliação dos impactos micro e macro, investigação e correção de erros no escopo autorizado, nova verificação e registro de resultados e limitações.
- Conferidos o texto das instruções e os registros da memória; esta alteração é documental e não modifica o jogo.

## 2026-11-25 — Tier list de etapas

- Criada `docs/tierlist-etapas.md`, organizando fundação, protótipo, reciclagem, MVP, validação escolar e expansão por prioridade, dependências, status e critérios de conclusão.
- Atualizados os atalhos no README, backlog e Palácio da Memória. Alteração documental; nenhuma funcionalidade do jogo foi alterada.

## 2026-11-25 — Lista mestra de desenvolvimento

- Criada `docs/lista-mestra.md` a pedido do usuário, detalhando etapas S, A e B, tarefas, situação atual e validações; adicionados atalhos à tier list e à memória. Nenhuma funcionalidade do jogo foi alterada.

## 2026-11-25 — Inspeção gráfica da S1

- O jogo iniciou com Godot 4.7.2 e OpenGL Compatibility na GPU NVIDIA desta estação. Capturas da cidade nos estados inicial e com centro construído foram geradas; não é teste de hardware escolar.
- Captura revelou modelos cinza e sombras pretas. Inspeção dos GLB mostrou cor cinza padrão em todos os materiais; o gerador agora define a cor no Principled BSDF. Adicionada iluminação ambiente; reexportação, reimportação, teste de materiais e nova captura confirmaram cores e faces visíveis. Cinco GLBs anteriores e `.blend` foram copiados para `.tools/backup_materials`.
- Os três testes headless existentes e o teste de materiais passaram. A ferramenta de controle não conseguiu recuperar a janela; uma tentativa de injetar teclado no processo sem foco não demonstrou interação, portanto controles reais continuam pendentes. O painel sobrepõe parte da cidade e requer revisão na S2.

## 2026-11-25 — Mudança de foco

- O usuário orientou a deixar de focar na escola e priorizar um jogo educativo e democrático. Atualizados lista mestra, tier list, requisitos, backlog, README e estado atual; registros anteriores foram preservados como histórico. Nenhum código do jogo foi alterado.

## 2026-11-25 — Testes de entrada e foco na S1

- Criado `game/tests/test_input.gd`: eventos simulados no viewport percorrem menu, tutorial, resposta errada, seis resíduos e construção; testam também foco inicial, Tab e Enter no menu e limites de controles após os cliques.
- O teste revelou ausência de foco inicial. A interface passou a focar o primeiro botão de cada tela. Nas mudanças rápidas de tela, chamadas adiadas tentavam focar botões removidos; adicionado teste de presença na árvore antes de focar.
- `tools/test.ps1` executou quatro testes headless sem erros, incluindo entrada simulada; o teste de materiais passou. Captura gráfica do menu mostrou o botão inicial destacado. Eventos simulados não comprovam funcionamento físico, usabilidade, outras resoluções nem desempenho em máquinas modestas.

## 2026-11-25 — Abertura do jogo para o usuário

- A pedido do usuário, iniciado o protótipo Godot com renderizador OpenGL Compatibility fora da sandbox; a inicialização não apresentou erro de acesso a `user://`. Não foi confirmada a interação do usuário nem o salvamento de uma partida.
- Uma tentativa dentro da sandbox apresentou erro de acesso ao diretório de dados; foi encerrada antes da nova inicialização.

## 2026-11-25 — Resíduos e coletores interativos no mapa

- Usuário solicitou procurar e clicar nos resíduos da cidade, aproximar a câmera e escolher uma lixeira no cenário. Implementado `recycling_map.gd`, com seis objetos provisórios, cinco coletores, alvos projetados, zoom animado e seleção por mouse/teclado; substituído o tutorial anterior em caixas por dicas contextuais.
- Cinco testes headless passaram, incluindo clique em cada objeto/coletor, erro sem avanço, construção, recompensa única, aproximação e teclado. Teste de entrada também passou com argumentos de resolução 1024×768 e 1280×720. Capturas gráficas inspecionadas confirmaram visualização dos coletores; interação física, usabilidade, tutorial guiado completo e arte final permanecem pendentes.

## 2026-11-25 — Abertura da versão com coleta no mapa

- A pedido do usuário, iniciada a versão atualizada do jogo em Godot com OpenGL Compatibility para teste interativo. A interação e o salvamento pelo usuário ainda não foram observados.

## 2026-11-25 — Inventário de coleta e missão paralela

- Implementados capacidade inicial de dois, procura da lixeira no mapa, seleção do item e coletor, e missão de três retalhos para desbloquear sacola reutilizável de capacidade cinco. Inventário, progresso da missão e melhoria são salvos localmente.
- O teste inicial constatou ausência de inventário; depois, testes verificaram limites de 2 e 5, retalho repetido, erro sem perda do item, retomada, salvamento anterior, teclado, recompensa única e fluxo por cliques simulados. Seis testes headless passaram; capturas gráficas dos estados de mapa, missão e lixeira foram inspecionadas.
- A revisão de teclado detectou perda de foco ao recolher um resíduo; após correção, o teste percorreu coleta, lixeira e descarte por Enter. Ainda faltam testes físicos, acessibilidade com usuários e tratamento robusto de falhas de gravação.

## 2026-11-25 — Abertura para teste do inventário

- A pedido do usuário, iniciada a versão com inventário e missão da sacola para teste interativo. Não foram observadas as ações do usuário nem o salvamento realizado por ele.

## 2026-11-25 — Inventário de três e sacola de seis

- Atualizados limites e validação de salvamento para três itens iniciais e seis após a sacola. Retalhos ficam disponíveis desde o início e são trocados no marcador da missão, sem concessão automática ao encontrar o terceiro.
- Testes verificaram coleta antes da missão, rejeição de troca incompleta, retomada antes da troca, remoção dos retalhos na troca, limites, salvamento com seis itens, compatibilidade com progresso anterior, erro sem perda de item, teclado e fluxo completo. Seis testes headless passaram; capturas a 1280 × 720 mostraram retalhos no mapa e a interface com seis itens. Testes físicos e usabilidade permanecem pendentes.

## 2026-11-25 — Abertura da versão com troca da sacola

- A pedido do usuário, iniciada a versão com inventário de três espaços e troca dos retalhos por uma sacola de seis espaços. A interação e o salvamento pelo usuário não foram observados.

## 2026-11-25 — Centro de coleta funcional

- Por escolha do usuário, implementados estoque de materiais, acesso ao centro pelo mapa ou menu, duas melhorias visíveis e permanentes e regras de custo e duplicidade. As categorias e melhorias são gravadas em campos opcionais, compatíveis com progresso anterior.
- Sete testes headless passaram, incluindo separação por cliques, acesso ao centro, custos, falta de material, repetição, duplicidade, progresso anterior e restauração. Capturas gráficas foram inspecionadas; uma jardineira inicialmente encoberta foi reposicionada.
- Na captura inicial, chamadas adiadas de foco para controles já liberados causaram erros; aceitar o objeto como Variant permite verificar sua validade antes de usar. Nova captura e testes terminaram sem os erros. Controles físicos e usabilidade continuam pendentes.

## 2026-11-25 — Simulação de poluição, transporte, energia e água

- Implementados `city_simulation.gd`, indicadores por fonte, carros provisórios em movimento, cinco projetos e evolução diária automática ou manual. Projetos e indicadores são persistidos em campo opcional compatível com progresso anterior; os índices são fictícios.
- Nove testes headless passaram, incluindo efeitos por fonte, limites, salvamento, rejeição de dados inválidos, ativação por cliques simulados, movimento dos carros, mudança visual, pausa nos menus e avanço automático. A regressão da reciclagem e do centro também passou. Testes com `--resolution 1024x768` foram executados para projetos e coleta; capturas gráficas em 1280 × 720 foram inspecionadas.
- Projetos são gratuitos e os modelos, provisórios. Missões completas de água e energia, validação pedagógica, controles físicos e desempenho em computadores modestos permanecem pendentes.

## 2026-11-25 — Delegacia e floresta

- Implementados floresta e delegacia no mapa, policiais provisórios em movimento, três melhorias com custos de materiais, indicador de cobertura e mudança diária de acordo com o nível. Os campos novos são opcionais para salvar progresso anterior.
- Os testes verificaram perda e recuperação da floresta, quatro níveis, custos, limites, incompatibilidades, progresso anterior, movimento, cliques no mapa, troca de materiais e mudanças visuais. A primeira simulação de falha de gravação revelou evolução sem persistência; a operação passou a reverter nível e materiais quando a gravação retorna falha.
- Capturas gráficas em 1280 × 720 foram inspecionadas; as patrulhas foram reposicionadas para não ficarem atrás do painel. Testes físicos, validação de usabilidade e desempenho em máquinas modestas seguem pendentes.

## 2026-11-25 — Mapa ampliado e navegação

- Ampliado o terreno, prolongados rua e rio e adicionados casas, ponte, praça e espaço para a floresta. Implementados movimento e zoom da câmera e retorno da visão anterior ao sair da missão.
- O teste inicial constatou ausência de navegação. Outra verificação e capturas revelaram que marcadores projetados podiam sobrepor o painel ao mover a câmera; passaram a ser ocultados nessa condição, com acesso mantido pelos botões.
- Doze testes headless passaram, incluindo teclado, roda, arraste direito, limites de movimento e zoom, clique no painel após mover, coleta e retorno, bem como regressões das missões, simulação e delegacia. Os testes do mapa e da delegacia também passaram com argumento `--resolution 1024x768`; capturas gráficas em 1280 × 720 foram inspecionadas. Uso com controles físicos e desempenho em computadores modestos ainda precisam de avaliação.

## 2026-11-25 — Economia baseada na coleta

- Implementados EcoPoints, recompensa de 50 na primeira coleta e 30 nas repetições, custos de projetos e delegacia, mensagens de saldo insuficiente e destaque da coleta na cidade. O campo de saldo anterior permanece compatível.
- Treze testes headless passaram, incluindo coleta completa e repetida, compra com os pontos, saldo insuficiente, duplicidade, salvamentos anteriores e reversão em memória quando o salvamento retorna erro. Capturas gráficas foram inspecionadas; testes físicos e balanceamento com usuários permanecem pendentes.
- O primeiro teste integrado de compra falhou porque herdava um projeto ativado de outro teste; corrigida a preparação para usar simulação nova, e a suíte passou. O salvamento verifica erro após flush, mas ainda não é atômico.

## 2026-11-25 — Abertura da versão com EcoPoints

- A pedido do usuário, iniciada a versão com coleta recorrente e EcoPoints para teste interativo. A interação e o salvamento pelo usuário não foram observados.

## 2026-11-25 — Segurança do progresso e orientação da coleta

- Seguindo a ordem solicitada, criada gravação temporária com cópia anterior, validação, preservação de arquivo danificado, recuperação, bloqueio de versão desconhecida e detecção de mudança externa. O jogo apresenta aviso de recuperação ou erro. Essa detecção não é trava entre processos e não garante durabilidade em queda de energia.
- O teste de falha de gravação revelou que uma melhoria consumia recursos e o avanço de dia permanecia em memória; ambos agora revertem a operação. Teste antigo de centro foi corrigido para criar estado válido. A manipulação de arquivo inválido na simulação foi substituída pelos testes de recuperação específicos.
- Criada orientação inicial de reciclagem: destaque pulsante do próximo alvo, instruções por ação, explicação de erro existente, prática independente e repetição. O controlador ainda é específico da reciclagem.
- Dezessete scripts de teste headless passaram com `tools/test.ps1`, incluindo recuperação, conflito sequencial, erro de gravação, aviso na interface, tutorial e regressões. A suíte usa perfil isolado. Não foram realizados testes com dispositivos físicos, quedas de energia ou gravações simultâneas reais nesta etapa.
- Uma tentativa de edição via `python` falhou por indisponibilidade do executável da estação; a alteração foi feita por patch. O teste inicial do tutorial apontou o arquivo ainda inexistente, antes de sua implementação; após implementação, passou.

## 2026-11-26 — Demonstração inicial da reciclagem

- Retomada a ordem de trabalho pelo tutorial: o botão Ver demonstração abre exemplo animado de garrafa PET e coletor de plástico. É opcional, repetível e não altera inventário ou progresso; a animação para ao fechar a janela.
- Os testes foram escritos antes da implementação e reproduziram ausência da demonstração, dimensão excessiva da janela e animação que continuava após ocultá-la; os problemas foram corrigidos e os testes passaram.
- Executados 19 scripts headless via `tools/test.ps1`, com retorno zero. A demonstração e o inventário de seis itens passaram também em execução headless com `--resolution 1024x768`; isso não equivale a verificar a interface física nessa resolução. Captura gráfica em 1280 × 720 foi inspecionada depois da correção da janela.
- Uma execução concorrente de captura e suíte imprimiu os resultados PASS mas os processos não retornaram de imediato; foram interrompidos e a suíte repetida sequencialmente, com retorno zero. Tentativa de consulta de processos via CIM falhou por indisponibilidade de acesso. O motivo da espera não foi determinado.
- Impactos: demonstração não muda estado da missão; regressões de coleta, inventário, salvamento e economia passaram. A apresentação usa rótulos provisórios, não mostra todas as etapas e não possui narração. Controles físicos, avaliação de usabilidade e desempenho em equipamentos modestos permanecem pendentes.

## 2026-11-26 — Verificação da fundação

- Revisados critérios de S1, premissas, inventário e instalação. Criado `docs/premissas-e-validacao.md` com direção para públicos diversos, acessibilidade, hipóteses de equipamentos e pendências; a faixa de hardware não é requisito mínimo comprovado.
- Aberto Godot com dados isolados em `.tools/testdata`. Por automação de interface foram acionados entrada na cidade, tecla D, roda de zoom, seleção de jornal e descarte em papel; as mudanças foram observadas na janela. Isso não prova uso por pessoa ou fluxo integral; rede não foi desconectada.
- Criada e inspecionada captura dos cinco GLB em escalas de apresentação independentes. `test_foundation_dimensions.gd` verificou dimensões e bases: casa 3,2 × 2,245 × 2,2; rua 4 × 0,1 × 2; árvore 1,5 × 2,4 × 1,5; PET 0,26 × 0,64 × 0,26; lixeira 0,68 × 1,08 × 0,68 (largura × altura × profundidade, em unidades). Corrigida dimensão da casa no inventário.
- A pesquisa textual por chamadas de rede nos scripts e cena não encontrou correspondências, mas não constitui teste offline. Vinte scripts automatizados passaram via `tools/test.ps1`, código zero. Os testes de interface da fundação foram automatizados, não físicos; desempenho em GPU integrada não foi medido.
- A consulta ao arquivo anunciado da skill de uso do computador falhou porque o caminho listado não existia; a ferramenta disponível de controle de interface foi usada com sua própria documentação. Nenhuma limitação de acesso à memória ocorreu. S1 permanece em andamento até teste físico e execução sem internet serem verificados.

## 2026-11-26 — Praça interativa no mapa

- Por solicitação do usuário, avançado S2 enquanto os testes físicos e offline de S1 seguem pendentes. Criada praça provisória com marcador no mapa que abre a missão de coleta, preservando a entrada por botão no painel e o progresso existente.
- O teste novo primeiro falhou pela ausência do ponto no mapa e passou após implementação. Verifica entrada por clique simulado, retorno, ausência de alteração inicial no inventário, acesso alternativo e não sobreposição com painel e marcadores em posições e zooms amostrados. Também passou com argumento `--resolution 1024x768` em modo headless.
- Inspecionadas capturas gráficas em 1280 × 720 antes e depois do centro; a entrada pela praça foi acionada por automação em uma janela com dados isolados. O teste não prova interação física ou usabilidade com pessoas. A suíte de 21 scripts passou, com código zero, executada com saída em `.tools/latest-test.log`.
- Uma primeira execução da suíte exibiu todos os PASS, porém a sessão não retornou após espera e foi interrompida; a repetição com saída em arquivo terminou com código zero. Causa da espera não foi determinada. A documentação de arquitetura foi atualizada para refletir o armazenamento implementado.

## 2026-11-26 — Casa e estação de energia no mapa

- Continuado S2 com dois destinos provisórios: a casa apresenta orientações sobre água, indicador fictício e acesso aos projetos existentes; a estação de energia abre a lista de projetos, incluindo a rede solar. Visitas não alteram o progresso e não substituem as missões completas de água e energia.
- O teste inicial confirmou ausência dos destinos. Outro teste mostrou que Tab não alcançava os marcadores em outra camada de interface; definida ordem de foco entre painel, praça, casa e energia. A verificação após correção alcançou os destinos com Tab, abriu um deles com Enter e retornou ao painel após mover a câmera.
- O teste também percorreu posições e zooms amostrados verificando sobreposições, clicou na casa e estação, acessou projetos e verificou saldo e simulação. A suíte completa de 22 scripts passou com código zero; o teste dos destinos também passou em modo headless com `--resolution 1024x768`.
- Capturas em 1280 × 720 foram inspecionadas. Em janela gráfica com perfil isolado, automação clicou na casa, voltou e abriu a estação. Controles físicos, usabilidade por pessoas, funcionamento offline e desempenho em equipamento modesto continuam pendentes. Atualizados lista mestra, arquitetura, mecânicas e instalação.

## 2026-11-26 — Recuperação de falhas na coleta

- Reproduzida falha de gravação com caminho para pasta inexistente em perfil isolado: antes, coletar um item alterava inventário, mapa e tutorial apesar da falha. Coleta, separação parcial, recolhimento de retalho e troca pela sacola foram alterados para reverter suas mudanças em memória e permitir nova tentativa quando a gravação retorna erro.
- O descarte correto não emite sinal de mudança de materiais antes de ser salvo. O teste verificou ausência de sinal no erro e emissão após sucesso, além da reversão da última separação e da recompensa e persistência após nova tentativa. Não foram simulados disco cheio, falta de energia ou gravações concorrentes simultâneas.
- Teste dedicado passou e a suíte completa de 23 scripts passou com código zero. Captura gráfica inspecionada mostrou inventário vazio, resíduo ainda no mapa e aviso após falha no salvamento. Testes com uma pessoa e desempenho em computador modesto continuam pendentes.
- Atualizados arquitetura, mecânicas e instalação. A antiga anotação sobre coleta permanecer apenas em memória após falha foi substituída no estado atual; o registro histórico anterior foi preservado.

## 2026-11-26 — Introdução narrativa inicial

- Acrescentada ao menu uma introdução opcional de três falas de Eco e Recic, com próximo, anterior, pular, retorno ao menu e entrada na cidade. A opção direta de explorar e a ajuda foram preservadas; a história não salva dados e pode ser repetida.
- O teste inicial falhou porque a entrada da história não existia. Após implementação, teste por eventos simulados verificou teclado, avanço, retorno, pulo, repetição, entrada na cidade e preservação do estado; também passou em modo headless com `--resolution 1024x768`. A suíte de 24 scripts passou com código zero.
- Capturas gráficas 1280 × 720 de Eco e Recic foram inspecionadas. As falas são textuais: personagens visuais, narração, controlador genérico e testes com pessoas permanecem pendentes. S1 e S2 continuam em andamento.

## 2026-11-26 — Componentes de tutorial, diálogo e retratos provisórios

- Iniciado trabalho para concluir S2. Separado `tutorial_engine.gd`, que valida etapas e transições configuráveis; a reciclagem fornece sua própria definição e mantém a interface anterior. Um tutorial alternativo fictício no teste confirmou navegação, retorno, repetição e rejeição de configuração inválida. Destaques e demonstração continuam ligados à interface da missão.
- Criado `dialogue_sequence.gd` com validação e navegação de falas; a introdução passou a utilizá-lo sem mudança no fluxo ou progresso. Adicionados retratos 2D provisórios desenhados por código para Eco e Recic, com identificação textual. Não são modelos definitivos nem possuem narração.
- Testes foram escritos antes das implementações e falharam por ausência dos componentes e retratos; passaram após as mudanças. Vinte e seis scripts passaram na suíte com código zero em execução sequencial. O teste de introdução também passou com argumento `--resolution 1024x768` em modo headless. Capturas gráficas 1280 × 720 da introdução e demonstração foram inspecionadas; uso físico, offline e desempenho em computador modesto permanecem pendentes.
- Uma tentativa inicial de patch falhou por incluir operações duplicadas no mesmo arquivo; aplicado em seguida como atualização única. Uma execução anterior da suíte imprimiu todos os PASS e a confirmação do comando, mas a sessão não encerrou e foi interrompida; a repetição sequencial terminou com código zero. Causa da espera não determinada.
- S2 não foi marcado como concluído: sistema de tutorial completo, personagens definitivos, validação com pessoas, execução offline e desempenho ainda não possuem evidência suficiente.

## 2026-11-26 — S3: cidade reage à primeira coleta

- A pedido do usuário, S3 avançou em paralelo às verificações pendentes de S1 e S2. Na cidade, a primeira rodada mostra seis resíduos provisórios nas posições da missão; recolhidos ou separados deixam de aparecer quando o jogador volta. Limpeza fictícia sobe 10 pontos por item separado, de 20 a 80 na conclusão; a cidade permanece limpa e rodadas repetidas permanecem disponíveis.
- Teste escrito antes da mudança falhou por ausência da transformação. Depois, verificou situação inicial, coleta parcial, separação, recuperação de arquivo, conclusão com 50 EcoPoints, limpeza persistente e início de rodada repetida. Suíte de 27 scripts passou com código zero, incluindo economia, foco e falhas de gravação.
- Capturas gráficas em 1280 × 720 antes e durante a coleta foram inspecionadas. Os objetos da vista geral são pequenos e usam seis cópias de garrafa PET provisória, portanto distinção e legibilidade precisam de refinamento; os objetos da missão têm formas distintas. Testes com pessoas e desempenho em equipamento modesto não foram feitos.
- Duas execuções da suíte imprimiram sucesso mas suas sessões de comando não terminaram em tempo observado e foram interrompidas; uma terceira com saída explícita retornou código zero. Causa da espera não determinada. Uma tentativa de atualização da documentação falhou por contexto desatualizado e foi reaplicada com sucesso.

## 2026-11-26 — Avanço integrado do S3

- Implementados arrastar item do inventário para coletor e alternativas existentes de clique/teclado; a mesma regra valida categoria e salva o descarte. Teste com eventos de mouse simulados verificou descarte correto, erro, soltura fora, dado inválido, sessão diferente e falha de gravação, incluindo recarga do resultado salvo.
- Adicionado Recic provisório interativo no mapa, com orientação para reduzir e reutilizar. Foram criadas formas compartilhadas de resíduos para cidade e missão; o PET usa o GLB existente. Os cinco coletores receberam símbolos provisórios, além de nome e cor. Foram adicionadas orientações curtas por material e mantida a orientação do último item no resultado.
- Teste inicial encontrou sobreposição entre o alvo de Recic e outro objeto; Recic foi reposicionado e o teste de geometria passou na vista verificada. Outro teste mostrou que Tab não alcançava Recic e depois que o painel não era alcançado; criada cadeia de foco entre alvos visíveis e painel. Testes posteriores passaram. Validação com pessoas e tecnologias assistivas continua pendente.
- Um teste verificou que o centro dizia faltar materiais quando a gravação falhava; agora diferencia falha de salvamento e preserva recursos para nova tentativa. Uma primeira versão do teste das formas falhou ao compilar por inferência de tipo; corrigida antes de reproduzir a ausência das formas distintas.
- Criado teste integrado que percorre introdução, praça, Recic, coleta, três retalhos, sacola, erro e acerto, recompensa, centro, jardineira, recriação da cena e recarga, repetição e compra de campanha; passou com eventos simulados e perfil isolado. Os 34 scripts da suíte passaram com código zero. Cinco testes focados também passaram em modo headless com argumento `--resolution 1024x768`. Capturas gráficas em 1280 × 720 dos resíduos, Recic e coletores foram inspecionadas.
- Uma tentativa de automação da janela real não prosseguiu porque a janela de teste estava minimizada e a ferramenta não a restaurou; a sessão de teste isolada foi encerrada. Isso não substitui teste por uma pessoa. Execuções iniciais da suíte imprimiram sucesso mas não encerraram a sessão observada; a suíte foi repetida como processo filho aguardado e terminou com código zero. Causa da espera não foi determinada.
- S3 continua em andamento: faltam avaliação com pessoas, revisão pedagógica e regras locais, personagens e arte definitivos, narração/celebração sonora, métricas educacionais autorizadas e validação offline e em computadores modestos. S1/S2 seguem abertos para suas próprias pendências.

## 2026-11-26 — Validação da coleta em janela

- Em perfil isolado, a automação de interface percorreu história e entrada, Recic, descarte errado e correto por arraste, três retalhos, sacola, seis resíduos, primeira recompensa de 50, centro e jardineira. A janela foi fechada e o processo aberto novamente com o mesmo perfil; saldo, centro, jardineira e sacola permaneceram. A coleta repetida concedeu 30 e a compra da campanha deixou saldo 10.
- Antes do ajuste abaixo, a suíte de 34 scripts terminou com código zero. Foi observada a frase “Casca de banana guardado” e adotada formulação neutra. Após a mudança, os quatro testes focados de jornada, entrada, arraste e falha de gravação terminaram com código zero; captura de coletores foi inspecionada. A suíte completa posterior exibiu resultados PASS, mas o processo não terminou em 45 segundos e foi interrompido; não há código de saída de sucesso dessa execução completa.
- Criado `docs/validacao-s3.md` com evidências e limitações. A automação não equivale a teste com pessoa; testes offline, desempenho em computador modesto, revisão pedagógica e arte final continuam pendentes. Uma nova partida com perfil de teste foi aberta para o usuário experimentar; a partida normal não foi usada.

## 2026-11-26 — Reabertura para validação pelo usuário

- A pedido do usuário, reaberto o jogo usando o mesmo perfil isolado de validação disponibilizado anteriormente. A janela e o menu inicial foram observados; a jogabilidade nesta sessão ainda não foi acompanhada. A partida habitual permanece separada.

- 2026-11-27 — S2/S3 e A1–A5. Implementada leitura sob demanda dos textos visíveis do painel com F2 e voz portuguesa do sistema. A suíte percorreu os 52 scripts e chegou ao último PASS. Pacote Windows reexportado. Cliques simulados na janela do executável abriram a cidade e a praça e recolheram um resíduo. O JSON do perfil isolado registrou recycling_inventory=[0]. ZIP de teste contém EXE, PCK e guia em português. Faltam escuta por pessoa, jornada integral no pacote, teste desconectado, outros equipamentos e revisões pedagógicas.

- 2026-11-27 — Teste do pacote Windows em perfil fictício novo, janela de 1280 × 720. A automação enviou cliques à janela, recolheu retalhos e seis resíduos, errou e corrigiu um descarte, passou por água e energia, abriu o certificado, voltou à cidade e construiu o centro. O JSON indicou sacola liberada, três missões concluídas, centro construído e saldo 40. Após reexportar com os indicadores, outro processo abriu o mesmo perfil, percorreu diário → indicadores → certificado → cidade e comprou a melhoria solar. O JSON confirmou solar_grid, centro e saldo 20. O teste de interface e as gravações são automatizados. Permanecem validações físicas, pedagógicas, offline e em outros computadores.

- 2026-11-27 — A3: o certificado ganhou uma frase musical original de quatro notas sintetizadas no barramento Master. A suíte de 53 scripts chegou ao último PASS antes da adição sonora. Depois dela, o teste do diário e certificado passou e a release foi reexportada. Escuta e usabilidade continuam pendentes.

2026-11-27 — B1 Cidade Verde em andamento. Diário abre o jardim de Flora com três canteiros ilustrados interativos, alternativa por botões, plantio e rega. A praça exibe as árvores, a biodiversidade aumenta e a conclusão concede 15 EcoPoints uma vez. Teste simulado cobriu ferramenta incorreta, clique no canteiro, conclusão, falha de gravação e recarga. Suíte de 54 scripts passou antes do ajuste final no desenho dos canteiros; teste focado repetido depois. Tela inicial inspecionada em janela solicitada de 800 × 600. Restam teste com pessoas e revisão pedagógica.

2026-11-28 — Nova arte de apresentação gerada no Blender: casa com telhado, porta e janelas, árvore facetada, rua sinalizada, garrafa e coletor. Fonte editável art_source/ecoville_presentation.blend. A floresta usa o GLB e a cidade ganhou corrimãos, vegetação ribeirinha, estação com painel e sombras. Captura real em apresentacao/EcoVille.png. O ZIP extraído iniciou em modo headless com código zero. Materiais e dimensões dos cinco GLB passaram. Medição exploratória em 1280 × 720 na RTX 4060: 720 quadros em 5 s. B2 acessível pelo diário com duas viagens curtas, caminhada ou bicicleta, orientação, ciclovia, menor índice fictício de poluição veicular e 15 EcoPoints uma vez. Teste verificou trajetos, erro, falha de gravação, retomada e recompensa.
2026-11-28 — A regressão final executou os 55 scripts do Godot e terminou com código zero.
2026-11-28 — A verificação pela sandbox não localizou o processo. Na sessão gráfica do Windows, a janela Missão Planeta Sustentável foi confirmada e ativada.

2026-11-28 — A cidade agora tem três consultas separadas: Comandos, Informações da EcoVille e EcoPoints e Limpeza. A simulação segue ativa durante a leitura. O teste de projetos navegou nas três telas, voltou à cidade e verificou o dia atualizado. Os 55 scripts passaram. Captura inspecionada em 1280 × 720 e ZIP de apresentação reexportado em pasta de build separada.
2026-11-28 — Aberta a versão Windows de build-menus a pedido do usuário. Janela confirmada e ativada.

2026-11-28 — O novo Bairro da Ribeira foi integrado ao mapa jogável. Sete edifícios comerciais de alturas diferentes, torre, estufa, fonte, canteiros, bancos, árvores, luminárias, travessias e passeios modelados para o projeto no Blender. Fonte em art_source/riverside.blend e gerador em tools/create_district.py. Capturas com e sem interface inspecionadas. ZIP reexportado e extraído em pasta isolada, com inicialização headless de código zero. Cidade a 1280 × 720 na RTX 4060: média de 144 FPS por cinco segundos.

2026-11-28 — Redesign visual de UI e novos assets 3D para apresentação. Criado `game/scripts/ui/eco_theme.gd` e atualizados `main.gd`, `recycling_map.gd`, `water_scene.gd`, `energy_scene.gd`, `character_portrait.gd`, `certificate_art.gd`, `garden_preview.gd` e `travel_map.gd`. Modelados e exportados 12 novos GLBs via `tools/create_city_props.py` (fonte em `art_source/city_props.blend`) e integrados à cidade com base de diorama, margens do rio e iluminação mais quente. `test_city_overlap.gd` atualizado para inspecionar AABBs das novas estruturas GLB. Impactos micro e macro verificados: suíte completa de 55 scripts executada (56 linhas PASS, 0 falhas reais), `test_asset_materials.py` aprovado, testes focados de energia, diário, certificado, sobreposição e dimensões aprovados após polimento visual final, capturas gráficas em 1280 × 720 inspecionadas (`apresentacao/EcoVille.png`, `EcoVille-em-jogo.png`, `EcoVille-menu.png` e telas de introdução/água/energia/certificado). Pacote Windows reexportado em `.tools/build-presentation` e empacotado em `apresentacao/EcoVille-Windows.zip` com `EcoVille.exe`, `EcoVille.pck` e `Como-jogar.txt`, com boot headless verificado em pasta isolada. Testes físicos com pessoas, operação desconectada e hardware modesto continuam pendentes.

2026-11-28 — Geração de executável único (`embed_pck=true`) e instalador Windows nativo sem UAC para envio da apresentação. Criados `tools/installer/generate_icon.ps1`, `game/assets/icon.png`, `tools/installer/EcoVille.ico`, `tools/installer/app.manifest`, `tools/installer/EcoVilleSetup.cs`, `tools/installer/EcoVilleUninstall.cs`, `tools/installer/Como-jogar.txt` e `tools/build_release.ps1`; adicionados `config/icon` em `game/project.godot` e preset `[preset.1] "Windows x86_64 Single"` em `game/export_presets.cfg`. Artefatos gerados em `apresentacao/`: `Instalar-EcoVille.exe` (36,79 MB), `EcoVille-Instalador.zip` (36,62 MB), `EcoVille.exe` (104,64 MB) e `EcoVille-Windows.zip` (36,73 MB). Teste ponta a ponta isolado (`/S /NOREG /DIR /DESKTOP /STARTMENU`) confirmou extração, atalhos, boot headless e gráfico do executável instalado e do portátil (todos código 0) e remoção limpa na desinstalação. Limites: binários não possuem assinatura digital (o Windows SmartScreen pode pedir "Mais informações → Executar assim mesmo" em outro PC) e a janela interativa do instalador ainda não foi testada manualmente por outra pessoa.
2026-11-29 — Documento de apresentação não técnico em Word e PDF. Conferidas as regras de EcoPoints, materiais, limpeza e conclusão. PDF exportado pelo Word com duas páginas.
2026-11-29 — Elaborado documento formal sobre o jogo e as metas 6.4 e 12.5, com fontes da ONU Brasil. Ajustada a paginação para reunir texto e referências em uma página. Word e PDF em apresentacao.

2026-11-30 — Revisão da apresentação EcoVille-e-a-Agenda-2030 em Word e PDF. Metas 6.4, 7.2, 11.6, 12.5 e 15.2 conferidas nas cinco páginas da ONU Brasil. PDF exportado pelo Word, reaberto e inspecionado visualmente em uma página com cinco links.

2026-11-30 — Execução solicitada de EcoVille. O Windows confirmou a janela Missão Planeta Sustentável respondendo após a abertura.

2026-11-30 — O executável avulso em apresentacao/EcoVille.exe estava ausente. A cópia portátil em .tools/zip-port-stage/EcoVille.exe iniciou com a janela Missão Planeta Sustentável respondendo.

2026-11-30 — Conferência de acervo para consulta: quatro arquivos .blend em art_source e dezoito exportações .glb em game/assets/models. O bairro é uma exportação conjunta e o carro possui duas partes.

2026-11-30 — Iniciada a preparação do primeiro envio ao GitHub. Sem remoto inicial. Originais Blender, modelos exportados e fontes incluídos; pacotes reproduzíveis excluídos. Login por dispositivo solicitado.
