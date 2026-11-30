# Instalação e execução

1. Instale Godot 4.x e Blender (o lote inicial foi gerado com Blender 5.2.1). Consulte as fontes oficiais antes de instalar.
2. No Godot, importe `game/project.godot`, aguarde a importação e pressione F5.
3. O teste de estado pode ser executado com `godot --headless --path game --script res://tests/test_state.gd`. Ele grava no armazenamento `user://` do projeto: use perfil isolado de teste, pois pode sobrescrever progresso existente.
4. Para gerar os modelos novamente, no diretório raiz execute `blender --background --factory-startup --python tools/create_first_assets.py -- .`. O script substitui os cinco GLB e `art_source/ecoville_presentation.blend`.
5. Para exportar Windows: instale os export templates correspondentes à versão do Godot, importe o projeto, crie a pasta `.tools/build-a5` e execute `Godot_v4.7.2-stable_win64_console.exe --headless --path game --export-release "Windows x86_64" <caminho-absoluto-para-EcoVille.exe>`. O preset está em `game/export_presets.cfg`. A saída contém `EcoVille.exe` e `EcoVille.pck`; mantenha os dois juntos. Os modelos oficiais correspondentes foram colocados somente na instalação portátil desta estação. O pacote de teste ainda não é uma versão final de distribuição.

O projeto e os testes foram executados no Godot 4.7.2; foram obtidas capturas gráficas nesta estação. Um pacote Windows de teste iniciou em modo gráfico e headless nesta máquina; interação completa, execução offline e em outros computadores ainda não foram verificadas. Progresso local fica em `user://progress.json`.

## Godot portátil e testes desta estação

O Godot 4.7.2 portátil foi baixado para `.tools/godot/` (pasta ignorada pelo Git). Abra `game/project.godot` no editor ou use `Godot_v4.7.2-stable_win64.exe --path game`. Em PowerShell, `./tools/test.ps1` executa 55 scripts de teste headless com APPDATA e LOCALAPPDATA temporariamente apontados para `.tools/testdata`, protegendo o progresso normal. Os testes incluem escrita nesse diretório isolado e devem ser executados sequencialmente. A primeira importação dos arquivos GLB deve ocorrer no editor antes dos testes.

O menu principal oferece **Configurações**; a partir da cidade, elas também podem ser abertas em **Ajuda → Configurações**. As preferências são salvas separadamente em `user://settings.json`. O arquivo de progresso permanece em `user://progress.json`.

Na sandbox, o diretório padrão `user://` não estava acessível; direcionar APPDATA para a pasta isolada permitiu gravar e recuperar o progresso durante os testes. Isso não valida o acesso ao armazenamento fora da sandbox.

Para verificar as cores exportadas dos GLBs, execute `python tools/test_asset_materials.py`. O teste de entrada simula eventos no viewport do Godot e não substitui testes físicos de mouse/teclado ou usabilidade. A captura gráfica de desenvolvimento usa `godot --path game --script res://tests/capture_visual.gd` e grava imagens em `.tools/`; requer renderização gráfica e não substitui teste de interação.
