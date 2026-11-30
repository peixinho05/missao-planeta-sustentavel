# Problemas e correções

## 2026-11-27 — Exportação Windows A5: atualização

- A pendência anterior de ausência de modelos e preset foi resolvida nesta estação: obtidos modelos oficiais 4.7.2 e criado preset. A primeira tentativa na sandbox falhou por DNS; o primeiro download autorizado foi interrompido pela conexão, mas a retomada terminou. Exportação e inicialização headless e gráfica passaram. Ainda faltam testar interações no pacote, funcionamento offline e outras máquinas; nenhum desses pontos foi considerado validado.

## 2026-11-27 — Exportação e validação A5

- Modelos de exportação Windows do Godot não foram encontrados nas pastas consultadas e não havia preset no projeto. Não foi tentada exportação; para validá-la são necessários modelos correspondentes, configuração e teste do pacote. Permanece pendente.
- Ainda não há medições de desempenho em computador modesto, teste offline, testes físicos com pessoas ou revisão pedagógica documentados nesta etapa. Testes simulados passaram, mas não comprovam esses itens.

## 2026-11-27 — Evidências externas da A4

- Não foram disponibilizados parecer pedagógico, revisão de privacidade no contexto real nem resultado de teste com participantes. O protocolo `docs/validacao-a4.md` prepara essas verificações, mas não as executa; A4 segue em andamento.

## 2026-11-27 — Limites das avaliações e privacidade da A4

- Instrumento tem três perguntas preliminares repetidas, sem revisão pedagógica ou teste com participantes. Pontuações não demonstram eficácia e podem sofrer efeito de repetição; inicial pode ocorrer após progresso anterior. Roteiro e limitações documentados; pendente revisão por educadores e validação com pessoas.
- Confirmação de coleta não verifica identidade ou autorização; armazenamento local não possui criptografia nem controle de acesso próprio. Pendente decidir acesso, prazo de guarda e autorizações no contexto de uso e realizar análise independente de privacidade.
- Teste de falha inicialmente verificou mensagem após uma leitura que a limpou; teste corrigido para verificar a mensagem no momento adequado, passando após nova execução. Captura inicial falhou por caminho relativo incorreto; caminho corrigido e imagens inspecionadas. Nenhum desses problemas foi tratado como defeito confirmado do fluxo de jogo.

## 2026-11-27 — Evolução do formato educacional

- Uma variável de comparação sem tipo explícito impediu a compilação intermediária; foi declarada como `bool` e os testes foram repetidos.
- Ao introduzir versões aceitas pelo armazenamento, a checagem de pertencimento tratou o número JSON `1.0` de maneira diferente do inteiro `1`, bloqueando incorretamente arquivos anteriores. A comparação foi ajustada e os testes de leitura antiga, versões futuras, progresso e preferências passaram.
- Versões anteriores do jogo não conseguem ler registros educacionais versão 2 e os bloqueiam para evitar sobrescrita. Use a versão atual para acessar ou exportar esses dados. Dados antigos não recebem progresso ou medalhas inventados.
- Avaliações e satisfação seguem não implementadas; a coleta continua pseudônima, local e sem criptografia ou controle de acesso próprio. Ainda são necessárias decisões de retenção, revisão de privacidade e validação com participantes.

## 2026-11-27 — Coleta educacional inicial

- A confirmação de ativação inicialmente excedia a tela; texto com quebra de linha e teste de limites foram adicionados. A legibilidade real em outras resoluções ainda requer avaliação com pessoas.
- A reentrada em uma missão reiniciava indevidamente os erros observados para primeira tentativa; o reinício agora ocorre após a conclusão da rodada. Testes cobrem reentrada e rodada seguinte.
- O filtro inicial de exclusão correspondia a nomes de arquivos semelhantes mas não gerados pelo jogo; foi limitado aos nomes e sufixos produzidos pelo sistema, preservando arquivos não relacionados nos testes.
- O aviso de recuperação podia ser apagado ao ativar a coleta e uma falha de registro não aparecia durante o jogo; ambos foram corrigidos e testados. A partida continua se o registro educacional falhar.
- A coleta não verifica quem confirmou a autorização, não cifra os arquivos nem define retenção automática; dados pseudônimos podem ser associados usando contexto externo. Revisão de privacidade, avaliação pedagógica, avaliações inicial/final, satisfação, conquistas e progresso geral ainda estão pendentes.

## 2026-11-27 — Configurações e limitações remanescentes

- Configurações de volume, movimento e fundo do painel não existiam. Foram adicionadas com persistência separada, testes de erros e navegação simulada; faltam áudio real, narração e testes com pessoas.
- Na implementação intermediária, o teste tentou acessar preferências antes da integração à interface e apresentou erro; após integrar a tela, o teste passou. A verificação inicial da demonstração constatou animação ainda ativa com movimento reduzido; as três demonstrações passaram a ter apresentação estática nessa opção e foram testadas.
- O fundo escuro cobre somente o painel principal; a legibilidade no restante da interface e em telas menores ainda precisa de avaliação e refinamento. Não foi afirmada conformidade de acessibilidade.

## 2026-11-27 — Início da A3

- A cidade não tinha diário, medalhas nem certificado; eles foram implementados e testados por eventos simulados. Falta validação com pessoas e em outras configurações; a janela de 800 × 600 já apresentou texto pequeno em telas anteriores.
- Um patch de desenvolvimento foi rejeitado porque continha duas operações no mesmo arquivo; reorganização resolveu a aplicação, sem alteração parcial observada.
- A3 não está concluída: configurações, volume, narração, indicadores adicionais, exportação ou impressão do certificado e refinamentos permanecem pendentes.

## 2026-11-27 — Limites identificados na revisão da A2

- O painel solar já era desenhado na cidade, mas não tinha identificação para o teste de integração. Recebeu nome; o teste verificou presença antes e depois do salvamento e o efeito no indicador fictício após um dia. Uma captura da cidade com painel foi inspecionada.
- A interface na captura com janela solicitada de 800 × 600 apresenta texto pequeno. Os eventos simulados passaram, mas legibilidade e navegação física exigem avaliação com pessoas; nenhuma correção foi declarada.
- A tentativa local por SAPI retornou `0x80045039`; o sintetizador alternativo listou apenas voz `en-US`. Narração em português não foi produzida, e não se conclui que outros dispositivos não possuam voz adequada.

## 2026-11-27 — Limitações da primeira versão de energia

- A primeira versão usa ilustrações e Volt provisórios, e concentra parte do fluxo em `main.gd`; não foi validada com pessoas, em outras resoluções ou por especialistas pedagógicos. Narração e refinamento continuam pendentes.
- A instalação do projeto solar existente continua acessível no menu de projetos antes da missão para preservar salvos e comportamento anterior; a missão reconhece a instalação e não cobra novamente. Não é um desbloqueio exclusivo.
- Os testes de implementação inicialmente falharam enquanto não existiam progresso, orientação visual e aviso sobre instalações reais; os três comportamentos foram implementados e testados novamente.

## 2026-11-27 — Tutorial e cisterna da missão de água

- Ao iniciar este trabalho, a primeira ação não tinha destaque, o tutorial não podia ser repetido como prática separada e a conclusão não oferecia a cisterna. Foram implementados destaque, demonstração, treino temporário e acesso ao projeto já existente; testes simulam o fluxo, instalação anterior, saldo insuficiente e falha de salvamento.
- O teste inicial de integração da cisterna falhou porque a construção antiga não tinha identificação por nome, dificultando a verificação direta. A malha recebeu nome e tampa provisória; o teste confirmou a presença do objeto após a instalação. Ainda não há validação visual de todas as posições e configurações da cidade.
- Narração, desenho definitivo, revisão pedagógica, testes físicos e de usabilidade continuam pendentes; A1 não foi marcada como concluída.
- A ilustração do vazamento continuava mostrando água mesmo depois do aviso. A versão atual mostra a interrupção do vazamento e informa que o reparo foi feito por uma pessoa adulta na simulação; o comportamento foi incluído na verificação de feedback.

## 2026-11-27 — Integração inicial da água e zoom da coleta

- Tab não atravessava automaticamente as camadas da casa; ligações de foco explícitas foram adicionadas. Testes simulados de Tab e Enter passaram; falta teste físico.
- Um cálculo inicial elevava desperdício fictício abaixo de 25 para 25 ao concluir a missão. Corrigido para nunca aumentar o valor; teste com valor 10 passou. Falha simulada na gravação também reverte recompensa, ação e indicador.
- No enquadramento testado, zoom 34 colocava centros de resíduos sob o alvo da lixeira. O limite na coleta foi ajustado para 30; não é prova de ausência de sobreposição em todas as resoluções ou posições da câmera.
- A missão é inicial: ilustrações provisórias, tutorial completo e cisterna vinculada pendentes. Não foi testada com pessoas.

## 2026-11-27 — Coleta sem navegação e alvos próximos

- A câmera antes aceitava movimentação apenas na cidade. Corrigida para a fase de exploração da coleta; foram simulados teclas, roda, arraste, clique e retorno da lixeira.
- Uma posição anterior de retalho sobrepunha o alvo da missão e uma posição nova ficava sobre Recic na projeção inspecionada. Foram trocadas e o teste cobre a distribuição do dia 1 no enquadramento padrão. Avaliações em outras resoluções, posições e com pessoas seguem pendentes.
- Um teste inicial de salvamento falhou por configuração inconsistente do próprio teste, não por falha comprovada do jogo; o teste foi isolado e repetido com sucesso.

## 2026-11-27 — Interação, seleção e sobreposição relatadas

- Recic: a orientação ficava somente no painel e a área de clique não cobria adequadamente o personagem. Corrigido com diálogo e área maior; o clique simulado no corpo abre e Enter fecha sem alterar progresso. A causa específica encontrada pelo usuário permanece incerta.
- Coletores: foco automático no primeiro e destaque da resposta durante o tutorial. Corrigidos; testes simulam seleção, Tab e fluxo completo. Falta confirmação de uso físico.
- Árvores atravessavam a área do centro. Reposicionadas e verificadas por teste geométrico com centro, delegacia e melhorias selecionadas e por captura do centro. Não se afirma ausência de toda sobreposição no mapa.
- Testes concorrentes no mesmo perfil isolado disputaram o salvamento e geraram uma falha; repetição sequencial passou. A primeira execução da suíte por wrapper demorou a encerrar apesar dos resultados positivos; a execução direta concluiu com sucesso.

Nenhum problema do projeto foi registrado até a criação desta memória.

Para cada ocorrência futura, registrar data, sintomas, causa confirmada ou hipótese identificada como tal, investigação, solução, verificação e situação. Preservar também tentativas malsucedidas relevantes.

## 2026-11-25 — Ferramentas e validação

- **Godot não encontrado:** não foi possível iniciar o projeto, executar os testes Godot, verificar importação GLB ou exportar executável. Instalar Godot 4 e executar os procedimentos de `docs/instalacao.md`; depois corrigir eventuais erros observados.
- **Blender:** exportação e salvamento terminaram, mas o Blender informou falha ao escrever uma miniatura em diretório de usuário. Os cinco GLB passaram por verificação estrutural básica e o `.blend` existe; abertura visual e integração permanecem pendentes.
- **Extração de GDD:** a primeira tentativa falhou por codificação de saída do terminal; com UTF-8, o texto completo foi extraído. Resolvido.

## 2026-11-25 — Verificação do Godot

- **Godot ausente:** resolvido para esta estação com versão portátil oficial 4.7.2. Os testes headless passaram; não há validação visual nem executável exportado.
- **Acesso a `user://` na sandbox:** a execução inicial não conseguiu criar logs nem gravar progresso no diretório padrão. Redirecionar APPDATA e LOCALAPPDATA para `.tools/testdata` permitiu escrita e leitura nos testes. O comportamento fora da sandbox ainda não foi avaliado.
- **Vazamento no teste antigo:** o teste instanciava um Node e não o liberava; ao liberar as instâncias, a verificação terminou sem os avisos anteriores.
- **Modelos ausentes da cidade:** teste inicial detectou ausência de `house_basic`; os cinco GLB foram instanciados e o teste passou. Aparência e escala permanecem sem inspeção visual.

## 2026-11-25 — Materiais, iluminação e controles

- **Modelos cinza:** GLBs continham cor padrão 0,8 nos materiais porque apenas `diffuse_color` era definido. Corrigido no gerador com cor no Principled BSDF; novo teste de materiais passou e captura confirmou cores após reimportação.
- **Faces pretas:** cena não possuía iluminação ambiente explícita. Adicionada iluminação ambiente; captura posterior mostrou as faces. Avaliação artística e desempenho escolar seguem pendentes.
- **Controles ainda não validados:** ferramenta de inspeção não recuperou a janela e a injeção de teclas sem foco não estabeleceu um teste confiável. Testar mouse e teclado em janela interativa; não há causa confirmada para a ausência de foco na tentativa.
- **Interface:** painel cobre parte da cidade na resolução capturada; avaliar e corrigir na S2. O Blender voltou a registrar falha ao escrever miniatura externa, apesar de salvar e exportar os arquivos.

## 2026-11-25 — Foco de teclado

- **Ausência de foco inicial:** teste com eventos no viewport constatou que o menu não selecionava um botão inicial; primeiro botão passou a receber foco ao entrar na tela. Teste de foco, Tab e Enter passou no menu.
- **Foco em botão removido:** a primeira correção gerou erros em mudanças rápidas de tela porque o foco era solicitado depois da remoção do botão. A chamada agora verifica se o botão ainda está na árvore; os quatro testes terminaram sem os erros. Teste físico do teclado segue pendente.

## 2026-11-25 — Coletores sob o painel

- Na primeira captura da aproximação, o painel encobria parte do coletor de papel. O alvo da câmera foi deslocado; uma nova captura mostrou os cinco coletores fora do painel nesta resolução. Testes físicos e outras proporções de tela ainda são necessários.

## 2026-11-25 — Foco depois de recolher

- O teste de teclado identificou que ocultar o resíduo selecionado deixava o foco vazio. Corrigido: o foco passa ao próximo resíduo ou à lixeira quando o inventário está cheio. O fluxo simulado de coleta e descarte por Enter passou; teste físico permanece pendente.

## 2026-11-25 — Melhorias e foco no centro

- Uma primeira posição da jardineira ficou parcialmente sob o painel; reposicionada no cenário e visualizada em nova captura. Outras resoluções e usabilidade ainda requerem avaliação.
- Transições muito rápidas geravam erro de conversão na chamada adiada de foco quando o botão já havia sido liberado. A função agora recebe Variant e verifica a validade antes de focar; a captura repetida e os testes não apresentaram o erro.

## 2026-11-25 — Evolução da delegacia e salvamento

- O teste simulou falha de gravação e revelou que a melhoria poderia gastar materiais e evoluir apenas em memória. Corrigido: a operação reverte nível e materiais e informa erro quando `save_progress` retorna falso. A gravação não atômica e falhas parciais continuam sendo limitações gerais do salvamento.
- A primeira posição das patrulhas ficava atrás do painel; o trajeto foi ajustado e uma nova captura mostrou os policiais junto à floresta. Outras resoluções e uso físico continuam a verificar.

## 2026-11-25 — Marcadores sobre o painel durante a navegação

- Ao mover a câmera, os alvos projetados do centro e da delegacia podiam ficar sobre os botões do painel e interceptar cliques. Corrigido: os marcadores são ocultados se estiverem sobre o painel ou fora da tela; os botões correspondentes continuam acessíveis. Teste simulado confirmou que o botão de avançar dia responde com o mapa deslocado.

## 2026-11-25 — Isolamento de teste e salvamento da economia

- O teste integrado inicialmente não encontrou o botão de campanha porque um teste anterior deixara o projeto ativado no perfil de teste. Corrigido o isolamento da simulação no início do teste; a suíte voltou a passar.
- Recompensa, compra de projeto, centro e delegacia agora revertem mudanças em memória quando `save_progress` informa falha. Uma falha parcial ainda pode afetar o arquivo porque a gravação não é atômica; tratamento completo permanece pendente.

## 2026-11-25 — Gravação e tutorial: correções e limites

- A gravação anterior truncava o arquivo diretamente. Agora grava arquivo temporário, mantém cópia anterior e trata dados inválidos, versão desconhecida e alteração externa sequencial; falhas reais de disco e interrupção abrupta ainda não foram testadas.
- A melhoria do centro e o avanço do dia não revertiam mudanças na falha de salvamento. Corrigidos e verificados por simulação de falha. A coleta ainda pode manter mudanças somente em memória após falha, com aviso persistente.
- O tutorial anterior oferecia dicas, mas não guiava ações. Adicionada primeira sequência prática e repetível, testada por chamadas e eventos existentes; sua apresentação visual e usabilidade física ainda não foram avaliadas nesta etapa.

## 2026-11-26 — Janela e animação da demonstração

- A primeira captura mostrou janela com altura excessiva: o texto com quebra automática produzia altura mínima incorreta antes da distribuição de espaço. Definida largura mínima do texto; o teste de limite da janela e a captura posterior passaram.
- Ao ocultar a janela, a animação continuava ativa; um teste reproduziu o problema. A animação agora é interrompida ao mudar a visibilidade, além dos comandos de fechamento. Teste passou.
- A execução concorrente da suíte e da captura exibiu PASS, mas ficou aguardando sem retorno observado. Foi interrompida; repetição sequencial da suíte concluiu com código zero. Causa não confirmada.

## 2026-11-26 — Medida de modelo e limitações da fundação

- O inventário indicava dimensões aproximadas da casa que não incluíam o beiral. O teste do GLB importado mediu largura 3,2, altura 2,245 e profundidade 2,2 unidades; o inventário foi corrigido.
- O caminho da skill de controle de computador informado na sessão não foi encontrado. A ferramenta de controle de interface forneceu documentação própria e permitiu a automação da janela.
- Não foi realizado teste offline com rede indisponível nem teste físico por uma pessoa. A busca por código de rede não substitui esses testes; S1 segue aberta.

## 2026-11-26 — Execução da suíte com saída ao vivo

- Uma execução exibiu PASS para todos os scripts, mas a sessão não retornou após espera e foi interrompida. Uma repetição com saída em arquivo terminou com código zero. A causa não foi determinada; não há evidência de falha funcional na suíte. Persistem os testes de usabilidade e operação offline.

## 2026-11-26 — Foco entre painel e marcadores

- O teste com eventos simulados identificou que Tab não alcançava os novos marcadores em outra camada, apesar de estarem visíveis. Criada cadeia de foco entre o painel e os marcadores da praça, casa e energia. O teste passou em vista inicial e ao retornar ao painel após mover a câmera; não substitui teste com usuário ou tecnologia assistiva.

## 2026-11-26 — Coleta avançava em memória sem gravação

- Confirmado por teste de caminho inexistente: resíduo desaparecia e inventário/tutorial avançavam mesmo com erro de gravação. Corrigido com reversão e aviso; o teste também cobriu retalhos, sacola, descarte parcial, último descarte, materiais, recompensa, sinal e nova tentativa bem-sucedida. O fluxo persistido foi recarregado em perfil isolado.
- A falha simulada por pasta inexistente não comprova comportamento em falta de energia, disco cheio ou concorrência simultânea; essas verificações permanecem pendentes.

## 2026-11-26 — Introdução narrativa

- A verificação inicial apontou que não havia entrada para a história. A entrada, navegação e retorno foram implementados e passaram no teste. A apresentação textual ainda não comprova usabilidade ou acessibilidade com pessoas; falta também representação visual e narração.

## 2026-11-26 — Limites do S2 e verificação dos componentes

- Os testes iniciais confirmaram que controladores reutilizáveis e retratos não existiam. Foram implementados e as regressões passaram; a composição visual do tutorial continua específica da reciclagem e não está concluída.
- Uma sessão de teste não retornou apesar de imprimir os resultados e foi interrompida; repetição sequencial terminou com código zero. Causa não determinada. Permanecem sem execução testes com pessoa usando periféricos, offline e em computador modesto.

## 2026-11-26 — Limpeza não acompanhava a coleta

- A cidade exibia três resíduos até a construção do centro, mesmo quando a coleta estava parcialmente ou totalmente concluída. Corrigida com exibição derivada do inventário e dos itens separados e com indicador fictício progressivo. Testados recuperação, primeira recompensa e repetição.
- A vista geral usa modelos idênticos de resíduos e os objetos aparecem pequenos na captura; não há evidência de legibilidade suficiente com usuários. Refinamento visual permanece pendente.

## 2026-11-26 — S3: controles, foco e mensagens

- O alvo inicial de Recic sobrepunha outro ponto interativo; foi reposicionado e o teste de interseção passou para a vista verificada. Ainda é necessário avaliar legibilidade e uso por pessoas em outras condições.
- A navegação por Tab não alcançava Recic e uma primeira correção prendia o foco fora do painel. A ordem passou a incluir os alvos visíveis e botões do painel; teste simulado percorreu Recic, missão da sacola e painel, e a suíte passou.
- O centro comunicava falta de materiais em falha de gravação. Diferenciados os erros e verificada restauração de materiais e persistência após nova tentativa.
- A janela de teste estava minimizada e a ferramenta de interface disponível não conseguiu restaurá-la; não foi realizado teste físico nem teste completo por pessoa. Capturas e eventos simulados não substituem essa avaliação.

## 2026-11-26 — Texto da coleta e encerramento do teste

- A interface exibiu “Casca de banana guardado”, com concordância inadequada. Substituída por “No inventário: [item]”; os testes focados de jornada, entrada, arraste e falha de gravação passaram após o ajuste.
- A suíte completa posterior ao ajuste exibiu PASS em sua saída, mas o processo não encerrou em 45 segundos e foi interrompido. A causa não foi determinada; a suíte completa antes do ajuste terminou com código zero. Não tratar a execução interrompida como conclusão com código zero.
2026-11-27 — A tentativa de executar script externo na release não gerou resultado verificável. Teclas simuladas também não produziram salvamento confirmado. Os cliques enviados diretamente à janela confirmaram a coleta no JSON. O backend headless reportou zero vozes portuguesas, e a qualidade sonora continua sem validação.
2026-11-27 — O primeiro teste da B1 detectou que a validação por pertencimento a uma lista de inteiros recusava estágios lidos do JSON. Corrigida a verificação numérica de intervalo e integralidade. Testes de plantio, persistência e regressão passaram.
2026-11-28 — Blender avisou sobre a miniatura do sistema, mas salvou o blend e gerou os GLB. A primeira renderização ficou clara demais; reduzida a intensidade da luz e conferida nova captura. O teste de interseção esperava seis árvores GLB e passou a encontrar dez adicionais da floresta. Atualizado o total esperado mantendo a verificação geométrica de todas as árvores contra os edifícios.
2026-11-28 — Blender gerou o GLB e salvou o blend apesar do aviso sobre a miniatura de sistema. A suíte detectou duração zero no teste de métricas. O teste esperava 1,1 s pelo relógio da simulação e o coletor media tempo monotônico. Ajustada a espera do teste ao relógio usado pelo coletor e repetida a suíte.

2026-11-28 — Durante o redesign visual: (1) substituição textual de `demo_window = AcceptDialog.new()` também atingiu `water_demo_window` e `energy_demo_window`, gerando erro de atribuição em objeto nulo detectado por `test_water_tutorial_cistern.gd`; corrigido imediatamente. (2) `test_city_overlap.gd` detectou que a nova marquise da delegacia em `(4.7, 0, 2.5)` tocava a copa da árvore em `(6.0, 0, 4.0)`; base e marquise foram compactadas no gerador Blender, reimportadas e o teste voltou a passar. (3) Inspeção visual das capturas mostrou o sol encostando no rótulo `PAINEL SOLAR` em `energy_scene.gd` e texto levemente deslocado em `certificate_art.gd`; ambos ajustados e reconfirmados em novas capturas. (4) `Compress-Archive` falhou no console não interativo por `Write-Progress` (0x5); substituído por `[System.IO.Compression.ZipFile]::CreateFromDirectory`, concluído com boot headless validado. A execução da suíte completa via pipeline PowerShell voltou a segurar o encerramento após o último PASS; os 55 testes foram conferidos no log e os testes focados pós-polimento terminaram com código zero.

2026-11-30 — A chamada ao Word no sandbox retornou acesso negado. Exportação concluída com permissão para automação do Word. A prévia temporária não estava acessível ao visualizador pelo caminho do sandbox; a renderização na área de trabalho permitiu a inspeção.

2026-11-30 — O executável avulso em apresentacao/EcoVille.exe estava ausente. A cópia portátil em .tools/zip-port-stage/EcoVille.exe iniciou com a janela Missão Planeta Sustentável respondendo.
