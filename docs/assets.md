# Assets e pipeline

Padrão proposto: low poly cartoon, 1 unidade ≈ 1 metro, base na origem, nomes snake_case, 1–3 materiais, GLB e `.blend` editável. Metas GDD: pequenos 100–800 triângulos, construções 500–3000 e mascote até 3000; primitivas iniciais são deliberadamente mais simples e não representam aprovação artística. Exportar selecionados, usar cena envoltória no Godot e verificar escala, materiais e animações.

| ID / nome | Categoria | Prioridade / missão | Proporção aproximada em metros | Material / animação | Estado / integração |
|---|---|---|---|---|---|
| house_basic | Construção | P0 / cidade | 3,2×2,2×2,245 | creme e vermelho; nenhuma | GLB próprio importado e instanciado; dimensões e materiais verificados; forma provisória |
| road_basic | Cidade | P0 / cidade | 4×2×0,1 | cinza; nenhuma | GLB próprio importado e instanciado; cores verificadas por captura; escala e detalhes pendentes |
| tree_basic | Natureza | P0 / cidade | 1,5×1,5×2,4 | verde e marrom; nenhuma | GLB próprio importado e instanciado; cores verificadas por captura; escala e detalhes pendentes |
| waste_pet | Resíduo | P0 / M01 | 0,26×0,26×0,64 | azul e vermelho; nenhuma | GLB próprio importado e instanciado; cores verificadas por captura; escala e detalhes pendentes |
| bin_plastic | Coletor | P0 / M01 | 0,68×0,68×1,08 | vermelho e cinza; nenhuma | GLB próprio importado e instanciado; cores verificadas por captura; escala e detalhes pendentes |

Autor: gerados para este projeto pelo script `tools/create_first_assets.py`; sem recursos externos. Os cinco objetos coexistem na origem em `art_source/first_assets.blend`. Importados e instanciados no Godot 4.7.2; dimensões e materiais verificados como descrito abaixo. Nenhum uso de ativos de terceiros foi registrado nesta etapa.

Em 2026-11-26 os cinco GLB foram inspecionados em uma captura com escalas de apresentação independentes e suas dimensões/base verificadas no Godot por `test_foundation_dimensions.gd`. A cena da cidade também foi observada em janela. A inspeção confirma a forma e as cores provisórias, não aprovação artística ou legibilidade em todos os equipamentos; ainda são necessários testes de uso e de desempenho. Na tabela, a ordem é largura × profundidade × altura.

## Inventário pendente

P0: calçada, gramado, praça, rio modular, quatro coletores e cinco resíduos restantes. P1: casa/interior, torneira, chuveiro, mangueira, vassoura, cisterna, lâmpada, interruptor, TV, cortina, painel, Eco e centro de coleta; guias restantes podem começar como retratos 2D. P2: escola, mercado, pontes, lagos, flores, arbustos, pedras, animais, turbinas, composteiras, hortas, personagens/moradores, bicicletas e veículos. Antes de produzir cada item, acrescentar dimensões, materiais, estados/animações e critérios de integração a este inventário.

## Verificação visual de 2026-11-25

Godot 4.7.2 renderizou a cidade em OpenGL Compatibility nesta estação. A primeira imagem revelou materiais cinza e faces escuras: os materiais Blender não forneciam cores ao shader exportado e não havia luz ambiente. O gerador foi atualizado para definir a cor no Principled BSDF, e a cena recebeu luz ambiente. Após reexportação e importação, os modelos aparecem coloridos. Ainda é necessário inspecionar proporções detalhadas e testar em computador escolar. O painel cobre parte da cidade e precisa de revisão de interface em S2.

2026-11-28 — Os cinco GLB acima foram remodelados para a apresentação. O arquivo atual ecoville_presentation.blend em art_source contém as cinco malhas separadas e dispostas lado a lado. O script proprietário do projeto gera a geometria e os materiais planos. As janelas, telhas, faixa viária, copas e rótulo usam cores de material e geometria, sem texturas baixadas. A cena inicial permanece arquivada em first_assets.blend.

2026-11-28 — riverside.glb: cenário urbano estático criado com geometria e cores de material próprias. tools/create_district.py gera a malha para o Godot e art_source/riverside.blend. Prédios e passeios compartilham a origem do mapa. A fonte da praça e os canteiros próximos são decorativos. A imagem de referência orientou a densidade urbana e as silhuetas. Todos os elementos foram modelados no projeto.
