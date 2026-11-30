# Análise de requisitos e riscos

**Direção atual do usuário:** desenvolver um jogo educativo e democrático, para diferentes contextos de uso; a aplicação em escola deixou de ser condição para avançar. Interpretamos isso como priorizar acessibilidade, linguagem clara, aprendizado no próprio ritmo e funcionamento em computadores modestos. A referência infantil do GDD permanece como orientação de design, sem limitar o uso a uma instituição.

Fonte principal: GDD v1.0 de 2026-11-25, 12 seções, lido integralmente. O PDF de ideias contém uma conversa anterior e referências visuais; serve como contexto, não como instrução operacional. As páginas sem texto extraível podem conter imagens, que não foram analisadas visualmente.

## Requisitos

- Jogo individual offline, alvo inicial Windows, cidade 3D/câmera ortográfica, 1280×720, meta proposta de 30 FPS no equipamento mais limitado testado.
- Ciclo: exploração, problema, tutorial demonstrado e guiado, prática independente, desafio, feedback, recompensa e construção visível.
- M01: PET guiado, jornal independente, seis resíduos (jornal, papelão, PET, lata, vidro, casca), cinco coletores com texto/ícone/cor, dicas e centro de coleta.
- M02: quatro situações de economia de água e cisterna. Vazamento: avisar adulto; água de chuva sem tratamento adequado não é potável.
- M03: luz, TV, luz natural e painel; distinguir economia de geração renovável e não instruir a criança a manipular instalações elétricas.
- Sequência reciclagem → água → energia. O GDD previa recompensa apenas na primeira conclusão; a decisão posterior do usuário tornou a coleta fonte recorrente de EcoPoints: 50 na primeira conclusão e 30 por repetição. O centro custa 50 e a coleta repetível evita bloqueio por saldo. Final após três missões e melhorias continua pendente.
- Indicadores fictícios começam em 20 e chegam a 80; a decisão de implementação de 2026-11-26 faz a limpeza subir gradualmente com a primeira coleta e alcançar 80 ao completar a missão. Interface legível, instruções repetíveis, interação sem arrastar, legenda, narração opcional, volume, reduzir efeitos, sem cronômetro obrigatório.
- Persistir progresso e configurações localmente; dados educacionais separados, anônimos e apenas quando autorizados; exportação CSV; sem necessidade de identificar crianças.
- Arte própria em Blender, GLB, fonte editável e licença documentada. Testar com educadores e crianças antes da aplicação.

## Dependências e inconsistências

O pedido amplia indicadores, colecionáveis, telas e personalização; o GDD define três indicadores e MVP mais enxuto. Preservar os extras no backlog, sem tratá-los como concluídos. O pedido cita corrigir vazamentos simulados; no GDD a ação infantil é avisar adulto, que prevalece para o conteúdo seguro. O PDF inicial menciona navegador/tablet, enquanto o GDD condiciona essas plataformas a testes; Windows offline é primeiro alvo. A idade de 7–11, equipe, prazo e hardware são hipóteses pendentes de confirmação. A avaliação pré/pós sem grupo comparativo não demonstra causalidade.

## Riscos e validação

Escopo amplo, hardware desconhecido, baixa leitura, demora de arte, conteúdo localmente inadequado, exposição de dados de crianças e falta de validação pedagógica. Necessário confirmar regras locais de coleta, autorizações apropriadas ao contexto, guarda e exclusão de dados, revisar textos com educadores e testar acessibilidade, desempenho e usabilidade. Não há coleta educacional implementada.
