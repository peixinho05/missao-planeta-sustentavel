# Decisões

## 2026-11-27 — Pacote Windows de teste

- Usar modelos oficiais da mesma versão e preset Windows x86_64 com `.pck` separado; manter ambos os arquivos juntos. Saída em `.tools/build-a5` é provisória e local, sem substituir validação offline, em outros computadores ou de usabilidade.

## 2026-11-27 — A5 em paralelo

- Iniciar testes de integração e regressão por solicitação do usuário, preservando as pendências das etapas anteriores. Usar perfis isolados e distinguir eventos simulados de testes físicos. Não declarar entrega ou exportação concluída sem executável e evidência de execução.

## 2026-11-27 — Evidência para encerrar A4

- Preservar os critérios de revisão pedagógica, privacidade e testes com pessoas; registrar protocolo e resultados separadamente para que a implementação existente não seja confundida com validação real. Não presumir autorizações ou contexto de uso.

## 2026-11-27 — Instrumentos opcionais A4

- Oferecer perguntas preliminares e satisfação apenas após a ativação da coleta, sem condicionar o jogo às respostas. A inicial é permitida antes de iniciar missão na sessão; a final requer as três missões concluídas e ao menos uma conclusão observada na sessão, e satisfação requer uma conclusão observada. Isso não garante que a inicial anteceda toda experiência com o jogo.
- Gravar somente total de acertos e categoria de satisfação, com banco versionado e sem respostas individuais ou texto livre, para reduzir dados. A escolha impede análise por questão. Mesmo banco no início e no final tem efeito potencial de repetição; não representa prova de eficácia pedagógica. Versão 3 do arquivo preserva versões anteriores, e versões futuras do instrumento exigem compatibilidade explícita.

## 2026-11-27 — Progresso educacional e compatibilidade

- Com confirmação explícita, registrar o número de missões já concluídas na ativação e o último total observado. Esse resumo inicial revela estado anterior, embora ações e horários anteriores não sejam recuperados; a tela informa a coleta do progresso atual antes da autorização.
- Registrar somente seis IDs de medalhas conquistadas após a ativação, sem atribuir à sessão medalhas anteriores, nomes ou texto livre. Operações de jogo que falham ao salvar não contam; falhas da coleta não bloqueiam a partida.
- Usar versão 2 para novas sessões educacionais e aceitar arquivos versão 1 sem modificá-los na leitura. O leitor anterior bloqueia a versão 2 antes de usar cópias antigas, evitando sobrescrever o arquivo novo. Progresso e preferências continuam usando versão 1.

## 2026-11-27 — Dados educacionais por sessão

- Manter coleta desligada a cada execução e permitir ativação mediante confirmação da pessoa responsável; o jogo não verifica identidade nem confirma validade de autorizações externas. Não registrar ações anteriores à ativação nem transmitir dados pela rede.
- Armazenar apenas identificador aleatório e contagens agregadas por missão em arquivo separado, sem nome, contato ou horários absolutos. O identificador é pseudônimo, pois informações externas ainda podem permitir associação.
- Excluir ações de treino das tentativas e considerar primeira tentativa apenas dentro da rodada observada na sessão. A duração representa o intervalo da última entrada até a conclusão e pode incluir pausas; não deve ser tratada como tempo ativo exato.
- Exportar JSON dentro da pasta local e pedir confirmação para excluir os arquivos gerados. Excluir também remove exportações nessa pasta, portanto é preciso copiar para outro local antes caso devam ser preservadas. Não há criptografia ou controle de acesso próprio.

## 2026-11-27 — Configurações locais de acessibilidade

- Armazenar preferências em arquivo separado do progresso, usando a mesma proteção de gravação e recuperação. Ao falhar o salvamento, não aplicar a alteração e informar na tela.
- Aplicar volume ao barramento Master sem prometer áudio que o jogo ainda não possui. Movimento reduzido atua em animações visuais, sem suspender dias ou evolução ambiental.
- Nomear a opção de contraste como fundo escuro do painel, pois a mudança não cobre todos os elementos nem substitui avaliação de contraste com pessoas. O padrão mantém a aparência anterior e salvamentos de configurações sem esse campo continuam válidos.

## 2026-11-27 — Diário, medalhas e certificado

- A pedido do usuário, iniciar A3 sem declarar concluídas as validações pendentes de A1/A2. Derivar medalhas e certificado dos dados de progresso já existentes evita duplicação e permite reconhecer partidas anteriores.
- A conclusão simbólica depende de completar reciclagem e as quatro ações de cada missão de água e energia; a compra de cisterna ou painel não é necessária, evitando bloqueio por saldo. O certificado aparece em tela, não coleta nome e permite continuar explorando. Exportação e impressão ainda não existem.

## 2026-11-27 — Validação da A2

- Manter a A2 em andamento até avaliação de uso por pessoas, revisão pedagógica e refinamentos pendentes, mesmo com fluxo automatizado aprovado. Não substituir validação humana por eventos simulados.
- Não gerar narração em português com a única voz local listada, `en-US`, sem comprovação de pronúncia apropriada. Narração segue pendente, sujeita a recurso adequado e aos controles de áudio do projeto.

## 2026-11-27 — Primeira versão da missão de energia

- Avançar A2 a pedido do usuário sem marcar A1 nem etapas S concluídas. A missão abre após as quatro ações de água; a cisterna não é pré-requisito para não bloquear por saldo.
- Usar campo opcional de ações com recompensa única de 20 EcoPoints, gravação transacional e reversão em falha. A simulação da posição do painel não ativa a geração; a instalação da melhoria reutiliza `solar_grid` por 20 EcoPoints e reconhece instalações anteriores.
- Reutilizar o motor de tutorial e os controles provisórios da cena de água. O treino é temporário e não altera progresso. A cena e os personagens continuam provisórios, com testes pedagógicos e de usabilidade pendentes.

## 2026-11-27 — Tutorial de água e cisterna compartilhada

- O treino repetível mantém ações temporárias em memória e não altera o salvamento ou a economia; o jogador pode voltar à missão mantendo seu progresso. O destaque inicial permite escolher outra ação sem bloqueio.
- Após as quatro ações da missão, oferecer a cisterna pelo mesmo custo de 20 EcoPoints e pela mesma operação de `rain_capture`. O projeto existente continua acessível pelo menu anterior para preservar a experiência e instalações existentes; portanto não é um desbloqueio exclusivo da missão. A compra compartilha a validação e reversão de falha já existentes.
- A demonstração animada e a orientação sobre água da chuva são provisórias e aguardam revisão pedagógica; não há narração.

## 2026-11-27 — Primeira versão da missão de água

- Atender ao pedido de avanço iniciando A1 sem declarar S1–S3 concluídas. Manter o desbloqueio após a primeira coleta conforme a ordem do roteiro.
- Usar uma casa ilustrada provisória e ações práticas por clique e teclado; orientar que uma pessoa adulta cuide do vazamento. A conclusão concede uma única vez 20 EcoPoints e melhora um indicador fictício, preservando a coleta repetível como fonte recorrente de pontos.
- Acrescentar campo opcional ao salvamento existente e gravar última ação, recompensa e indicador em conjunto. Não vincular ainda a cisterna já disponível nos projetos à missão: integração e tutorial completo permanecem abertos.
- Limitar o zoom da coleta a 30 após observar alvos dos resíduos sob a lixeira em 34; o limite da cidade permanece 34. A validação cobre o enquadramento testado, não todas as resoluções.

## 2026-11-27 — Distribuição diária e câmera da coleta

- Distribuir itens por uma semente baseada no dia da cidade, mantendo o mesmo arranjo no mesmo dia e preservando os identificadores já salvos; não foi criado novo campo de salvamento. A aleatoriedade usa um conjunto limitado de posições, podendo repetir arranjos em dias diferentes.
- Permitir exploração apenas fora da seleção de coletores e de diálogos, e restaurar o enquadramento depois da lixeira para não desorientar o jogador.

## 2026-11-27 — Escolha explícita e conversa de Recic

- Ao separar um item, não focar automaticamente no primeiro coletor nem destacar a resposta; a pessoa escolhe por clique, arraste ou teclado. A demonstração opcional continua disponível.
- Usar diálogo visível para Recic, mantendo orientação curta e sem modificar o progresso. Foi escolhida uma solução simples sobre a interface existente; a reação exata à nova interação ainda depende de validação com pessoas.
- Preservar as seis árvores e reposicioná-las, em vez de remover o cenário; a verificação geométrica cobre apenas as estruturas selecionadas no teste.

## 2026-11-25 — Memória em arquivos Markdown

- **Decisão:** manter a memória no próprio projeto, em arquivos Markdown, com instruções de uso em `AGENTS.md`.
- **Motivo:** facilitar a leitura, a edição e o acompanhamento das mudanças junto ao projeto.
- **Situação:** vigente. A atualização depende de quem realiza o trabalho seguir as instruções; não há captura automática.

## 2026-11-25 — Fundação inicial do jogo

- Usar Godot 4/GDScript, Compatibility, câmera ortográfica, Windows offline e MVP de três missões conforme GDD. O código inicial usa primitivas substituíveis, enquanto os GLB gerados aguardam integração.
- Priorizar o ciclo de reciclagem; água, energia e expansão permanecem no backlog. Indicadores e telas adicionais pedidos ficam planejados para etapas posteriores.
- Respeitar a ação segura do GDD para vazamentos: a criança avisa um adulto. A faixa etária, os equipamentos e as condições de aplicação ainda precisam ser confirmados com a escola.

## 2026-11-25 — Godot portátil e dados de teste

- Usar Godot 4.7.2 portátil localmente nesta estação; não versionar os binários. Testes redirecionam APPDATA e LOCALAPPDATA para `.tools/testdata` para evitar acesso ao progresso normal.
- A cidade usa os cinco GLB gerados, em nós envoltórios; a avaliação visual e os componentes de interação permanecem pendentes.

## 2026-11-25 — Validação contínua e análise de impacto

- **Decisão do usuário:** todo trabalho deve ser validado e testado, considerando seus impactos micro e macro; erros encontrados devem ser corrigidos e novamente verificados.
- **Aplicação:** usar verificações adequadas à mudança, registrar evidências e informar limitações ou falhas não resolvidas. A regra está em `AGENTS.md`.

## 2026-11-25 — Ordem das etapas

- A pedido do usuário, organizar o trabalho em tiers: S para fundação, protótipo e primeiro ciclo; A para conclusão do MVP e preparação escolar; B para expansão após consolidação do MVP. O plano detalhado e seus critérios estão em `docs/tierlist-etapas.md`.

## 2026-11-25 — Acompanhamento pela lista mestra

- A pedido do usuário, seguir a lista detalhada em `docs/lista-mestra.md`, atualizando seu andamento com evidências e preservando a tier list como visão geral.

## 2026-11-25 — Público e contexto de uso

- **Direção do usuário:** focar em fazer um jogo educativo e democrático, sem focar na escola. Isso substitui a escola específica como condição do planejamento e da entrega.
- **Interpretação de trabalho:** priorizar acessibilidade, linguagem clara, aprendizagem no ritmo da pessoa e computadores modestos; a faixa de 7–11 anos do GDD permanece referência inicial, sem restringir o jogo a uma instituição. Coleta de dados e testes com crianças continuam sujeitos às autorizações pertinentes.

## 2026-11-25 — Coleta diretamente no mapa

- A pedido do usuário, a Operação Cidade Limpa usa seleção de resíduos no mapa, aproximação animada da câmera e escolha de coletores no cenário. Manter acesso por teclado e rótulos.
- A sequência anterior baseada em caixas foi substituída por orientações contextuais no mapa; o tutorial guiado completo segue pendente e deve usar interação prática.

## 2026-11-25 — Inventário e missão da sacola

- Por solicitação do usuário, coletar um resíduo não abre mais automaticamente os coletores: o inventário inicia com dois espaços e a pessoa deve encontrar uma lixeira no mapa para escolher o item e seu destino.
- A missão paralela proposta é encontrar três retalhos plásticos limpos para ajudar Recic a consertar uma sacola reutilizável, ampliando a capacidade permanentemente para cinco. Inventário, itens separados, retalhos e recompensa são persistidos em campos opcionais compatíveis com a versão anterior do salvamento.

## 2026-11-25 — Revisão do inventário e troca da sacola

- Por decisão do usuário, a capacidade inicial passa de dois para três e a sacola aumenta a capacidade de cinco para seis. Esta decisão substitui os valores anteriores.
- Os três retalhos podem ser encontrados durante a coleta, antes de visitar a missão. A sacola é concedida somente quando a pessoa retorna ao marcador da missão e troca os retalhos; eles são contados separadamente e não ocupam espaços de resíduos.

## 2026-11-25 — Centro de coleta com melhorias

- O usuário escolheu transformar materiais em melhorias para a cidade. Cada descarte correto passa a gerar um material fictício; o centro já construído usa plástico e orgânico para uma jardineira ou plástico e metal para uma lixeira de praça, uma vez cada. Repetir a missão pode gerar materiais, mas não EcoCoins extras, preservando a regra anterior de moeda.
- Os salvos anteriores são carregados com estoque vazio, pois as versões antigas não registravam materiais; repetir a missão permite reuni-los. Receitas e objetos são simplificações provisórias, e o jogo informa a necessidade de compostagem.

## 2026-11-25 — Simulação ambiental inicial

- A pedido do usuário, iniciar a simulação de poluição por veículos, população, energia e água, com veículos em movimento e projetos de transição elétrica, conscientização, energia solar, recuperação do rio e captação da chuva. Antecipar essa base em relação à ordem anterior não significa concluir as missões de água ou energia.
- Escolhas de implementação: índices e proporções fictícios; projetos gratuitos e únicos no protótipo; dias de 12 segundos somente na cidade, com avanço manual e sem avanço offline. As fórmulas e os limites estão documentados em `docs/simulacao-ambiental.md`.

## 2026-11-25 — Delegacia ambiental e floresta

- A pedido do usuário, antecipar uma floresta e policiamento evolutivo no mapa. A delegacia inicia no nível 0 com um policial e pode alcançar o nível 3 com quatro policiais, mediante materiais obtidos na reciclagem.
- A cobertura fictícia inicia em 80/100 e varia por dia conforme o nível: −3, −2, −1 ou +1; limitada entre 20 e 100. Árvores e tocos representam visualmente as variações. A regra é uma simplificação de jogo, sem afirmar que policiamento sozinho garante conservação ou restauração real.

## 2026-11-25 — Ampliação de EcoVille

- A pedido do usuário, ampliar o terreno principal de 16 × 12 para 32 × 20 unidades, estender ruas e rio e ampliar a região da floresta. A câmera ortográfica oferece movimento por WASD ou arraste direito, zoom por roda ou Q/E e centralização por R.
- Na missão, usar temporariamente o enquadramento da coleta e restaurar a vista anterior ao voltar. Esconder marcadores projetados quando encobrirem o painel, mantendo acesso pelos botões da cidade. A posição da câmera não é persistida após fechar o jogo.

## 2026-11-25 — Coleta como fonte de EcoPoints

- A pedido do usuário, a coleta se torna a fonte recorrente para evoluir a cidade. A interface chama o saldo de EcoPoints; o campo `coins` continua no salvamento para preservar o saldo anterior.
- Regra inicial escolhida para o protótipo: 50 pontos na primeira conclusão e 30 por repetição; centro de coleta 50, projetos ambientais 20 cada e delegacia 20/30/40. O centro continua usando materiais para jardineira e lixeira. O saldo pode ser recuperado repetindo a coleta, evitando bloqueio por falta de pontos.
- Esta decisão substitui a regra do GDD e dos registros anteriores que impedia recompensa de moeda em repetições e os custos anteriores da delegacia em materiais. Projetos e melhorias existentes não são cobrados novamente; saldos e níveis anteriores permanecem. Os valores precisam de validação e balanceamento com usuários.

## 2026-11-25 — Progresso e tutorial inicial

- Preservar formato JSON anterior e manter uma cópia do último arquivo válido; ao recuperar, preservar também o arquivo danificado e informar que ações recentes podem faltar. A gravação direta foi abandonada por risco de truncar o progresso.
- Bloquear gravação quando há versão desconhecida ou alteração externa detectada, em vez de substituir dados desconhecidos. A comparação de arquivo é otimista, não substitui sincronização entre processos.
- Guiar a primeira separação por ações no próprio mapa e propor uma segunda sem destaque; permitir repetição. O controlador atual é específico da missão; uma infraestrutura genérica fica para a continuação do tutorial.

## 2026-11-26 — Demonstração opcional

- A demonstração foi disponibilizada sob demanda na missão, com exemplo de PET e animação repetida até o fechamento. A demonstração não usa os objetos reais do inventário, para evitar alterar progresso enquanto a pessoa observa; a prática continua ocorrendo no mapa.

## 2026-11-26 — Premissas de fundação

- Documentar como hipótese uma amostra com GPU integrada e 8 GB e outra com GPU dedicada, com objetivo inicial de 30 FPS a 720p. Não tratar a amostra como requisito mínimo ou resultado medido. Manter 7–11 anos como referência pedagógica e jogo disponível para públicos e contextos diversos.
- Manter S1 em andamento até verificar em ambiente desconectado e com uma pessoa usando os controles, pois revisão de código e automação de interface não demonstram esses critérios.

## 2026-11-26 — Entrada da coleta pela praça

- A praça abre a missão existente diretamente, sem alterar regras ou criar novos dados de progresso. A entrada no painel foi preservada para acesso por teclado e para quando o marcador projetado ficar oculto sob o painel ou fora da tela. Casa e energia não foram apresentadas como missões prontas.

## 2026-11-26 — Destinos de água e energia em S2

- Associar os novos pontos aos projetos de cidade existentes e a orientações curtas, sem implementar ou declarar concluídas as missões futuras. O indicador hídrico é rotulado como fictício; a orientação de vazamento pede avisar uma pessoa adulta.
- Preservar o acesso aos projetos pelo painel e conectar os marcadores visíveis à ordem Tab. A casa continua dependente do marcador visível e da navegação de câmera; validar isso com usuários é pendência de acessibilidade.

## 2026-11-26 — Confirmação das ações de coleta

- Uma ação de coleta só é refletida no mapa ou concedida quando o salvamento retorna sucesso; em falha, inventário, materiais, retalhos, sacola e etapa do tutorial permanecem como antes da ação. A última separação e a recompensa continuam gravadas no mesmo estado. Sinais de material são emitidos depois de uma gravação parcial bem-sucedida.

## 2026-11-26 — Introdução opcional e repetível

- Manter entrada direta na cidade e oferecer a narrativa no menu, sem gravar novo campo no progresso. A opção de pular preserva o ritmo do jogador. As falas iniciais ficam no controlador existente; um sistema genérico de diálogo e representações visuais serão tratados na continuação do S2.

## 2026-11-26 — Separação de diálogo e etapas de tutorial

- Definições de etapas passaram a usar controlador comum, com validação de destinos; a missão mantém dados e ações específicas. O controlador não pretende generalizar demonstrações e destaques ainda ligados à interface.
- A introdução passou a usar uma sequência de falas validada e recebeu retratos 2D provisórios desenhados por código. Esses retratos não substituem personagens definitivos, e nomes em texto preservam identificação além da cor.

## 2026-11-26 — Limpeza progressiva e coletas repetidas

- Iniciar S3 enquanto S1/S2 permanecem abertos, conforme autorização do usuário. O estado já existente de inventário e separação determina o número de resíduos visíveis, evitando alteração de formato do salvamento.
- Na primeira rodada, cada separação eleva em 10 o indicador fictício, até 80 ao concluir. Isso antecipa a melhoria de limpeza que anteriormente só aparecia com o centro. O centro continua uma construção separada e a cidade não volta a ficar suja quando o jogador repete a coleta para receber 30 EcoPoints e materiais.

## 2026-11-26 — Coleta com múltiplos controles e Recic

- O arraste é uma alternativa à seleção por clique e teclado; todas as formas chamam o mesmo fluxo de separação e persistência. Dados de arraste incluem o identificador da instância da missão para rejeitar itens de outra sessão.
- Recic fica disponível no mapa mesmo após a missão da sacola, com orientação sobre reduzir e reutilizar. As formas dos resíduos são provisórias e compartilhadas entre cidade e missão; o PET mantém uso do GLB próprio. Símbolos dos coletores complementam texto e cor.
- Ao falhar a gravação de melhoria, o centro informa o problema de salvamento em vez de atribuí-lo à falta de materiais. O inventário é restaurado para permitir nova tentativa.

## 2026-11-26 — Validação em perfil isolado

- Usar perfil de dados separado para percorrer e reabrir a jornada, preservando a partida normal. Abrir uma partida isolada nova para que o usuário possa experimentar os controles sem afetar seu progresso habitual.
2026-11-27 — A leitura do painel usa a síntese portuguesa disponível no sistema e é acionada pelo jogador. A distribuição de teste reúne os dois arquivos obrigatórios e as instruções no mesmo ZIP.
2026-11-27 — Calcular os seis indicadores a partir da simulação e das melhorias já salvas. A qualidade ambiental inverte a poluição total, água combina qualidade e economia, energia usa a parcela renovável e biodiversidade usa cobertura florestal. Felicidade combina ambiente, água e melhorias. A média das cinco dimensões forma o índice geral. As fórmulas são escolhas de gameplay expressas em pontos fictícios.
2026-11-27 — Iniciar B1 por solicitação do usuário, em paralelo às pendências anteriores. O jardim opcional é acessível desde o diário. Crescimento instantâneo e dois pontos fictícios de biodiversidade por árvore cuidada representam o efeito no jogo. A coleta permanece a principal fonte de EcoPoints.
2026-11-28 — Priorizar a silhueta e o contraste dos cinco modelos mais repetidos para a apresentação. Uma malha por modelo com materiais planos próprios. As duas viagens guiadas da B2 reduzem em dois pontos fictícios cada a poluição dos veículos. A primeira abre a ciclovia e a segunda recompensa a conclusão.
2026-11-28 — A pedido do usuário, exibir instruções, indicadores da cidade e saldo/limpeza somente ao abrir a consulta correspondente. Manter as ações da cidade disponíveis na tela principal.
2026-11-28 — Responder à referência de construção de cidades com quarteirões e fachadas originais em 3D no projeto Godot. O bairro estático usa uma malha dividida por materiais e preserva a casa da missão, as instalações desbloqueáveis e os marcadores.

2026-11-28 — Manter o projeto em Godot 4 + Blender para a apresentação do mesmo dia em vez de reescrever ou migrar para Web, concentrando o esforço em um tema visual próprio (`eco_theme.gd`), compactação do HUD com badges coloridos e substituição das 12 estruturas/veículos provisórios por GLBs coerentes com o Bairro da Ribeira. Preservar a separação de consultas da cidade, o modo de alto contraste do painel (`a = 1.0`) e os contratos de nós esperados pela suíte de regressão (como `cars[i].get_child(0)` pintável e nomes `PainelSolar`/`Cisterna`).

2026-11-28 — Gerar executável único portátil (`embed_pck=true` em preset separado `[preset.1]`) e instalador Windows WinForms em C# (`asInvoker`, sem exigir senha de administrador, instalando em `%LocalAppData%\Programs\EcoVille`) com payload ZIP embutido e desinstalador leve separado (`Desinstalar-EcoVille.exe`). Preferido sobre `iexpress.exe` para evitar UAC desnecessário, janelas legadas e ter interface em português coerente com EcoVille. Manter também versões ZIP (~37 MB) para envio por canais que bloqueiam anexos `.exe`.
