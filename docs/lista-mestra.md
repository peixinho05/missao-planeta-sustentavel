# Lista mestra de desenvolvimento

Esta lista detalha as etapas da [tier list](tierlist-etapas.md) e será usada para acompanhar o desenvolvimento. Cada caixa marcada representa apenas o que foi efetivamente feito e verificado. Itens sem marca podem estar parcialmente implementados. Atualize as caixas e os registros da memória quando houver evidência. O jogo é educativo e aberto a diferentes contextos de uso; nenhuma escola específica é condição para avançar.

**Ponto atual:** S1, S2, S3 e A1–A5 permanecem em andamento. A4 oferece coleta local e avaliações preliminares opcionais; A5 iniciou testes de regressão e integração. Permanecem pendentes revisão pedagógica, definições de uso, refinamento, acessibilidade completa e validações com pessoas.

## Prioridade S — Fundação e primeiro ciclo

### S1. Planejamento e fundação — em andamento

- [x] Ler o GDD e levantar requisitos, prioridades, dependências e riscos.
- [x] Criar repositório de trabalho, documentação inicial, backlog e memória do projeto.
- [x] Preparar Godot portátil nesta estação e criar o projeto inicial.
- [x] Definir arquitetura inicial, padrão artístico e pipeline Blender → GLB → Godot.
- [x] Criar e exportar o primeiro lote de cinco modelos e importar no Godot.
- [x] Definir premissas de público, acessibilidade e faixa de equipamentos a testar; hipóteses e limites estão em [premissas e validação](premissas-e-validacao.md).
- [ ] Abrir o jogo graficamente e verificar projeto, renderização, controles, execução offline e resolução. Janela e ações por automação foram verificadas em 1280 × 720; falta teste físico e offline.
- [x] Conferir visualmente os cinco modelos e seus materiais, proporções e escala provisória. Captura individual e teste das dimensões/base feitos em 2026-11-26; revisão artística e uso em diferentes telas seguem em S2.
- [ ] Registrar resultados, erros, correções e riscos remanescentes; confirmar os critérios de conclusão da fundação. Evidências e pendências foram registradas; o encerramento depende das verificações física e offline acima.

### S2. Protótipo funcional de EcoVille — em andamento

- [ ] Refinar a cidade 3D e validar sua navegação e desempenho em computadores modestos. O terreno foi ampliado e há movimento e zoom de câmera com testes simulados.
- [ ] Criar pontos de interesse visíveis e interativos para praça, casa e energia. A praça abre a coleta, a casa apresenta orientações sobre água e a estação abre os projetos existentes; pontos e acessibilidade ainda precisam de testes com pessoas e refinamento visual.
- [ ] Integrar menu, introdução, ajuda, retorno à cidade e diálogos curtos com personagens. Introdução opcional com retratos 2D provisórios e sequência reutilizável já leva à cidade; faltam personagens definitivos e validação com pessoas.
- [ ] Criar controlador de tutorial reutilizável com demonstração, prática guiada, prática independente, dica e repetição. Há motor de etapas reutilizável e sequência da reciclagem; demonstração e alvos ainda são específicos da interface, e narração e apresentação mais completa permanecem pendentes.
- [ ] Organizar gerenciamento de estado, sinais e dados das missões em componentes separados.
- [ ] Fortalecer salvamento e carregamento: ausência, corrupção, versão desconhecida, falha de gravação e reinício. Implementadas cópia anterior, recuperação, preservação de arquivo inválido, detecção de conflito e avisos; testes de falhas reais de disco e concorrência simultânea ainda faltam.
- [ ] Testar interações reais por mouse e teclado, foco, resolução, progresso e uso offline; corrigir regressões.

### S3. Vertical slice — Operação Cidade Limpa — em andamento

- [ ] Apresentar Eco, Recic e o problema dos resíduos na praça. Introdução opcional e Recic provisório interativo estão disponíveis; faltam personagens definitivos e validação com pessoas.
- [ ] Ensinar redução e reutilização e demonstrar a separação de uma garrafa PET.
- [ ] Permitir prática guiada e prática independente com jornal, com orientação e feedback.
- [ ] Refinar e validar com usuários a coleta e classificação no mapa de jornal, papelão, PET, lata, vidro e casca de banana. Inventário de 3/6 itens e troca por retalhos funcionam; a cidade e a missão usam formas provisórias consistentes, ainda sem validação com usuários.
- [ ] Refinar os cinco coletores com texto, símbolo e cor; oferecer arraste. Há arraste e alternativa por clique/teclado, com teste de erro, descarte e falha de gravação; faltam testes com pessoas.
- [ ] Explicar acertos e erros sem punição, respeitando as regras locais e alertas de segurança. Há feedback específico por material, orientação de reutilização e aviso sobre vidro; revisão pedagógica e regras locais seguem pendentes.
- [ ] Validar com usuários a economia: 50 EcoPoints na primeira coleta, 30 nas repetições e centro de coleta por 50. O fluxo inicial já tem testes automatizados.
- [ ] Transformar visualmente a cidade, registrar progresso e permitir repetir a missão com 30 EcoPoints por conclusão, conforme decisão posterior do usuário. A primeira rodada agora remove resíduos da cidade progressivamente e a conclusão mantém a cidade limpa; refinar visual e validar o fluxo completo.
- [ ] Testar o ciclo completo graficamente, erros, construção, saldo, persistência e impactos nos demais sistemas. Uma automação em janela percorreu as duas coletas, erro e acerto, centro, melhoria, fechamento/reabertura e projeto; falta teste integral com uma pessoa. Detalhes em [validação S3](validacao-s3.md).

## Prioridade A — MVP e lançamento

### A1. Missão Cada Gota Conta — em andamento

A simulação inicial já oferece projetos de recuperação do rio e captação de chuva; isso não conclui a missão e seus tutoriais.

- [ ] Criar cenário doméstico, Gota e tutorial interativo. Casa e Gota provisórias têm demonstração animada, destaque e prática repetível; faltam narração, refinamento e validação com pessoas.
- [ ] Implementar torneira, banho, limpeza da calçada e aviso a um adulto sobre vazamento. As quatro ações respondem a cliques ou teclado e têm salvamento e feedback; falta refinamento e validação com pessoas.
- [ ] Mostrar consequências e explicar os cuidados com água de chuva sem tratamento adequado. Feedback e orientação estão implementados; falta revisão pedagógica.
- [ ] Conceder recompensa única, oferecer e instalar cisterna; refletir a mudança na cidade. Recompensa, indicador e compra da cisterna estão integrados; o projeto também continua disponível pelo menu anterior e falta validação com pessoas.
- [ ] Testar missão, acessibilidade, progressão, salvamento e repetição. Testes simulados e capturas foram feitos; faltam teste físico, usabilidade e outras resoluções.

### A2. Missão Energia do Futuro — em andamento

A simulação inicial já permite ampliar a rede solar; a missão prática usa esse mesmo projeto e reconhece instalações anteriores.

- [ ] Criar cenário, Volt e tutorial interativo. Cena ilustrada, demonstração e treino sem pontos foram implementados; personagens definitivos e narração seguem pendentes.
- [ ] Implementar luz em quarto vazio, TV sem uso, luz natural e posicionamento de painel solar. As quatro ações e a escolha com orientação para sombra funcionam; faltam refinamento e testes com pessoas.
- [ ] Diferenciar economia de energia e geração renovável sem orientar crianças a mexer em instalações reais. Orientações foram adicionadas e aguardam revisão pedagógica.
- [ ] Conceder recompensa única, instalar melhoria solar e transformar a cidade. Recompensa e projeto solar existente foram integrados; falta validação com pessoas.
- [ ] Testar missão, acessibilidade, progressão, salvamento e repetição. Testes automatizados e capturas foram feitos; faltam testes físicos e de usabilidade. Evidências e limites em [validação A2](validacao-a2.md).

### A3. Progressão, interface e conclusão — em andamento

- [ ] Ligar as missões na ordem reciclagem → água → energia sem bloquear o progresso por falta de EcoPoints. A sequência e a conclusão simbólica foram testadas com eventos simulados; falta validação com pessoas.
- [ ] Completar construções, conquistas, medalhas, inventário e telas necessárias ao MVP. Há diário e seis medalhas derivadas do progresso; outras construções e validação com pessoas seguem pendentes.
- [ ] Completar indicadores fictícios, resumo, conclusão, certificado simbólico e exploração após o final. Diário e certificado em tela funcionam e permitem voltar à cidade; faltam indicadores previstos, refinamento e avaliação com pessoas.
- [ ] Implementar configurações, volume, legendas, narração opcional, ajuda e redução de efeitos. Volume geral, movimento reduzido e fundo escuro do painel estão implementados e são salvos separadamente; música, narração, ajustes adicionais e validação com pessoas permanecem pendentes.
- [ ] Testar navegação, legibilidade, contraste, controle de ritmo e alternativa ao arraste.

### A4. Avaliação e dados educacionais — em andamento

O [protocolo de validação da A4](validacao-a4.md) reúne o que já foi testado, tarefas para pessoas e evidências necessárias ao encerramento.

- [ ] Definir autorização apropriada, minimização, acesso, guarda e exclusão de dados conforme o contexto de uso. Há documentação e controles locais; a confirmação não verifica autorização nem substitui decisões dos responsáveis.
- [ ] Manter coleta desativada sem autorização e separada do progresso, com identificador aleatório de sessão. Implementação inicial exige confirmação por sessão; resta avaliação de privacidade e usabilidade no contexto real.
- [ ] Implementar métricas de missões, tentativas, acertos, dicas, duração e conquistas conforme autorização. Inícios, conclusões, tentativas, acertos, erros, primeira tentativa observada, tutoriais, duração limitada, resumo de missões e medalhas novas foram iniciados; faltam validação e revisão independente de privacidade.
- [ ] Preparar avaliação inicial/final e satisfação validadas por educadores. Instrumento preliminar opcional implementado; ainda requer revisão pedagógica e testes com pessoas. Ver [roteiro de revisão](revisao-pedagogica-a4.md).
- [ ] Exportar dados autorizados em CSV ou JSON e testar integridade e privacidade. Exportação JSON e exclusão local foram implementadas; CSV e avaliação independente de privacidade permanecem pendentes.

### A5. Testes, refinamento e entrega — em andamento

Resultados iniciais e limites em [validação A5](validacao-a5.md).

- [ ] Fazer testes funcionais, integração, regressão, acessibilidade e recuperação de progresso.
- [ ] Avaliar conteúdo com educadores e confirmar regras de coleta locais.
- [ ] Medir desempenho em uma variedade de computadores, incluindo configurações modestas; ajustar arte e código quando necessário.
- [ ] Realizar testes de usabilidade com pessoas de perfis variados; quando houver crianças, obter as autorizações pertinentes.
- [ ] Corrigir problemas encontrados e repetir os testes afetados.
- [ ] Exportar e testar executável Windows offline e documentação acessível de instalação e uso.

## Prioridade B — Expansão após o MVP consolidado

### B1. Cidade Verde — em andamento

O jardim de Flora pode ser aberto no diário. Plantar e regar três espécies transforma a praça, melhora o indicador fictício de biodiversidade e concede 15 EcoPoints. Falta validar a descoberta da missão e as orientações com pessoas.

- [ ] Criar plantio e cuidado de vegetação, recuperação da praça, biodiversidade e feedback próprio.
- [ ] Integrar tutorial, personagens, recompensa, mudança visual, progresso e testes.

### B2. Mobilidade Sustentável — em andamento
Primeira versão jogável no diário, com dois trajetos, ciclovia no mapa, recompensa, salvamento e teste de regressão. Validação com jogadores pendente.

- [ ] Criar escolhas de trajetos e transportes, ciclovias e consequências adequadas ao público.
- [ ] Integrar tutorial, recompensa, mudança visual, progresso e testes.

### B3. Consumo Inteligente

- [ ] Criar decisões de consumo necessário, reutilização e redução de desperdício.
- [ ] Integrar tutorial, recompensa, mudança visual, progresso e testes.

### B4. Melhorias e plataformas

- [ ] Priorizar personalização, colecionáveis e indicadores adicionais conforme valor pedagógico.
- [ ] Avaliar versões para navegador e tablet após testes de compatibilidade e desempenho.

## Em todas as etapas

- [ ] Analisar impactos micro e macro, testar a alteração e integrações afetadas, corrigir erros e testar novamente.
- [ ] Registrar evidências, limitações, decisões e alterações no Palácio da Memória.
- [ ] Produzir e integrar assets necessários, registrar autoria/licença e manter fontes editáveis.
- [ ] Validar o conteúdo pedagógico e a acessibilidade progressivamente, sem presumir aprovação antes de testes.
2026-11-27 — Atualização transversal de S2/S3 e A1–A5: leitura do painel por F2 implementada, pacote Windows distribuível com guia, primeira coleta verificada no executável. Evidências em [validação A5](validacao-a5.md).
2026-11-27 — A3: seis indicadores consultáveis pelo diário, com teste de navegação e resposta à energia renovável. A5: jornada das três missões e retomada do pacote validadas por cliques simulados. Ver validação A5.
