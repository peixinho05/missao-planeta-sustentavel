# Simulação ambiental de EcoVille

A primeira versão oferece uma simulação jogável de fontes e consequências. Os índices, proporções e ritmos são parâmetros fictícios: não são medições científicas, dados reais da cidade ou estimativas de emissões. O índice geral é uma média de quatro pontuações para orientar o jogo, sem equivalência física entre poluição do ar e da água.

## Como jogar

Na cidade, abra **Projetos para EcoVille** e escolha os projetos. Cada projeto custa 20 EcoPoints e só pode ser ativado uma vez. Ganhe 50 EcoPoints ao concluir a primeira coleta e 30 ao repetir; a coleta permanece disponível mesmo com saldo zero. O tempo passa apenas na tela da cidade: um dia simulado a cada 12 segundos. O botão **Passar 1 dia** permite avançar sem esperar; menus e missões pausam o relógio. Não há avanço automático enquanto o jogo está fechado.

- **Empresa de carros elétricos:** aumenta gradualmente a proporção de veículos elétricos e reduz a pontuação de poluição atribuída ao trânsito. Os quatro carros provisórios se movem; a cor azul representa elétricos e a vermelha, veículos a combustão. A mudança visual ocorre em passos por haver apenas quatro veículos.
- **Campanha na TV:** aumenta gradualmente um parâmetro de conscientização e reduz a pontuação atribuída aos hábitos da população. A campanha não representa uma previsão real de comportamento.
- **Rede solar:** aumenta gradualmente a proporção de energia renovável e reduz a pontuação atribuída à energia. O painel aparece no telhado. Os veículos elétricos não emitem gases de escapamento durante a condução, mas fabricação, geração de energia e outras etapas também têm impactos.
- **Recuperar o rio:** melhora gradualmente a qualidade fictícia da água e reduz sua pontuação de poluição; a cor do rio muda.
- **Captação de chuva:** reduz gradualmente o índice fictício de desperdício de água e acrescenta uma cisterna no cenário. Água de chuva sem tratamento adequado não é própria para beber.

## Regras do modelo atual

Inicialmente, veículos = 75, população = 70, energia = 80 e água = 70 pontos. O total é a média arredondada dessas fontes. Por dia ativo, a fábrica acrescenta 10 pontos à participação de elétricos até 100%; a campanha acrescenta 10 de conscientização até 80; a rede solar acrescenta 10 pontos de participação renovável até 100%; a recuperação acrescenta 5 à qualidade da água até 80; e a captação reduz o desperdício em 5 até 25. Sem o projeto correspondente, essas variáveis de poluição e água permanecem estáveis; a cobertura da floresta segue as regras próprias abaixo.

As fórmulas usam `75 - 0,6 × frota elétrica`, `70 - 0,5 × conscientização`, `80 - 0,65 × participação renovável` e `100 - qualidade da água`. Elas são arbitrárias e servem apenas para tornar as relações observáveis. As fontes são mostradas separadamente, inclusive o desperdício de água.

Projetos e estado são salvos no JSON local. Salvamentos anteriores sem o campo da simulação iniciam com os valores padrão. O salvamento ainda não é atômico e não há recuperação robusta de falhas de escrita.

## Delegacia e proteção da floresta

A delegacia ambiental está no mapa desde o início e pode ser acessada pelo marcador **DELEGACIA** ou pelo botão da cidade. A equipe começa com um policial e pode ser ampliada até quatro, nos níveis 0 a 3. Policiais provisórios patrulham visualmente perto da floresta. Cada evolução usa EcoPoints obtidos ao concluir a coleta; repetir a missão fornece mais pontos:

| Evolução | Custo | Efeito sobre a cobertura fictícia por dia |
|---|---|---|
| Inicial — nível 0 | Já disponível | −3 pontos |
| Nível 1 | 20 EcoPoints | −2 pontos |
| Nível 2 | 30 EcoPoints | −1 ponto |
| Nível 3 | 40 EcoPoints | +1 ponto de recuperação |

A cobertura começa em 80 de 100 pontos, tem limite mínimo de 20 e máximo de 100 e muda somente ao avançar um dia na cidade. Árvores e tocos provisórios representam os níveis em passos de aproximadamente 10 pontos; a cobertura também aparece numericamente. O índice da floresta é separado do índice geral de poluição.

Essas taxas e custos são regras fictícias, não previsões ambientais. Fiscalização, educação, participação das comunidades, prevenção e restauração são complementares; o jogo simplifica o processo e não mostra pessoas cometendo crimes nem confrontos. A evolução é salva com o progresso; salvamentos anteriores iniciam com nível 0 e cobertura 80. Se o método de gravação informar falha ao evoluir, a alteração e o gasto são revertidos em memória. A recuperação completa de falhas de gravação ainda é uma pendência geral.

## Limitações e próximos passos

Esta é uma base inicial, com ações por botões e modelos provisórios. Não substitui as missões completas de água e energia, seus tutoriais, desafios físicos, avaliação pedagógica e testes com usuários. Os preços e as recompensas são valores iniciais fictícios e ainda precisam ser balanceados com usuários. Dependências entre redes, economia completa, animações elaboradas, água potável, distribuição e eventos sazonais ainda não foram implementados. A simulação não pretende representar impactos reais nem toda a cadeia de produção de energia e veículos.
