# Validação do ciclo de reciclagem

Data: 2026-11-26. O S3 permanece em andamento: os resultados abaixo não equivalem a um teste de usabilidade com pessoas nem a aprovação pedagógica.

## Verificação em janela

O Godot foi executado graficamente em 1280 × 720, com perfil local de teste separado da partida normal. Uma automação de interface realizou e observou:

1. História, avanço por Enter, entrada na cidade e acesso à praça.
2. Conversa com Recic, coleta de jornal, arraste ao coletor errado e depois ao correto; o item permaneceu após o erro e foi removido no acerto.
3. Três retalhos, troca pela sacola de seis lugares, coleta e separação dos demais resíduos.
4. Primeira conclusão com 50 EcoPoints, construção do centro por 50 e criação de jardineira com materiais recuperados.
5. Fechamento e reabertura com o mesmo perfil de teste; centro, jardineira, saldo e sacola foram observados novamente.
6. Coleta repetida com recompensa de 30 EcoPoints e compra da campanha por 20, com saldo de 10 exibido.

Uma mensagem dizia “Casca de banana guardado”. O texto foi ajustado para uma formulação neutra. Depois da alteração, os testes focados de jornada, entrada, arraste e falha de salvamento retornaram código zero; uma nova captura da interface de coletores foi inspecionada.

## Testes automatizados

- Antes da correção textual, os 34 scripts de `tools/test.ps1` terminaram com código zero, usando `.tools/testdata`.
- Após a correção, a suíte exibiu aprovação dos scripts, mas o processo não encerrou dentro de 45 segundos e foi interrompido. Não há código de saída de sucesso para essa execução completa; quatro testes focados foram repetidos e terminaram com código zero.
- O teste de jornada recria a cena e recarrega o estado; a verificação em janela também fechou e reabriu o processo com o mesmo perfil isolado. Testes de erro de gravação usam caminhos inválidos, sem simular disco cheio ou perda de energia.

## Limites e próximas verificações

- A automação moveu o ponteiro e enviou teclas, mas não comprova que uma pessoa consiga entender e operar o jogo confortavelmente. Pedir a uma pessoa que percorra a missão e anotar dúvidas, erros e dificuldades.
- Não foi testada a execução sem rede, em um computador modesto, nem o executável exportado. Não foi medida taxa de quadros.
- Revisão pedagógica, confirmação de regras locais de coleta, narração, celebração sonora, dados educacionais autorizados e arte final ainda estão pendentes.
- Uma nova partida isolada foi aberta para o usuário. Seu progresso fica no perfil de teste, separado da partida normal.
