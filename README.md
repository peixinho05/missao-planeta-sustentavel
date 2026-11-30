# Missão Planeta Sustentável

Jogo educativo offline para ajudar pessoas a recuperar EcoVille, com linguagem acessível e referência inicial no público infantil. Este repositório está em fase inicial: o primeiro ciclo de reciclagem foi implementado como protótipo em Godot, com testes automatizados iniciais executados no Godot 4.7.2. Capturas gráficas foram inspecionadas parcialmente; a experiência interativa e a usabilidade ainda não foram validadas. Não é um MVP nem está pronto para distribuição.

## Executar

Instale Godot 4.x, abra `game/project.godot` no editor e pressione F6/F5 (F5 inicia a cena principal). O alvo inicial é Windows offline com renderizador Compatibility. Instruções e limites: [instalação](docs/instalacao.md). Modelos gerados pelo Blender em `game/assets/models/` são instanciados na cidade; cores e iluminação foram inspecionadas; escala e detalhes ainda precisam de avaliação.

Consulte [requisitos](docs/requisitos.md), [arquitetura](docs/arquitetura.md), [mecânicas](docs/mecanicas.md), [backlog](docs/backlog.md), [produção de assets](docs/assets.md), [contribuição](CONTRIBUTING.md) e o [Palácio da Memória](palacio-da-memoria/README.md).

Acompanhe a ordem e o estado das fases na [tier list de etapas](docs/tierlist-etapas.md).

Os projetos e índices fictícios de transporte, população, energia e água estão descritos na [simulação ambiental](docs/simulacao-ambiental.md).

Na cidade, use **W/A/S/D** para mover o mapa, a roda do mouse ou **Q/E** para o zoom e **R** para voltar ao centro. Arrastar com o botão direito também move o mapa.

A coleta é a fonte de EcoPoints: 50 na primeira conclusão e 30 nas repetições. Use-os no centro de coleta, nos projetos ambientais e na delegacia; os materiais separados também servem às melhorias do centro.
