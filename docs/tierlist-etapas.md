# Tier list de desenvolvimento — Missão Planeta Sustentável

Este roteiro organiza a ordem de trabalho a partir do GDD v1.0 e do estado do projeto em 2026-11-25. É uma priorização de etapas, não uma nota de importância pedagógica: todas as etapas do MVP precisam ser concluídas antes da aplicação. A [lista mestra](lista-mestra.md) detalha as tarefas e o [backlog](backlog.md) reúne prioridades técnicas.

**Status:** concluída = critérios atendidos e verificados; em andamento = iniciada, mas ainda faltam entregas ou validação; pendente = não iniciada ou sem evidência suficiente. Por decisão do usuário em 2026-11-26, o S3 pode avançar em paralelo às verificações remanescentes do S1 e S2; essas etapas continuam abertas.

| Ordem | Tier | Etapa | Situação | Pode avançar quando... |
|---|---|---|---|---|
| 1 | S | Planejamento e fundação | Em andamento | Requisitos, estrutura, ambiente e premissas de público e acessibilidade estiverem documentados; projeto abrir e verificações essenciais forem executadas. |
| 2 | S | Protótipo funcional de EcoVille | Em andamento | Cidade, câmera, interação, diálogo, tutorial e progresso funcionarem juntos e forem verificados graficamente e por testes pertinentes. |
| 3 | S | Primeiro ciclo completo: reciclagem | Em andamento | Criança puder explorar, conhecer Eco e Recic, praticar com ajuda e sozinha, separar seis itens, receber feedback, construir e ver a mudança; persistência e repetição forem verificadas. |
| 4 | A | MVP: água e energia | Em andamento | Água foi iniciada por solicitação do usuário; as duas missões ainda precisam de tutoriais e melhorias integrados, sequência, economia e persistência verificadas em conjunto. |
| 5 | A | Conclusão, acessibilidade e dados | Em andamento | Diário, configurações e coleta local opcional foram iniciados; acessibilidade, indicadores e dados educacionais ainda precisam ser completados e validados. |
| 6 | A | Testes, refinamento e lançamento | Em andamento | Testes funcionais e de regressão, desempenho no equipamento-alvo, validação pedagógica, piloto autorizado e pacote Windows offline forem concluídos. Evidências iniciais em [validação A5](validacao-a5.md). |
| 7 | B | Expansão | B1 em andamento por solicitação do usuário | O MVP estiver consolidado; novas missões forem implementadas e verificadas sem comprometer o existente. |

## Tier S — Fundação e primeiro ciclo

### 1. Planejamento e fundação

- GDD analisado, Godot instalado nesta estação, documentação e backlog criados. A referência inicial de 7–11 anos permanece proposta; o jogo é pensado para diferentes contextos e não depende de uma escola específica.
- Completar a validação do ambiente, da estrutura e das premissas pedagógicas; manter o registro das decisões e limitações.

### 2. Protótipo funcional de EcoVille

- Verificar visualmente cidade, câmera e cinco modelos; corrigir escala, materiais e controles conforme observado.
- Implementar pontos interativos na cidade, diálogos, sistema reutilizável de tutorial e progresso confiável, incluindo recuperação e tratamento de falhas de salvamento.
- Validar mouse e teclado, resolução e funcionamento offline. Os testes headless já executados não comprovam aparência ou usabilidade.

### 3. Vertical slice — Operação Cidade Limpa

- Integrar narrativa, Eco e Recic, problema na praça, demonstração visual, prática guiada e prática independente.
- Coletar e separar seis resíduos nos cinco coletores, com texto, ícone e cor; oferecer arraste e alternativa por seleção, dicas e repetição sem punição.
- Conceder 50 EcoPoints na primeira conclusão e 30 nas repetições; permitir instalar o centro de coleta por 50 pontos e mostrar a transformação. Confirmar salvamento, reinício e repetição.
- Validar o ciclo inteiro, incluindo impactos de cada mudança nos demais sistemas. A lógica inicial tem testes automatizados, mas o ciclo ainda não foi validado visualmente.

## Tier A — MVP completo e lançamento

### 4. Missões de água e energia

- **Cada Gota Conta:** quatro situações, orientação de avisar um adulto sobre vazamentos e desbloqueio da cisterna.
- **Energia do Futuro:** quatro ações, distinção entre economia e geração renovável e instalação de painéis.
- Desbloquear na ordem reciclagem → água → energia; preservar a recompensa inicial e a repetição da coleta com continuidade do jogo após reinício.

### 5. Conclusão, acessibilidade e dados

- Implementar configurações, volume, legendas, narração opcional, instruções repetíveis, redução de efeitos, navegação acessível e ausência de tempo obrigatório.
- Completar conquistas, resumo, conclusão e indicadores fictícios previstos; não apresentar pontos como medições reais.
- Somente com autorização apropriada, coletar dados necessários, separados do progresso, e permitir exportação local. Definir acesso, guarda e exclusão conforme o contexto de uso; sem dados pessoais desnecessários.

### 6. Testes e preparação para lançamento

- Testar cada sistema e os impactos micro e macro: fluxos completos, regressões, persistência, acessibilidade, desempenho e funcionamento offline.
- Revisar conteúdo com educadores, confirmar regras locais de coleta e realizar piloto com as autorizações pertinentes. Corrigir problemas e repetir os testes afetados.
- Exportar e testar o executável Windows em computadores variados, incluindo configurações modestas; documentar instalação, uso e limitações. A meta proposta é 30 FPS no equipamento mais limitado testado, sujeita à confirmação.

## Tier B — Expansão após o MVP

- Cidade Verde, Mobilidade Sustentável e Consumo Inteligente, cada uma com mecânica, tutorial, feedback e melhoria próprios.
- Personalização, colecionáveis e indicadores adicionais, conforme priorização e validação.
- Avaliar navegador e tablet após testes de compatibilidade e desempenho. Mundo aberto, multiplayer e contas online não fazem parte do MVP.

## Trabalho contínuo em todas as etapas

Produção e integração gradual dos assets próprios no Blender, documentação de autoria e licenças, acessibilidade, revisão pedagógica, análise de impactos, testes, correções e atualização do Palácio da Memória acompanham todo o desenvolvimento. Uma etapa só muda para concluída com evidência dos seus critérios; registrar o que não puder ser verificado.
