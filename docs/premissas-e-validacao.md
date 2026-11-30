# Premissas e validação da fundação

Atualizado em 2026-11-26. Estas são premissas de trabalho, não garantias de acessibilidade ou requisitos mínimos comprovados.

## Público e acessibilidade

EcoVille é um jogo educativo para diferentes contextos, com linguagem simples e apresentação apropriada para crianças. A faixa de 7 a 11 anos orienta o conteúdo inicial, sem ser critério de acesso ou limitar o público a uma escola. A experiência deve permitir aprender no próprio ritmo e não deve exigir limite de tempo nas atividades educativas.

Os controles previstos incluem mouse e teclado, com alternativa à ação de arrastar e indicação textual além de cor. Legendas, controle de volume, narração opcional, ajustes de efeitos e testes com pessoas com diferentes necessidades permanecem no backlog. O suporte a toque e a tecnologias assistivas não está comprovado. Verificar tamanho e legibilidade dos textos, contraste, foco, uso sem cor como única pista e repetição de instruções em cada etapa de interface.

## Equipamentos e execução

O primeiro alvo é Windows, em execução local, com renderizador Godot Compatibility e interface projetada para 1280 × 720. Para planejar os testes, considerar pelo menos um computador com GPU integrada, 8 GB de RAM e 720p, e outro com GPU dedicada. Essas características são uma proposta de amostra, não mínimos suportados. Medir taxa de quadros, tempo de inicialização, memória, legibilidade e estabilidade; a meta inicial é 30 FPS durante o jogo no equipamento mais limitado efetivamente testado. Não há resultado de desempenho nessa classe de máquina até agora.

Para avaliar a execução sem internet, iniciar o jogo em um ambiente que já esteja desconectado ou isolado, entrar na cidade, realizar coleta, salvar, fechar e reabrir o jogo. Não mudar conexões ou configurações de segurança do computador do usuário sem autorização. Verificar ainda o executável exportado em outra máquina; a execução em projeto no editor não comprova isso.

## Evidências da fundação em 2026-11-26

- Requisitos, decisões, arquitetura, estrutura, roteiro, backlog e pipeline estão documentados no repositório. O jogo e os cinco GLB foram abertos no Godot desta estação.
- Os cinco modelos foram inspecionados em uma captura de apresentação e seus limites dimensionais e bases foram verificados automaticamente. São modelos provisórios; a imagem de apresentação não preserva escala relativa.
- Na janela gráfica com perfil de progresso isolado, uma automação acionou o menu, a navegação por tecla, o zoom por roda, a coleta de um jornal e a separação no coletor de papel. Isso não é teste com periféricos físicos nem valida a missão inteira ou a usabilidade.
- A revisão textual dos scripts e da cena não encontrou as chamadas de rede pesquisadas; isso não demonstra funcionamento offline. Não foram desligadas as conexões do computador para o teste.
- A suíte automatizada cobre regressões e usa perfil isolado. As limitações de corrupção, recuperação e concorrência do progresso estão no Palácio da Memória.

## Antes de considerar S1 completa

Confirmar execução offline no ambiente isolado e verificar uso com teclado e mouse por uma pessoa. Registrar o equipamento, resolução, ações executadas, resultados e quaisquer correções. Desempenho em equipamento modesto e usabilidade com perfis diversos continuam acompanhando as etapas posteriores, mas não podem ser declarados validados antecipadamente.
